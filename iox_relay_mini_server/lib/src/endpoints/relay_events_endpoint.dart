import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';

/// Query and manage relay event history stored in SQLite via Drift.
///
/// Replaces the original TimescaleDB-backed implementation with simple
/// Drift queries while keeping the same public API surface.
class RelayEventsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  // ── Queries ──────────────────────────────────────────────────────────

  /// Return the most recent 200 events for a given [relayId], newest first.
  Future<List<RelayEvent>> getRelayEvents(
      Session session, int relayId) async {
    final database = db.DatabaseProvider.instance;

    final rows = await (database.select(database.relayEvents)
          ..where((e) => e.relayId.equals(relayId))
          ..orderBy([(e) => OrderingTerm.desc(e.timestamp)])
          ..limit(200))
        .get();

    return rows.map(relayEventFromRow).toList();
  }

  /// Return events across all (or specific) relays with optional date
  /// filtering. At most 500 rows are returned, newest first.
  Future<List<RelayEvent>> getAllRelayEvents(
    Session session, {
    List<int>? relayIds,
    DateTime? startTime,
    DateTime? endTime,
  }) async {
    final database = db.DatabaseProvider.instance;

    final query = database.select(database.relayEvents);

    // Apply filters.
    if (relayIds != null && relayIds.isNotEmpty) {
      query.where((e) => e.relayId.isIn(relayIds));
    }
    if (startTime != null) {
      query.where(
          (e) => e.timestamp.isBiggerOrEqualValue(startTime));
    }
    if (endTime != null) {
      query.where(
          (e) => e.timestamp.isSmallerOrEqualValue(endTime));
    }

    query
      ..orderBy([(e) => OrderingTerm.desc(e.timestamp)])
      ..limit(500);

    final rows = await query.get();
    return rows.map(relayEventFromRow).toList();
  }

  // ── Mutations ────────────────────────────────────────────────────────

  /// Delete all events for a single [relayId].
  Future<void> clearEvents(Session session, int relayId) async {
    final database = db.DatabaseProvider.instance;
    await (database.delete(database.relayEvents)
          ..where((e) => e.relayId.equals(relayId)))
        .go();
  }

  /// Delete events for the given [relayIds], or all events when
  /// [relayIds] is `null` / empty.
  Future<void> clearAllEvents(Session session,
      {List<int>? relayIds}) async {
    final database = db.DatabaseProvider.instance;

    if (relayIds != null && relayIds.isNotEmpty) {
      await (database.delete(database.relayEvents)
            ..where((e) => e.relayId.isIn(relayIds)))
          .go();
    } else {
      await database.delete(database.relayEvents).go();
    }
  }
}
