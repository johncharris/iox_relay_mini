import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/notification_service.dart';
import 'package:iox_relay_mini_server/src/services/relay_service.dart';

/// CRUD and control operations for relays.
class RelaysEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  // ── Queries ──────────────────────────────────────────────────────────

  /// Return every relay with its associated rules.
  Future<List<Relay>> getRelays(Session session) async {
    final database = db.DatabaseProvider.instance;

    final relayRows = await database.select(database.relays).get();
    final ruleRows = await database.select(database.relayRules).get();

    // Group rules by relayId.
    final rulesByRelay = <int, List<RelayRule>>{};
    for (final r in ruleRows) {
      rulesByRelay.putIfAbsent(r.relayId, () => []).add(relayRuleFromRow(r));
    }

    return relayRows
        .map((row) =>
            relayFromRow(row, rules: rulesByRelay[row.id] ?? []))
        .toList();
  }

  /// Look up a single relay by its logical [relayNumber].
  Future<Relay?> getRelayByNumber(Session session, int relayNumber) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.relays)
          ..where((r) => r.relayNumber.equals(relayNumber)))
        .getSingleOrNull();

    if (row == null) return null;

    final ruleRows = await (database.select(database.relayRules)
          ..where((r) => r.relayId.equals(row.id)))
        .get();

    return relayFromRow(row,
        rules: ruleRows.map(relayRuleFromRow).toList());
  }

  // ── Mutations ────────────────────────────────────────────────────────

  /// Update display / configuration properties of [relay].
  ///
  /// Only the mutable columns are written; the GPIO pin and relay number
  /// are left unchanged.
  Future<Relay> updateRelay(Session session, Relay relay) async {
    final database = db.DatabaseProvider.instance;

    final existing = await (database.select(database.relays)
          ..where((r) => r.id.equals(relay.id!)))
        .getSingleOrNull();

    if (existing == null) {
      throw Exception('Relay with id ${relay.id} not found');
    }

    await (database.update(database.relays)
          ..where((r) => r.id.equals(relay.id!)))
        .write(db.RelaysCompanion(
      name: Value(relay.name),
      showCycleOption: Value(relay.showCycleOption),
      showOnOffOption: Value(relay.showOnOffOption),
      showOnHomeScreen: Value(relay.showOnHomeScreen),
      cycleDurationSec: Value(relay.cycleDurationSec),
      redIsEnergized: Value(relay.redIsEnergized),
      onText: Value(relay.onText),
      offText: Value(relay.offText),
      defaultRelayState: Value(relay.defaultRelayState.index),
      cycleButtonLabel: Value(relay.cycleButtonLabel),
      turnOnButtonLabel: Value(relay.turnOnButtonLabel),
      turnOffButtonLabel: Value(relay.turnOffButtonLabel),
    ));

    // Re-fetch the updated row so the response reflects the DB state.
    final updated = await (database.select(database.relays)
          ..where((r) => r.id.equals(relay.id!)))
        .getSingle();

    final ruleRows = await (database.select(database.relayRules)
          ..where((r) => r.relayId.equals(relay.id!)))
        .get();

    final result =
        relayFromRow(updated, rules: ruleRows.map(relayRuleFromRow).toList());

    session.messages
        .postMessage(NotificationService.relayUpdatedChannel, result);

    return result;
  }

  /// Set a relay to energized or de-energized via its database [relayId].
  Future<void> setRelayEnergizedState(
    Session session,
    int relayId,
    bool energized, [
    String? reason,
  ]) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.relays)
          ..where((r) => r.id.equals(relayId)))
        .getSingleOrNull();

    if (row == null) {
      throw Exception('Relay not found');
    }

    final relay = relayFromRow(row);

    await RelayService.instance.setRelayEnergizedState(
      relay,
      energized ? RelayState.energized : RelayState.deEnergized,
      RelayTriggerSource.api,
      null,
      reason,
    );
  }

  /// Cycle a relay (energize, wait [cycleDurationSec], de-energize).
  ///
  /// The call returns immediately; the cycle runs in the background.
  Future<void> cycleRelay(Session session, int relayId,
      [String? reason]) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.relays)
          ..where((r) => r.id.equals(relayId)))
        .getSingleOrNull();

    if (row == null) {
      throw Exception('Relay not found');
    }

    // Fire-and-forget – don't block the endpoint response.
    RelayService.instance.cycleRelay(
      row.id,
      RelayTriggerSource.api,
      null,
      reason,
    );
  }

  // ── Streaming ────────────────────────────────────────────────────────

  /// WebSocket stream that yields the full relay list whenever any relay
  /// changes state.
  Stream<Relay> relayStream(Session session) async* {
    final relayUpdateStream = session.messages
        .createStream<Relay>(NotificationService.relayUpdatedChannel);

    // Emit all current relays first.
    for (final relay in await getRelays(session)) {
      yield relay;
    }

    // Then yield each subsequent update.
    await for (final updatedRelay in relayUpdateStream) {
      yield updatedRelay;
    }
  }
}
