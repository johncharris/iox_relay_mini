import 'dart:convert';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/generated/protocol.dart';

// ── Relay ──────────────────────────────────────────────────────────────────

/// Convert a Drift [db.Relay] row to a Serverpod protocol [Relay].
Relay relayFromRow(db.Relay row, {List<RelayRule>? rules}) {
  return Relay(
    id: row.id,
    relayNumber: row.relayNumber,
    name: row.name,
    state: RelayState.values[row.state],
    gpioPin: row.gpioPin,
    showCycleOption: row.showCycleOption,
    showOnOffOption: row.showOnOffOption,
    showOnHomeScreen: row.showOnHomeScreen,
    cycleDurationSec: row.cycleDurationSec,
    redIsEnergized: row.redIsEnergized,
    onText: row.onText,
    offText: row.offText,
    defaultRelayState: RelayState.values[row.defaultRelayState],
    cycleButtonLabel: row.cycleButtonLabel,
    turnOnButtonLabel: row.turnOnButtonLabel,
    turnOffButtonLabel: row.turnOffButtonLabel,
    rules: rules,
  );
}

// ── RelayRule ───────────────────────────────────────────────────────────────

/// Convert a Drift [db.RelayRule] row to a Serverpod protocol [RelayRule].
RelayRule relayRuleFromRow(db.RelayRule row) {
  Set<int>? days;
  if (row.days != null && row.days!.isNotEmpty) {
    days = (jsonDecode(row.days!) as List).map((e) => e as int).toSet();
  }

  return RelayRule(
    id: row.id,
    relayId: row.relayId,
    action: RelayAction.values[row.action],
    trigger: RelayTrigger.values[row.trigger],
    hour: row.hour,
    minute: row.minute,
    weekDay: row.weekDay,
    disabled: row.disabled,
    days: days,
    pingInequality: PingInequality.values[row.pingInequality],
    pingAddress1: row.pingAddress1,
    pingAddress2: row.pingAddress2,
    pingFrequency: row.pingFrequency,
    pingFailuresBeforeAction: row.pingFailuresBeforeAction,
    pingWaitAfterActionSeconds: row.pingWaitAfterActionSeconds,
    retryCount: row.retryCount,
  );
}

// ── RelayEvent ─────────────────────────────────────────────────────────────

/// Convert a Drift [db.RelayEvent] row to a Serverpod protocol [RelayEvent].
RelayEvent relayEventFromRow(db.RelayEvent row) {
  return RelayEvent(
    id: row.id,
    relayId: row.relayId,
    timestamp: row.timestamp,
    state: RelayState.values[row.state],
    triggerSource: RelayTriggerSource.values[row.triggerSource],
    reason: row.reason,
  );
}

// ── Settings ───────────────────────────────────────────────────────────────

/// Convert a Drift [db.AppSetting] row to a Serverpod protocol [Settings].
Settings settingsFromRow(db.AppSetting row) {
  return Settings(
    id: row.id,
    name: row.name,
    description: row.description,
    maintainerContactInfo: row.maintainerContactInfo,
    location: row.location,
    smtpHost: row.smtpHost,
    smtpPort: row.smtpPort,
    smtpUsername: row.smtpUsername,
    smtpPassword: row.smtpPassword,
    smtpFromEmail: row.smtpFromEmail,
    smtpFromName: row.smtpFromName,
    smtpUseTls: row.smtpUseTls,
    smtpUseStartTls: row.smtpUseStartTls,
    relayNotificationEnabled: row.relayNotificationEnabled,
    relayNotificationEmail: row.relayNotificationEmail,
    relayNotificationPreventDuplicates: row.relayNotificationPreventDuplicates,
    relayNotificationCooldownMinutes: row.relayNotificationCooldownMinutes,
    deviceRestartNotificationEnabled: row.deviceRestartNotificationEnabled,
    deviceRestartNotificationEmail: row.deviceRestartNotificationEmail,
    voltageNotificationEnabled: row.voltageNotificationEnabled,
    voltageNotificationEmail: row.voltageNotificationEmail,
    voltageHighThreshold: row.voltageHighThreshold,
    voltageLowThreshold: row.voltageLowThreshold,
    ioxNetEnabled: row.ioxNetEnabled,
    deviceStartTime: row.deviceStartTime,
  );
}

// ── VoltageReading ────────────────────────────────────────────────────

/// Convert a Drift [db.VoltageReading] row to a Serverpod protocol [VoltageReading].
VoltageReading voltageReadingFromRow(db.VoltageReading row) {
  return VoltageReading(
    id: row.id,
    timestamp: row.timestamp,
    voltage: row.voltage,
  );
}

// ── PortForward ────────────────────────────────────────────────────────────

/// Convert a Drift [db.PortForward] row to a Serverpod protocol [PortForward].
PortForward portForwardFromRow(db.PortForward row) {
  return PortForward(
    id: row.id,
    name: row.name,
    externalPortStart: row.externalPortStart,
    externalPortEnd: row.externalPortEnd,
    internalPortStart: row.internalPortStart,
    internalPortEnd: row.internalPortEnd,
    targetHost: row.targetHost,
    protocol: PortForwardProtocol.values.firstWhere(
      (e) => e.name == row.protocol,
      orElse: () => PortForwardProtocol.tcp,
    ),
    isEnabled: row.isEnabled,
    description: row.description,
  );
}
