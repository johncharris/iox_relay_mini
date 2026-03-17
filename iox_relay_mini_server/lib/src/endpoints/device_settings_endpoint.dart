import 'dart:io';

import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/notification_service.dart';

/// Device-level settings: general info, SMTP / notifications, IOX Net,
/// reboot, and product information.
///
/// Simplified from the full IOX Relay – MQTT, Sparkplug, HMI, Modbus, and
/// data-publishing settings have been removed.
class DeviceSettingsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  // ── Queries ──────────────────────────────────────────────────────────

  /// Return the single settings row.
  Future<Settings> getSettings(Session session) async {
    final database = db.DatabaseProvider.instance;
    final row = await database.select(database.appSettings).getSingle();
    return settingsFromRow(row);
  }

  /// Seconds since the device was last started, or `null` if unknown.
  Future<int?> getUptimeSeconds(Session session) async {
    final database = db.DatabaseProvider.instance;
    final row = await database.select(database.appSettings).getSingle();
    if (row.deviceStartTime != null) {
      return DateTime.now().difference(row.deviceStartTime!).inSeconds;
    }
    return null;
  }

  // ── General settings ─────────────────────────────────────────────────

  Future<void> setGeneralSettings(
    Session session, {
    required String name,
    required String description,
    required String maintainerContactInfo,
    required String location,
  }) async {
    final database = db.DatabaseProvider.instance;
    final row = await database.select(database.appSettings).getSingle();

    await (database.update(database.appSettings)
          ..where((s) => s.id.equals(row.id)))
        .write(db.AppSettingsCompanion(
      name: Value(name),
      description: Value(description),
      maintainerContactInfo: Value(maintainerContactInfo),
      location: Value(location),
    ));
  }

  // ── SMTP & notification settings ─────────────────────────────────────

  Future<void> setSmtpSettings(
    Session session,
    String smtpHost,
    int smtpPort,
    String smtpUsername,
    String smtpPassword,
    String smtpFromEmail,
    String smtpFromName,
    bool smtpUseTls,
    bool smtpUseStartTls,
    bool relayNotificationEnabled,
    String relayNotificationEmail,
    bool deviceRestartNotificationEnabled,
    String deviceRestartNotificationEmail,
    bool voltageNotificationEnabled,
    String voltageNotificationEmail,
    double voltageHighThreshold,
    double voltageLowThreshold,
    bool relayNotificationPreventDuplicates,
    int relayNotificationCooldownMinutes,
  ) async {
    final database = db.DatabaseProvider.instance;
    final row = await database.select(database.appSettings).getSingle();

    await (database.update(database.appSettings)
          ..where((s) => s.id.equals(row.id)))
        .write(db.AppSettingsCompanion(
      smtpHost: Value(smtpHost),
      smtpPort: Value(smtpPort),
      smtpUsername: Value(smtpUsername),
      smtpPassword: Value(smtpPassword),
      smtpFromEmail: Value(smtpFromEmail),
      smtpFromName: Value(smtpFromName),
      smtpUseTls: Value(smtpUseTls),
      smtpUseStartTls: Value(smtpUseStartTls),
      relayNotificationEnabled: Value(relayNotificationEnabled),
      relayNotificationEmail: Value(relayNotificationEmail),
      deviceRestartNotificationEnabled:
          Value(deviceRestartNotificationEnabled),
      deviceRestartNotificationEmail:
          Value(deviceRestartNotificationEmail),
      voltageNotificationEnabled: Value(voltageNotificationEnabled),
      voltageNotificationEmail: Value(voltageNotificationEmail),
      voltageHighThreshold: Value(voltageHighThreshold),
      voltageLowThreshold: Value(voltageLowThreshold),
      relayNotificationPreventDuplicates:
          Value(relayNotificationPreventDuplicates),
      relayNotificationCooldownMinutes:
          Value(relayNotificationCooldownMinutes),
    ));
  }

  // ── IOX Net ──────────────────────────────────────────────────────────

  Future<void> setIoxNetSettings(
    Session session,
    bool ioxNetEnabled,
  ) async {
    final database = db.DatabaseProvider.instance;
    final row = await database.select(database.appSettings).getSingle();

    await (database.update(database.appSettings)
          ..where((s) => s.id.equals(row.id)))
        .write(db.AppSettingsCompanion(
      ioxNetEnabled: Value(ioxNetEnabled),
    ));
  }

  // ── SMTP Test ────────────────────────────────────────────────────────

  /// Send a test email using the supplied SMTP credentials.
  Future<SmtpTestResult> testSmtpConnection(
    Session session,
    String smtpHost,
    int smtpPort,
    String smtpUsername,
    String smtpPassword,
    String smtpFromEmail,
    String smtpFromName,
    bool smtpUseTls,
    bool smtpUseStartTls,
    String testRecipient,
  ) async {
    try {
      // Build a temporary Settings object with only the SMTP fields.
      final tempSettings = Settings(
        name: '',
        description: '',
        maintainerContactInfo: '',
        location: '',
        smtpHost: smtpHost,
        smtpPort: smtpPort,
        smtpUsername: smtpUsername,
        smtpPassword: smtpPassword,
        smtpFromEmail: smtpFromEmail,
        smtpFromName: smtpFromName,
        smtpUseTls: smtpUseTls,
        smtpUseStartTls: smtpUseStartTls,
      );

      return await NotificationService.instance.testSmtpConnection(
        settings: tempSettings,
        recipient: testRecipient,
      );
    } catch (e) {
      return SmtpTestResult(
        success: false,
        message: 'Connection test failed: $e',
      );
    }
  }

  // ── Device operations ────────────────────────────────────────────────

  /// Schedule a device reboot after a 5-second delay (so the HTTP response
  /// has time to arrive at the client).
  Future<bool> rebootDevice(Session session) async {
    try {
      session.log('Device reboot requested by user');

      Future.delayed(const Duration(seconds: 5), () async {
        try {
          print('Executing system reboot...');
          await Process.run('reboot', []);
        } catch (e) {
          print('Error executing reboot: $e');
        }
      });

      return true;
    } catch (e) {
      print('Error scheduling reboot: $e');
      return false;
    }
  }

  /// Return the product name and version.
  Future<ProductInfo> getProductInfo(Session session) async {
    return ProductInfo(
      productVersion: '1.0.0',
      productName: 'IOX Relay Mini',
    );
  }
}
