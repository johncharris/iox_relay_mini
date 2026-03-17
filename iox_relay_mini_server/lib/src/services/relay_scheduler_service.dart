// File: lib/src/services/relay_scheduler_service.dart

import 'dart:async';
import 'dart:io';
import 'package:cron/cron.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/relay_service.dart';
import 'package:serverpod/serverpod.dart';

/// Manages time-based and ping-based automation rules for relays.
///
/// Replaces the Serverpod ORM with Drift for loading rules and relays.
/// Keeps cron scheduling, ping logic, ring buffer, and ping message publishing.
class RelaySchedulerService {
  static final RelaySchedulerService instance = RelaySchedulerService._();

  final Map<int, PingState> pingStates = {};
  final Cron cron = Cron();
  final Map<String, ScheduledTask> scheduledTasks = {};

  // Ring buffer for storing recent ping messages
  static const int _maxPingMessages = 100;
  final List<PingMessage> _recentPingMessages = [];

  static const String watchPingChannelName = 'ping-updates';

  RelaySchedulerService._();

  // ── Initialisation ─────────────────────────────────────────────────────

  Future<void> init() async {
    print('Initializing Relay Scheduler');
    final database = db.DatabaseProvider.instance;

    // Load all relays
    final relayRows = await database.select(database.relays).get();

    // Load all rules
    final ruleRows = await database.select(database.relayRules).get();

    for (final ruleRow in ruleRows) {
      final rule = relayRuleFromRow(ruleRow);

      // Find the parent relay
      final relayRow =
          relayRows.where((r) => r.id == ruleRow.relayId).firstOrNull;
      if (relayRow == null) continue;

      addOrUpdateRule(rule, relayFromRow(relayRow), false);
    }
  }

  // ── Rule management ────────────────────────────────────────────────────

  void addOrUpdateRule(RelayRule rule, Relay relay, bool delay) async {
    removeRuleJob(rule.id!);

    print('Starting Rule: ${relay.relayNumber} ${rule.trigger.name}');

    if (rule.trigger == RelayTrigger.daily) {
      if (rule.days == null || rule.days!.isEmpty) {
        return; // Don't allow rules without days
      }

      final cronPattern =
          '${rule.minute} ${rule.hour} * * ${rule.days!.join(',')}';

      for (var day in rule.days!) {
        final taskName = '${rule.id}-$day';
        if (rule.action == RelayAction.cycle) {
          scheduledTasks[taskName] = cron.schedule(
            Schedule.parse(cronPattern),
            () async {
              await RelayService.instance.cycleRelay(
                relay.id!,
                RelayTriggerSource.rule,
                rule.id!,
              );
            },
          );
        } else {
          scheduledTasks[taskName] = cron.schedule(
            Schedule.parse(cronPattern),
            () async {
              await RelayService.instance.setRelayState(
                RelayEvent(
                  state: rule.action == RelayAction.energize
                      ? RelayState.energized
                      : RelayState.deEnergized,
                  relayId: relay.id!,
                  triggerSource: RelayTriggerSource.rule,
                  timestamp: DateTime.now(),
                ),
                true,
              );
            },
          );
        }
      }
    }

    if (rule.trigger == RelayTrigger.ping) {
      var delayUntil = DateTime.now().add(
        delay
            ? Duration(
                seconds: rule.pingWaitAfterActionSeconds +
                    relay.cycleDurationSec,
              )
            : Duration.zero,
      );
      scheduledTasks[rule.id.toString()] = cron.schedule(
        Schedule.parse('*/${rule.pingFrequency} * * * * *'),
        () => runPing(rule.id!, delayUntil),
      );
    }
  }

  // ── Ping execution ─────────────────────────────────────────────────────

  Future<void> runPing(int ruleId, DateTime delayUntil) async {
    // Don't run this too soon
    if (DateTime.now().isBefore(delayUntil)) return;

    final database = db.DatabaseProvider.instance;

    final ruleRow = await (database.select(database.relayRules)
          ..where((r) => r.id.equals(ruleId)))
        .getSingleOrNull();
    if (ruleRow == null) {
      removeRuleJob(ruleId);
      return;
    }
    final rule = relayRuleFromRow(ruleRow);

    final relayRow = await (database.select(database.relays)
          ..where((r) => r.id.equals(ruleRow.relayId)))
        .getSingleOrNull();
    if (relayRow == null) return;
    final relay = relayFromRow(relayRow);

    if (rule.pingAddress1.isEmpty) return;

    pingStates.putIfAbsent(rule.id!, () => PingState());
    final pingState = pingStates[rule.id!]!;

    bool ping1Succeeded = false;
    bool ping2Succeeded = false;
    String ping1Time = '';
    String ping2Time = '';

    // ── Ping address 1 ───────────────────────────────────────────────
    try {
      final process = await Process.run('ping', [
        '-c', '1',
        '-W', '5',
        rule.pingAddress1,
      ]);

      ping1Succeeded = process.exitCode == 0;

      if (ping1Succeeded) {
        final output = process.stdout.toString();
        final timeMatch =
            RegExp(r'time[=\s]+([\d.]+)\s*ms').firstMatch(output);
        ping1Time = timeMatch != null ? '${timeMatch.group(1)} ms' : 'OK';
      } else {
        ping1Time = '';
        await _publishPingMessage(PingMessage(
          relayId: relay.id!,
          timestamp: DateTime.now(),
          address: rule.pingAddress1,
          success: false,
          message: 'Host unreachable',
        ));
      }
    } catch (e) {
      await _publishPingMessage(PingMessage(
        relayId: relay.id!,
        timestamp: DateTime.now(),
        address: rule.pingAddress1,
        success: false,
        message: 'Failed to ping ${rule.pingAddress1}: $e',
      ));
      ping1Succeeded = false;
    }

    // ── Ping address 2 (optional) ────────────────────────────────────
    if (rule.pingAddress2.isNotEmpty) {
      try {
        final process = await Process.run('ping', [
          '-c', '1',
          '-W', '5',
          rule.pingAddress2,
        ]);

        ping2Succeeded = process.exitCode == 0;

        if (ping2Succeeded) {
          final output = process.stdout.toString();
          final timeMatch =
              RegExp(r'time[=\s]+([\d.]+)\s*ms').firstMatch(output);
          ping2Time = timeMatch != null ? '${timeMatch.group(1)} ms' : 'OK';
        } else {
          ping2Time = '';
          await _publishPingMessage(PingMessage(
            relayId: relay.id!,
            timestamp: DateTime.now(),
            address: rule.pingAddress2,
            success: false,
            message: 'Host unreachable',
          ));
        }
      } catch (e) {
        await _publishPingMessage(PingMessage(
          relayId: relay.id!,
          timestamp: DateTime.now(),
          address: rule.pingAddress2,
          success: false,
          message: 'Failed to ping ${rule.pingAddress2}: $e',
        ));
        ping2Succeeded = false;
      }
    }

    // ── Evaluate ping result ─────────────────────────────────────────
    if ((rule.pingInequality == PingInequality.single && ping1Succeeded) ||
        (rule.pingInequality == PingInequality.and &&
            ping1Succeeded &&
            ping2Succeeded) ||
        (rule.pingInequality == PingInequality.or &&
            (ping1Succeeded || ping2Succeeded))) {
      if (pingStates.containsKey(rule.id)) {
        pingStates.remove(rule.id);

        String message = '';
        if (rule.pingInequality == PingInequality.single) {
          message = '${rule.pingAddress1} responded in $ping1Time';
        } else if (rule.pingInequality == PingInequality.and) {
          message =
              'BOTH rule passed: ${rule.pingAddress1} ($ping1Time), ${rule.pingAddress2} ($ping2Time)';
        } else if (rule.pingInequality == PingInequality.or) {
          if (ping1Succeeded && ping2Succeeded) {
            message =
                'Ping rule passed: ${rule.pingAddress1} ($ping1Time), ${rule.pingAddress2} ($ping2Time)';
          } else if (ping1Succeeded) {
            message = 'Ping rule passed: ${rule.pingAddress1} ($ping1Time)';
          } else {
            message = 'Ping rule passed: ${rule.pingAddress2} ($ping2Time)';
          }
        }

        await _publishPingMessage(PingMessage(
          timestamp: DateTime.now(),
          relayId: relay.id!,
          success: true,
          address: '',
          message: message,
        ));
      }
    } else {
      pingState.failureCount++;
      await _publishPingMessage(PingMessage(
        timestamp: DateTime.now(),
        relayId: relay.id!,
        success: false,
        address: '',
        message:
            '${getPingInequalityName(rule.pingInequality)} rule failed (${pingState.failureCount}/${rule.pingFailuresBeforeAction} failures before action)',
      ));

      if (pingState.failureCount >= rule.pingFailuresBeforeAction) {
        await _publishPingMessage(PingMessage(
          timestamp: DateTime.now(),
          relayId: relay.id!,
          success: false,
          address: '',
          message: 'Taking action ${rule.action.toString().toUpperCase()}',
        ));

        if (rule.action == RelayAction.cycle) {
          unawaited(
            RelayService.instance.cycleRelay(
              relay.id!,
              RelayTriggerSource.rule,
              rule.id!,
            ),
          );
        } else {
          await RelayService.instance.setRelayState(
            RelayEvent(
              state: rule.action == RelayAction.energize
                  ? RelayState.energized
                  : RelayState.deEnergized,
              relayId: relay.id!,
              triggerSource: RelayTriggerSource.rule,
              timestamp: DateTime.now(),
            ),
          );
        }

        pingState.actionsTaken++;
        pingState.failureCount = 0;

        // Re-read the rule and reschedule with delay
        final updatedRuleRow = await (database.select(database.relayRules)
              ..where((r) => r.id.equals(rule.id!)))
            .getSingleOrNull();
        if (updatedRuleRow != null) {
          addOrUpdateRule(relayRuleFromRow(updatedRuleRow), relay, true);
        }
      }
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────

  String getPingInequalityName(PingInequality pi) {
    switch (pi) {
      case PingInequality.single:
        return 'Ping';
      case PingInequality.and:
        return 'Ping';
      case PingInequality.or:
        return 'Ping';
    }
  }

  Future<void> _publishPingMessage(PingMessage pingMessage) async {
    // Add to ring buffer
    _recentPingMessages.add(pingMessage);
    while (_recentPingMessages.length > _maxPingMessages) {
      _recentPingMessages.removeAt(0);
    }

    // Publish to stream
    try {
      var session = await Serverpod.instance.createSession();
      session.messages.postMessage(watchPingChannelName, pingMessage);
      await session.close();
    } catch (e) {
      print('Error publishing ping message: $e');
    }
  }

  /// Get recent ping messages from the ring buffer.
  List<PingMessage> getRecentPingMessages({int? limit}) {
    if (limit == null || limit >= _recentPingMessages.length) {
      return List.from(_recentPingMessages);
    }
    return _recentPingMessages
        .skip(_recentPingMessages.length - limit)
        .toList();
  }

  void removeRuleJob(int ruleId) {
    final taskId = ruleId.toString();
    scheduledTasks[taskId]?.cancel();
    scheduledTasks.remove(taskId);

    for (int i = 0; i < 7; i++) {
      final dayTaskId = '$taskId-$i';
      scheduledTasks[dayTaskId]?.cancel();
      scheduledTasks.remove(dayTaskId);
    }
  }

  void dispose() {
    cron.close();
    scheduledTasks.clear();
  }
}

class PingState {
  int failureCount = 0;
  int actionsTaken = 0;
}
