import 'package:dart_periphery/dart_periphery.dart';
import 'package:drift/drift.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/notification_service.dart';
import 'package:serverpod/serverpod.dart';

/// Service for controlling physical relays via GPIO and persisting state
/// changes into the Drift/SQLite database.
class RelayService {
  // Singleton instance
  static final RelayService instance = RelayService._();

  RelayService._();

  var gpios = <int, GPIO>{};
  bool gpioAvailable = true;

  // Track recent notifications to prevent duplicates
  final Map<String, DateTime> _lastNotificationTimes = {};
  static const Duration _maxTrackingTime = Duration(hours: 24);

  // ── Initialisation ─────────────────────────────────────────────────────

  Future<void> initRelays() async {
    final database = db.DatabaseProvider.instance;

    // Load all relays from the database
    final relayRows = await (database.select(database.relays)
          ..orderBy([(r) => OrderingTerm.asc(r.relayNumber)]))
        .get();

    for (final row in relayRows) {
      // Reset relay to its default state if needed
      if (row.state != row.defaultRelayState) {
        await (database.update(database.relays)
              ..where((r) => r.id.equals(row.id)))
            .write(db.RelaysCompanion(state: Value(row.defaultRelayState)));
      }

      try {
        var gpio = GPIO.sysfs(row.gpioPin, GPIOdirection.gpioDirOut);
        gpios[row.relayNumber] = gpio;
        print(
            'Successfully initialized relay ${row.relayNumber} on GPIO${row.gpioPin}');
      } catch (e) {
        print('Error initializing GPIO for relay ${row.relayNumber}: $e');
        gpioAvailable = false;
      }
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────

  /// Set the energized state of a relay and optionally fire notifications.
  Future<void> setRelayEnergizedState(
    Relay relay,
    RelayState relayState,
    RelayTriggerSource triggerSource, [
    int? ruleId,
    String? reason,
  ]) async {
    final database = db.DatabaseProvider.instance;

    RelayRule? relayRule;
    if (ruleId != null) {
      final ruleRow = await (database.select(database.relayRules)
            ..where((r) => r.id.equals(ruleId)))
          .getSingleOrNull();
      if (ruleRow != null) {
        relayRule = relayRuleFromRow(ruleRow);
      }
    }

    final relayEvent = RelayEvent(
      relayId: relay.id!,
      state: relayState,
      triggerSource: triggerSource,
      timestamp: DateTime.now(),
      reason: reason,
    );
    await setRelayState(relayEvent);

    // Send email notification if enabled (run in background)
    _sendRelayNotification(relay, relayState, triggerSource, reason, relayRule)
        .catchError(
            (error) => print('Error sending relay notification email: $error'));
  }

  /// Cycle a relay: flip to opposite state, wait, flip back.
  Future<void> cycleRelay(
    int relayId,
    RelayTriggerSource triggerSource, [
    int? ruleId,
    String? reason,
  ]) async {
    final database = db.DatabaseProvider.instance;

    final relayRow = await (database.select(database.relays)
          ..where((r) => r.id.equals(relayId)))
        .getSingleOrNull();
    if (relayRow == null) {
      throw Exception('Relay with id $relayId not found');
    }
    final relay = relayFromRow(relayRow);

    RelayRule? relayRule;
    if (ruleId != null) {
      final ruleRow = await (database.select(database.relayRules)
            ..where((r) => r.id.equals(ruleId)))
          .getSingleOrNull();
      if (ruleRow != null) {
        relayRule = relayRuleFromRow(ruleRow);
      }
    }

    // Send cycle notification (only one email for the cycle operation)
    _sendRelayCycleNotification(relay, triggerSource, reason, relayRule)
        .catchError((error) =>
            print('Error sending relay cycle notification email: $error'));

    // Perform the cycle without sending individual state-change notifications
    await _setRelayStateWithoutNotification(
      relay,
      relay.defaultRelayState == RelayState.energized
          ? RelayState.deEnergized
          : RelayState.energized,
      triggerSource,
      ruleId,
    );
    await Future.delayed(Duration(seconds: relay.cycleDurationSec));
    await _setRelayStateWithoutNotification(
      relay,
      relay.defaultRelayState == RelayState.energized
          ? RelayState.energized
          : RelayState.deEnergized,
      triggerSource,
      ruleId,
    );
  }

  // ── Internal helpers ───────────────────────────────────────────────────

  /// Set relay state without sending email notification.
  Future<void> _setRelayStateWithoutNotification(
    Relay relay,
    RelayState relayState,
    RelayTriggerSource triggerSource, [
    int? ruleId,
  ]) async {
    final relayEvent = RelayEvent(
      relayId: relay.id!,
      state: relayState,
      triggerSource: triggerSource,
      timestamp: DateTime.now(),
    );
    await setRelayState(relayEvent);
  }

  /// Core method: persist relay event, update relay row, drive GPIO,
  /// publish via WebSocket.
  Future<void> setRelayState(RelayEvent relayEvent,
      [bool publish = true]) async {
    final database = db.DatabaseProvider.instance;

    final relayRow = await (database.select(database.relays)
          ..where((r) => r.id.equals(relayEvent.relayId)))
        .getSingleOrNull();
    if (relayRow == null) {
      throw Exception('Relay with id ${relayEvent.relayId} not found');
    }

    // Insert relay event into SQLite
    await _insertRelayEvent(relayEvent);

    // Update relay state in database
    await (database.update(database.relays)
          ..where((r) => r.id.equals(relayEvent.relayId)))
        .write(db.RelaysCompanion(state: Value(relayEvent.state.index)));

    // Drive GPIO
    if (gpioAvailable) {
      var gpio = gpios[relayRow.relayNumber];
      if (gpio != null) {
        gpio.write(relayEvent.state == RelayState.energized);
      }
    }

    // Publish via WebSocket
    final updatedRelay = relayFromRow(relayRow).copyWith(
      state: relayEvent.state,
    );
    await NotificationService.instance.publishRelayState(updatedRelay);
  }

  /// Insert a relay event row into the Drift relay_events table.
  Future<void> _insertRelayEvent(RelayEvent relayEvent) async {
    try {
      final database = db.DatabaseProvider.instance;
      await database.into(database.relayEvents).insert(
            db.RelayEventsCompanion.insert(
              relayId: relayEvent.relayId,
              timestamp: relayEvent.timestamp,
              state: relayEvent.state.index,
              triggerSource: relayEvent.triggerSource.index,
              reason: Value(relayEvent.reason),
              ruleId: Value(relayEvent.rule?.id),
            ),
          );
    } catch (e) {
      print('Error inserting relay event: $e');
      rethrow;
    }
  }

  /// Publish current relay states via WebSocket.
  Future<void> publishRelayStates() async {
    final database = db.DatabaseProvider.instance;
    final relayRows = await (database.select(database.relays)
          ..orderBy([(r) => OrderingTerm.asc(r.relayNumber)]))
        .get();

    for (final row in relayRows) {
      final relay = relayFromRow(row);
      NotificationService.instance.publishRelayState(relay);
    }
  }

  // ── Email notifications ────────────────────────────────────────────────

  Future<void> _sendRelayNotification(
    Relay relay,
    RelayState newState,
    RelayTriggerSource triggerSource,
    String? reason,
    RelayRule? rule,
  ) async {
    try {
      final database = db.DatabaseProvider.instance;
      final settingsRow =
          await database.select(database.appSettings).getSingleOrNull();
      if (settingsRow == null) return;
      final settings = settingsFromRow(settingsRow);

      if (!settings.relayNotificationEnabled ||
          settings.relayNotificationEmail.isEmpty) {
        return;
      }

      // Check for duplicate prevention
      if (settings.relayNotificationPreventDuplicates) {
        final notificationKey = '${relay.id}_${newState.name}_$triggerSource';
        final now = DateTime.now();
        final cooldownDuration =
            Duration(minutes: settings.relayNotificationCooldownMinutes);

        _cleanupOldNotifications(now);

        final lastNotification = _lastNotificationTimes[notificationKey];
        if (lastNotification != null &&
            now.difference(lastNotification).compareTo(cooldownDuration) < 0) {
          print(
              'Skipping duplicate relay notification for ${relay.name} (cooldown: ${settings.relayNotificationCooldownMinutes} minutes)');
          _lastNotificationTimes[notificationKey] = now;
          return;
        }
        _lastNotificationTimes[notificationKey] = now;
      }

      String action =
          newState == RelayState.energized ? 'turned ON' : 'turned OFF';
      String triggerReason = _getTriggerReason(triggerSource, reason, rule);

      final now = DateTime.now();
      final formattedTime = '${now.toLocal()}';

      final subject = 'Relay Alert: ${relay.name} $action';
      final message = '''
Relay Status Change Notification

Device Name: ${settings.name}
Relay: ${relay.name} (Relay #${relay.relayNumber})
Action: $action
Time: $formattedTime
Reason: $triggerReason

Device Location: ${settings.location}
${settings.description.isNotEmpty ? 'Device Description: ${settings.description}' : ''}

This is an automated notification from the IOX Router System.
''';

      await NotificationService.instance.sendEmail(
        recipient: settings.relayNotificationEmail,
        subject: subject,
        message: message,
      );
    } catch (e) {
      print('Error sending relay notification email: $e');
    }
  }

  Future<void> _sendRelayCycleNotification(
    Relay relay,
    RelayTriggerSource triggerSource,
    String? reason,
    RelayRule? rule,
  ) async {
    try {
      final database = db.DatabaseProvider.instance;
      final settingsRow =
          await database.select(database.appSettings).getSingleOrNull();
      if (settingsRow == null) return;
      final settings = settingsFromRow(settingsRow);

      if (!settings.relayNotificationEnabled ||
          settings.relayNotificationEmail.isEmpty) {
        return;
      }

      // Check for duplicate prevention
      if (settings.relayNotificationPreventDuplicates) {
        final notificationKey = '${relay.id}_cycle_$triggerSource';
        final now = DateTime.now();
        final cooldownDuration =
            Duration(minutes: settings.relayNotificationCooldownMinutes);

        _cleanupOldNotifications(now);

        final lastNotification = _lastNotificationTimes[notificationKey];
        if (lastNotification != null &&
            now.difference(lastNotification).compareTo(cooldownDuration) < 0) {
          print(
              'Skipping duplicate relay cycle notification for ${relay.name} (cooldown: ${settings.relayNotificationCooldownMinutes} minutes)');
          _lastNotificationTimes[notificationKey] = now;
          return;
        }
        _lastNotificationTimes[notificationKey] = now;
      }

      String triggerReason = _getTriggerReason(triggerSource, reason, rule);

      final now = DateTime.now();
      final formattedTime = '${now.toLocal()}';

      final subject = 'Relay Alert: ${relay.name} CYCLED';
      final message = '''
Relay Cycle Notification

Device Name: ${settings.name}
Relay: ${relay.name} (Relay #${relay.relayNumber})
Action: CYCLED (${relay.cycleDurationSec} second cycle)
Time: $formattedTime
Reason: $triggerReason

Cycle Details:
- Initial state: ${relay.defaultRelayState == RelayState.energized ? 'ON' : 'OFF'}
- Switched to: ${relay.defaultRelayState == RelayState.energized ? 'OFF' : 'ON'}
- Duration: ${relay.cycleDurationSec} seconds
- Returned to: ${relay.defaultRelayState == RelayState.energized ? 'ON' : 'OFF'}

Device Location: ${settings.location}
${settings.description.isNotEmpty ? 'Device Description: ${settings.description}' : ''}

This is an automated notification from the IOX Router System.
''';

      await NotificationService.instance.sendEmail(
        recipient: settings.relayNotificationEmail,
        subject: subject,
        message: message,
      );
    } catch (e) {
      print('Error sending relay cycle notification email: $e');
    }
  }

  void _cleanupOldNotifications(DateTime now) {
    final cutoffTime = now.subtract(_maxTrackingTime);
    _lastNotificationTimes.removeWhere(
        (key, time) => time.isBefore(cutoffTime));
  }

  String _getTriggerReason(
      RelayTriggerSource source, String? reason, RelayRule? rule) {
    if (reason != null && reason.isNotEmpty) {
      return reason;
    }

    switch (source) {
      case RelayTriggerSource.api:
        return 'Manual control via API/Web interface';
      case RelayTriggerSource.rule:
        if (rule != null) {
          return 'Automated rule: ${rule.trigger} at ${rule.hour}:${rule.minute.toString().padLeft(2, '0')}';
        }
        return 'Automated rule trigger';
    }
  }
}
