import 'dart:io';

import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/port_forwarding_service.dart';

/// CRUD and operational management of nftables-based port forwarding rules.
///
/// Database persistence uses Drift/SQLite; firewall operations are handled
/// by [PortForwardingService].
class PortForwardingEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  late final PortForwardingService _portForwardingService;

  @override
  void initialize(Server server, String name, String? moduleName) {
    super.initialize(server, name, moduleName);
    _portForwardingService = PortForwardingService();
  }

  // ── Queries ──────────────────────────────────────────────────────────

  /// Return all port-forwarding rules ordered by name.
  Future<List<PortForward>> getPortForwards(Session session) async {
    final database = db.DatabaseProvider.instance;
    final rows = await (database.select(database.portForwards)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows.map(portForwardFromRow).toList();
  }

  /// Return a single port-forwarding rule by [id], or `null`.
  Future<PortForward?> getPortForward(Session session, int id) async {
    final database = db.DatabaseProvider.instance;
    final row = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row != null ? portForwardFromRow(row) : null;
  }

  // ── Create ───────────────────────────────────────────────────────────

  Future<PortForward> createPortForward(
    Session session,
    PortForward portForward,
  ) async {
    final database = db.DatabaseProvider.instance;

    // Validate.
    final validationError =
        PortForwardingService.validatePortForward(portForward);
    if (validationError != null) {
      throw Exception('Validation Error: $validationError');
    }

    await _checkPortConflicts(database, portForward);

    final id = await database.into(database.portForwards).insert(
          db.PortForwardsCompanion.insert(
            name: portForward.name,
            externalPortStart: portForward.externalPortStart,
            externalPortEnd: Value(portForward.externalPortEnd),
            internalPortStart: portForward.internalPortStart,
            internalPortEnd: Value(portForward.internalPortEnd),
            targetHost: portForward.targetHost,
            protocol: Value(portForward.protocol.name),
            isEnabled: Value(portForward.isEnabled),
            description: Value(portForward.description),
          ),
        );

    final row = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    final created = portForwardFromRow(row);

    // Apply nftables rule when the forward is enabled.
    if (created.isEnabled) {
      try {
        await _portForwardingService.createPortForward(session, created);
      } catch (e) {
        // Roll back DB insert on firewall failure.
        await (database.delete(database.portForwards)
              ..where((t) => t.id.equals(id)))
            .go();
        _rethrowFirewallError(e);
      }
    }

    session.log('Created port forward: ${created.name}');
    return created;
  }

  // ── Update ───────────────────────────────────────────────────────────

  Future<PortForward> updatePortForward(
    Session session,
    PortForward portForward,
  ) async {
    if (portForward.id == null) {
      throw Exception(
          'Update Error: Port forward ID is required for updates');
    }

    final database = db.DatabaseProvider.instance;

    final existingRow = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(portForward.id!)))
        .getSingleOrNull();
    if (existingRow == null) {
      throw Exception(
          'Not Found: Port forward with ID ${portForward.id} does not exist');
    }

    final validationError =
        PortForwardingService.validatePortForward(portForward);
    if (validationError != null) {
      throw Exception('Validation Error: $validationError');
    }

    await _checkPortConflicts(database, portForward,
        excludeId: portForward.id!);

    await (database.update(database.portForwards)
          ..where((t) => t.id.equals(portForward.id!)))
        .write(db.PortForwardsCompanion(
      name: Value(portForward.name),
      externalPortStart: Value(portForward.externalPortStart),
      externalPortEnd: Value(portForward.externalPortEnd),
      internalPortStart: Value(portForward.internalPortStart),
      internalPortEnd: Value(portForward.internalPortEnd),
      targetHost: Value(portForward.targetHost),
      protocol: Value(portForward.protocol.name),
      isEnabled: Value(portForward.isEnabled),
      description: Value(portForward.description),
    ));

    final updatedRow = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(portForward.id!)))
        .getSingle();
    final result = portForwardFromRow(updatedRow);
    final existing = portForwardFromRow(existingRow);

    // Reconcile nftables if either the old or new state is enabled.
    if (existing.isEnabled || result.isEnabled) {
      try {
        await _portForwardingService.updatePortForward(
            session, existing, result);
      } catch (e) {
        _rethrowFirewallError(e);
      }
    }

    session.log('Updated port forward: ${result.name}');
    return result;
  }

  // ── Delete ───────────────────────────────────────────────────────────

  Future<void> deletePortForward(Session session, int id) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) {
      throw Exception(
          'Not Found: Port forward with ID $id does not exist');
    }

    final pf = portForwardFromRow(row);

    // Remove nftables rule if it was enabled.
    if (pf.isEnabled) {
      try {
        await _portForwardingService.removePortForward(session, pf);
      } catch (e) {
        session.log(
            'WARNING: Failed to remove firewall rule, continuing: $e');
      }
    }

    await (database.delete(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .go();

    // Reconcile to catch orphaned rules.
    try {
      await _portForwardingService.reconcilePortForwards(session);
    } catch (e) {
      session.log(
          'WARNING: Reconciliation after delete failed: $e');
    }

    session.log('Deleted port forward: ${pf.name}');
  }

  // ── Toggle ───────────────────────────────────────────────────────────

  Future<PortForward> togglePortForward(
      Session session, int id, bool enabled) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) {
      throw Exception(
          'Not Found: Port forward with ID $id does not exist');
    }

    final existing = portForwardFromRow(row);

    await (database.update(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .write(db.PortForwardsCompanion(isEnabled: Value(enabled)));

    final updatedRow = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    final result = portForwardFromRow(updatedRow);

    try {
      if (enabled) {
        await _portForwardingService.createPortForward(session, result);
      } else {
        await _portForwardingService.removePortForward(session, existing);
        try {
          await _portForwardingService.reconcilePortForwards(session);
        } catch (e) {
          session.log(
              'WARNING: Reconciliation after disable failed: $e');
        }
      }
    } catch (e) {
      // Roll back DB change on failure.
      await (database.update(database.portForwards)
            ..where((t) => t.id.equals(id)))
          .write(
              db.PortForwardsCompanion(isEnabled: Value(existing.isEnabled)));
      _rethrowFirewallError(e);
    }

    session.log(
        '${enabled ? 'Enabled' : 'Disabled'} port forward: ${result.name}');
    return result;
  }

  // ── Bulk apply ───────────────────────────────────────────────────────

  /// Re-apply all enabled port-forwarding rules to nftables.
  Future<void> applyAllPortForwards(Session session) async {
    try {
      await _portForwardingService.applyAllPortForwards(session);
      session.log('Applied all port forwarding rules');
    } catch (e) {
      _rethrowFirewallError(e);
    }
  }

  // ── Service status ───────────────────────────────────────────────────

  Future<PortForwardServiceStatusDto> getServiceStatus(
      Session session) async {
    try {
      return await _portForwardingService.getStatus(session);
    } catch (e) {
      return PortForwardServiceStatusDto(
        available: false,
        initialized: false,
        error: e.toString(),
      );
    }
  }

  // ── Connectivity test ────────────────────────────────────────────────

  Future<PortForwardTestResultDto> testPortForward(
      Session session, int id) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.portForwards)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) {
      throw Exception(
          'Not Found: Port forward with ID $id does not exist');
    }

    final pf = portForwardFromRow(row);

    try {
      final testPort = pf.internalPortStart;
      final result = await Process.run(
          'timeout', ['5', 'nc', '-z', pf.targetHost, testPort.toString()]);
      final isReachable = result.exitCode == 0;

      final portRange = pf.internalPortEnd != null
          ? '${pf.internalPortStart}-${pf.internalPortEnd}'
          : '${pf.internalPortStart}';

      return PortForwardTestResultDto(
        success: true,
        portForwardName: pf.name,
        targetReachable: isReachable,
        message: isReachable
            ? 'Target ${pf.targetHost}:$portRange is reachable '
                '(tested port $testPort)'
            : 'Target ${pf.targetHost}:$portRange is not reachable '
                '(tested port $testPort)',
      );
    } catch (e) {
      return PortForwardTestResultDto(
        success: false,
        message: 'Failed to test connectivity: $e',
        error: e.toString(),
      );
    }
  }

  // ── Traffic stats ────────────────────────────────────────────────────

  /// Return packet / byte counts from nftables counters for all rules.
  Future<List<PortForwardTrafficStats>> getTrafficStats(
      Session session) async {
    return _portForwardingService.getTrafficStats(session);
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  /// Check that [portForward]'s external port range doesn't overlap with
  /// any existing rule (optionally excluding [excludeId]).
  Future<void> _checkPortConflicts(
    db.AppDatabase database,
    PortForward portForward, {
    int? excludeId,
  }) async {
    final newStart = portForward.externalPortStart;
    final newEnd = portForward.externalPortEnd ?? newStart;

    final query = database.select(database.portForwards);
    if (excludeId != null) {
      query.where((t) => t.id.equals(excludeId).not());
    }
    final existing = await query.get();

    for (final row in existing) {
      // Skip if the protocols are completely disjoint.
      final existingProto = row.protocol;
      final newProto = portForward.protocol.name;
      if (newProto != 'both' &&
          existingProto != 'both' &&
          newProto != existingProto) {
        continue;
      }

      final existingStart = row.externalPortStart;
      final existingEnd = row.externalPortEnd ?? existingStart;

      if (newStart <= existingEnd && newEnd >= existingStart) {
        final newRange =
            newEnd > newStart ? '$newStart-$newEnd' : '$newStart';
        final existingRange = existingEnd > existingStart
            ? '$existingStart-$existingEnd'
            : '$existingStart';

        throw Exception(
          'Port conflict: External port range $newRange/$newProto '
          'overlaps with existing rule "${row.name}" '
          'using range $existingRange/$existingProto',
        );
      }
    }
  }

  /// Translate common nftables errors into user-friendly messages and
  /// rethrow.
  Never _rethrowFirewallError(Object e) {
    final msg = e.toString();
    if (msg.contains('nftables is not available') ||
        msg.contains('nftables is not installed')) {
      throw Exception(
          'Firewall Error: nftables is not installed or not accessible. '
          'Port forwarding requires nftables to be installed on the system. '
          'Run: sudo apt install nftables');
    }
    if (msg.contains('Insufficient permissions') ||
        msg.contains('Permission denied')) {
      throw Exception(
          'Firewall Error: Insufficient permissions to configure '
          'firewall rules. The server process needs root/sudo privileges '
          'to manage port forwarding.');
    }
    throw Exception(msg.replaceFirst('Exception: ', ''));
  }
}
