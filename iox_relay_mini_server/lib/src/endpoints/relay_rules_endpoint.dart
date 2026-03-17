import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/relay_scheduler_service.dart';
import 'package:iox_relay_mini_server/src/services/relay_service.dart';

/// CRUD operations for relay automation rules.
class RelayRulesEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  // ── Validation ───────────────────────────────────────────────────────

  /// Throws an [ArgumentError] when [rule] contains invalid field values.
  void _validateRelayRule(RelayRule rule) {
    if (rule.trigger == RelayTrigger.daily) {
      if (rule.hour < 0 || rule.hour > 23) {
        throw ArgumentError('Hour must be between 0 and 23');
      }
      if (rule.minute < 0 || rule.minute > 59) {
        throw ArgumentError('Minute must be between 0 and 59');
      }
      if (rule.days == null || rule.days!.isEmpty) {
        throw ArgumentError(
            'At least one day must be selected for daily rules');
      }
      for (final day in rule.days!) {
        if (day < 0 || day > 6) {
          throw ArgumentError('Day values must be between 0 and 6');
        }
      }
    }

    if (rule.trigger == RelayTrigger.ping) {
      if (rule.pingFrequency < 1) {
        throw ArgumentError('Ping frequency must be at least 1 second');
      }
      if (rule.pingFrequency > 3600) {
        throw ArgumentError('Ping frequency must not exceed 3600 seconds');
      }
      if (rule.pingAddress1.isEmpty) {
        throw ArgumentError('At least one ping address is required');
      }
      if (rule.pingFailuresBeforeAction < 1) {
        throw ArgumentError(
            'Ping failures before action must be at least 1');
      }
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  /// Encode the days [Set] as a JSON string for SQLite storage.
  /// The converter reads it back via `jsonDecode`.
  String? _encodeDays(Set<int>? days) {
    if (days == null || days.isEmpty) return null;
    return jsonEncode(days.toList());
  }

  /// Load the parent Relay protocol object for a given [relayId].
  Future<Relay> _loadRelay(db.AppDatabase database, int relayId) async {
    final relayRow = await (database.select(database.relays)
          ..where((r) => r.id.equals(relayId)))
        .getSingle();
    return relayFromRow(relayRow);
  }

  // ── CRUD ─────────────────────────────────────────────────────────────

  /// Insert a new relay rule after validation.
  Future<RelayRule> addRelayRule(Session session, RelayRule relayRule) async {
    _validateRelayRule(relayRule);

    final database = db.DatabaseProvider.instance;

    final id = await database.into(database.relayRules).insert(
          db.RelayRulesCompanion.insert(
            relayId: relayRule.relayId!,
            action: Value(relayRule.action.index),
            trigger: Value(relayRule.trigger.index),
            hour: Value(relayRule.hour),
            minute: Value(relayRule.minute),
            weekDay: Value(relayRule.weekDay),
            disabled: Value(relayRule.disabled),
            days: Value(_encodeDays(relayRule.days)),
            pingInequality: Value(relayRule.pingInequality.index),
            pingAddress1: Value(relayRule.pingAddress1),
            pingAddress2: Value(relayRule.pingAddress2),
            pingFrequency: Value(relayRule.pingFrequency),
            pingFailuresBeforeAction:
                Value(relayRule.pingFailuresBeforeAction),
            pingWaitAfterActionSeconds:
                Value(relayRule.pingWaitAfterActionSeconds),
            retryCount: Value(relayRule.retryCount),
          ),
        );

    // Re-read the newly inserted row.
    final row = await (database.select(database.relayRules)
          ..where((r) => r.id.equals(id)))
        .getSingle();

    final created = relayRuleFromRow(row);
    final relay = await _loadRelay(database, created.relayId!);

    RelaySchedulerService.instance.addOrUpdateRule(created, relay, false);
    await RelayService.instance.publishRelayStates();

    return created;
  }

  /// Update an existing relay rule.
  Future<RelayRule> updateRelayRule(
      Session session, RelayRule relayRule) async {
    _validateRelayRule(relayRule);

    if (relayRule.id == null) {
      throw ArgumentError('Rule id is required for updates');
    }

    final database = db.DatabaseProvider.instance;

    await (database.update(database.relayRules)
          ..where((r) => r.id.equals(relayRule.id!)))
        .write(db.RelayRulesCompanion(
      relayId: Value(relayRule.relayId!),
      action: Value(relayRule.action.index),
      trigger: Value(relayRule.trigger.index),
      hour: Value(relayRule.hour),
      minute: Value(relayRule.minute),
      weekDay: Value(relayRule.weekDay),
      disabled: Value(relayRule.disabled),
      days: Value(_encodeDays(relayRule.days)),
      pingInequality: Value(relayRule.pingInequality.index),
      pingAddress1: Value(relayRule.pingAddress1),
      pingAddress2: Value(relayRule.pingAddress2),
      pingFrequency: Value(relayRule.pingFrequency),
      pingFailuresBeforeAction: Value(relayRule.pingFailuresBeforeAction),
      pingWaitAfterActionSeconds:
          Value(relayRule.pingWaitAfterActionSeconds),
      retryCount: Value(relayRule.retryCount),
    ));

    final row = await (database.select(database.relayRules)
          ..where((r) => r.id.equals(relayRule.id!)))
        .getSingle();

    final updated = relayRuleFromRow(row);
    final relay = await _loadRelay(database, updated.relayId!);

    RelaySchedulerService.instance.addOrUpdateRule(updated, relay, false);
    await RelayService.instance.publishRelayStates();

    return updated;
  }

  /// Delete a relay rule by [ruleId].
  Future<void> deleteRelayRule(Session session, int ruleId) async {
    final database = db.DatabaseProvider.instance;

    final row = await (database.select(database.relayRules)
          ..where((r) => r.id.equals(ruleId)))
        .getSingleOrNull();
    if (row == null) return;

    RelaySchedulerService.instance.removeRuleJob(ruleId);

    await (database.delete(database.relayRules)
          ..where((r) => r.id.equals(ruleId)))
        .go();
  }
}
