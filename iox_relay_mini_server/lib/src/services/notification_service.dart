import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart';
import 'package:serverpod/serverpod.dart';

/// Simplified notification service for IOX Relay Mini.
///
/// - SMTP email only (no OAuth, no MQTT, no Sparkplug)
/// - WebSocket relay state publishing
/// - Voltage alert and device restart notifications
/// - SMTP connection testing
class NotificationService {
  static final NotificationService instance = NotificationService._();

  static const relayUpdatedChannel = 'relay-updated';

  NotificationService._();

  Settings? _cachedSettings;
  DateTime? _settingsCacheTime;
  static const Duration _cacheExpiry = Duration(minutes: 5);

  // ── Settings cache ─────────────────────────────────────────────────────

  Future<Settings?> _getSettings() async {
    final now = DateTime.now();
    if (_cachedSettings != null &&
        _settingsCacheTime != null &&
        now.difference(_settingsCacheTime!).compareTo(_cacheExpiry) < 0) {
      return _cachedSettings;
    }

    try {
      final database = db.DatabaseProvider.instance;
      final row = await database.select(database.appSettings).getSingleOrNull();
      if (row == null) return null;

      _cachedSettings = settingsFromRow(row);
      _settingsCacheTime = now;
      return _cachedSettings;
    } catch (e) {
      print('Error loading settings for notifications: $e');
      return null;
    }
  }

  /// Invalidate the cached settings so the next call re-reads from DB.
  void invalidateSettingsCache() {
    _cachedSettings = null;
    _settingsCacheTime = null;
  }

  // ── WebSocket relay state publishing ───────────────────────────────────

  /// Publish a relay state change to the WebSocket channel.
  Future<void> publishRelayState(Relay relay) async {
    try {
      final session = await Serverpod.instance.createSession();
      await session.messages.postMessage(relayUpdatedChannel, relay);
      await session.close();
    } catch (e) {
      print('Error publishing relay state: $e');
    }
  }

  // ── SMTP email ─────────────────────────────────────────────────────────

  /// Send an email using the configured SMTP settings.
  Future<bool> sendEmail({
    required String recipient,
    required String subject,
    required String message,
    Map<String, String>? templateVariables,
  }) async {
    try {
      final settings = await _getSettings();
      if (settings == null) {
        print('Settings not configured - cannot send email');
        return false;
      }

      // Apply template variable substitution
      String finalSubject = subject;
      String finalMessage = message;

      if (templateVariables != null) {
        for (final entry in templateVariables.entries) {
          final placeholder = '{${entry.key}}';
          finalSubject = finalSubject.replaceAll(placeholder, entry.value);
          finalMessage = finalMessage.replaceAll(placeholder, entry.value);
        }
      }

      return await _sendViaSmtp(
        recipient: recipient,
        subject: finalSubject,
        message: finalMessage,
        settings: settings,
      );
    } catch (e) {
      print('Failed to send email: $e');
      return false;
    }
  }

  /// Send email via traditional SMTP.
  Future<bool> _sendViaSmtp({
    required String recipient,
    required String subject,
    required String message,
    required Settings settings,
  }) async {
    if (settings.smtpHost.isEmpty || settings.smtpFromEmail.isEmpty) {
      print('SMTP not configured - cannot send email');
      return false;
    }

    // Configure SMTP
    final smtpServer = SmtpServer(
      settings.smtpHost,
      port: settings.smtpPort,
      username: settings.smtpUsername.isNotEmpty ? settings.smtpUsername : null,
      password: settings.smtpPassword.isNotEmpty ? settings.smtpPassword : null,
      ssl: settings.smtpUseTls,
      allowInsecure: !settings.smtpUseTls,
    );

    // Create email message
    final emailMessage = mailer.Message()
      ..from = mailer.Address(settings.smtpFromEmail, settings.smtpFromName)
      ..recipients.add(recipient)
      ..subject = subject
      ..text = message;

    // Send email
    await mailer.send(emailMessage, smtpServer);
    print('Email sent successfully via SMTP to $recipient');
    return true;
  }

  // ── Device restart notification ────────────────────────────────────────

  Future<bool> sendDeviceRestartNotification() async {
    try {
      final settings = await _getSettings();
      if (settings == null ||
          !settings.deviceRestartNotificationEnabled ||
          settings.deviceRestartNotificationEmail.isEmpty) {
        return false;
      }

      final now = DateTime.now();
      final formattedTime = '${now.toLocal()}';

      final subject = 'Device Alert: ${settings.name} Restarted';
      final body = '''
Device Restart Notification

Device Name: ${settings.name}
Time: $formattedTime
Location: ${settings.location}
${settings.description.isNotEmpty ? 'Description: ${settings.description}' : ''}

The IOX Router System has restarted. All relays have been reset to their default states.

Maintainer Contact: ${settings.maintainerContactInfo}

This is an automated notification from the IOX Router System.
''';

      return await sendEmail(
        recipient: settings.deviceRestartNotificationEmail,
        subject: subject,
        message: body,
      );
    } catch (e) {
      print('Error sending device restart notification: $e');
      return false;
    }
  }

  // ── Voltage alert notification ─────────────────────────────────────────

  Future<bool> sendVoltageAlertNotification(
      double currentVoltage, bool isHigh) async {
    try {
      final settings = await _getSettings();
      if (settings == null ||
          !settings.voltageNotificationEnabled ||
          settings.voltageNotificationEmail.isEmpty) {
        return false;
      }

      final now = DateTime.now();
      final formattedTime = '${now.toLocal()}';
      final alertType = isHigh ? 'HIGH' : 'LOW';
      final threshold =
          isHigh ? settings.voltageHighThreshold : settings.voltageLowThreshold;

      final subject = 'Voltage Alert: ${settings.name} - $alertType Voltage';
      final body = '''
Voltage Alert Notification

Device Name: ${settings.name}
Alert Type: $alertType VOLTAGE
Current Voltage: ${currentVoltage.toStringAsFixed(2)}V
Threshold: ${threshold.toStringAsFixed(2)}V
Time: $formattedTime
Location: ${settings.location}
${settings.description.isNotEmpty ? 'Description: ${settings.description}' : ''}

${isHigh ? 'The system voltage is above the configured high threshold. This may indicate overvoltage conditions.' : 'The system voltage is below the configured low threshold. This may indicate power supply issues or low battery.'}

Configured Thresholds:
- High Voltage Alert: ${settings.voltageHighThreshold.toStringAsFixed(2)}V
- Low Voltage Alert: ${settings.voltageLowThreshold.toStringAsFixed(2)}V

Maintainer Contact: ${settings.maintainerContactInfo}

This is an automated notification from the IOX Router System.
''';

      return await sendEmail(
        recipient: settings.voltageNotificationEmail,
        subject: subject,
        message: body,
      );
    } catch (e) {
      print('Error sending voltage alert notification: $e');
      return false;
    }
  }

  // ── SMTP test ──────────────────────────────────────────────────────────

  Future<SmtpTestResult> testSmtpConnection({
    required Settings settings,
    required String recipient,
  }) async {
    try {
      // Validate settings
      if (settings.smtpHost.isEmpty || settings.smtpFromEmail.isEmpty) {
        return SmtpTestResult(
          success: false,
          message: 'SMTP host and from email are required',
        );
      }

      // Configure SMTP
      final smtpServer = SmtpServer(
        settings.smtpHost,
        port: settings.smtpPort,
        username:
            settings.smtpUsername.isNotEmpty ? settings.smtpUsername : null,
        password:
            settings.smtpPassword.isNotEmpty ? settings.smtpPassword : null,
        ssl: settings.smtpUseTls,
        allowInsecure: !settings.smtpUseTls,
      );

      // Create test email message
      final emailMessage = mailer.Message()
        ..from =
            mailer.Address(settings.smtpFromEmail, settings.smtpFromName)
        ..recipients.add(recipient)
        ..subject = 'IOX Router System - SMTP Test'
        ..text = '''This is a test email from the IOX Router System.

Your SMTP configuration is working correctly!

Configuration details:
- SMTP Host: ${settings.smtpHost}
- SMTP Port: ${settings.smtpPort}
- From Email: ${settings.smtpFromEmail}
- From Name: ${settings.smtpFromName}
- TLS/SSL: ${settings.smtpUseTls ? 'Enabled' : 'Disabled'}
- STARTTLS: ${settings.smtpUseStartTls ? 'Enabled' : 'Disabled'}

Test timestamp: ${DateTime.now().toIso8601String()}

This email confirms that your SMTP settings are configured correctly and the system can send email notifications.''';

      // Send test email
      await mailer.send(emailMessage, smtpServer);

      return SmtpTestResult(
        success: true,
        message:
            'Test email sent successfully to $recipient. Please check your inbox.',
      );
    } catch (e) {
      // Parse the error message for more specific feedback
      String errorMessage = e.toString();

      if (errorMessage.contains('Authentication')) {
        return SmtpTestResult(
          success: false,
          message:
              'Authentication failed. Please check your username and password.',
        );
      } else if (errorMessage.contains('Connection')) {
        return SmtpTestResult(
          success: false,
          message:
              'Could not connect to SMTP server. Please check host and port.',
        );
      } else if (errorMessage.contains('TLS') ||
          errorMessage.contains('SSL')) {
        return SmtpTestResult(
          success: false,
          message:
              'TLS/SSL configuration error. Try toggling the security settings.',
        );
      } else {
        return SmtpTestResult(
          success: false,
          message:
              'Failed to send test email: ${errorMessage.length > 100 ? '${errorMessage.substring(0, 100)}...' : errorMessage}',
        );
      }
    }
  }
}
