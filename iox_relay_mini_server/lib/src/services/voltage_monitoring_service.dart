import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/converter.dart';
import 'package:iox_relay_mini_server/src/services/notification_service.dart';

/// Monitors voltage readings against configurable thresholds and sends
/// email alerts when they are exceeded.
///
/// Uses Drift to load settings instead of Serverpod ORM.
/// Keeps threshold checking logic with cooldown and hysteresis (0.5V).
class VoltageMonitoringService {
  static final VoltageMonitoringService instance =
      VoltageMonitoringService._();

  VoltageMonitoringService._();

  Settings? _cachedSettings;
  DateTime? _settingsCacheTime;
  static const Duration _cacheExpiry = Duration(minutes: 5);

  double? _lastVoltage;
  bool _highVoltageAlertSent = false;
  bool _lowVoltageAlertSent = false;
  static const Duration _cooldownPeriod = Duration(minutes: 15);
  DateTime? _lastHighAlert;
  DateTime? _lastLowAlert;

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
      final row =
          await database.select(database.appSettings).getSingleOrNull();
      if (row == null) return null;

      _cachedSettings = settingsFromRow(row);
      _settingsCacheTime = now;
      return _cachedSettings;
    } catch (e) {
      print('Error loading settings for voltage monitoring: $e');
      return null;
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────

  /// Feed a new voltage reading to the monitor.
  void monitorVoltage(double voltage) {
    _lastVoltage = voltage;

    // Run voltage check in background to avoid blocking
    _checkVoltageThresholds(voltage).catchError((error) {
      print('Error in voltage monitoring: $error');
    });
  }

  // ── Threshold checking ─────────────────────────────────────────────────

  Future<void> _checkVoltageThresholds(double voltage) async {
    try {
      final settings = await _getSettings();
      if (settings == null || !settings.voltageNotificationEnabled) {
        return;
      }

      final now = DateTime.now();

      // Check high voltage threshold
      if (voltage > settings.voltageHighThreshold) {
        if (!_highVoltageAlertSent ||
            (_lastHighAlert != null &&
                now.difference(_lastHighAlert!).compareTo(_cooldownPeriod) >
                    0)) {
          print(
              'High voltage detected: ${voltage.toStringAsFixed(2)}V > ${settings.voltageHighThreshold.toStringAsFixed(2)}V');

          final success = await NotificationService.instance
              .sendVoltageAlertNotification(voltage, true);
          if (success) {
            _highVoltageAlertSent = true;
            _lastHighAlert = now;
          }
        }
      } else {
        // Reset high voltage alert when voltage returns to normal (0.5V hysteresis)
        if (_highVoltageAlertSent &&
            voltage <= (settings.voltageHighThreshold - 0.5)) {
          _highVoltageAlertSent = false;
        }
      }

      // Check low voltage threshold
      if (voltage < settings.voltageLowThreshold) {
        if (!_lowVoltageAlertSent ||
            (_lastLowAlert != null &&
                now.difference(_lastLowAlert!).compareTo(_cooldownPeriod) >
                    0)) {
          print(
              'Low voltage detected: ${voltage.toStringAsFixed(2)}V < ${settings.voltageLowThreshold.toStringAsFixed(2)}V');

          final success = await NotificationService.instance
              .sendVoltageAlertNotification(voltage, false);
          if (success) {
            _lowVoltageAlertSent = true;
            _lastLowAlert = now;
          }
        }
      } else {
        // Reset low voltage alert when voltage returns to normal (0.5V hysteresis)
        if (_lowVoltageAlertSent &&
            voltage >= (settings.voltageLowThreshold + 0.5)) {
          _lowVoltageAlertSent = false;
        }
      }
    } catch (e) {
      print('Error checking voltage thresholds: $e');
    }
  }

  /// Get current voltage status for debugging/monitoring.
  Map<String, dynamic> getVoltageStatus() {
    return {
      'lastVoltage': _lastVoltage,
      'highVoltageAlertSent': _highVoltageAlertSent,
      'lowVoltageAlertSent': _lowVoltageAlertSent,
      'lastHighAlert': _lastHighAlert?.toIso8601String(),
      'lastLowAlert': _lastLowAlert?.toIso8601String(),
    };
  }
}
