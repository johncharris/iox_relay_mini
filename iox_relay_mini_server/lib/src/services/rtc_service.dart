import 'dart:io';

/// Service for managing the hardware RTC (Real Time Clock)
///
/// Accessed via /dev/rtc0 using hwclock.
/// This service syncs system time from RTC on boot and updates RTC
/// when system time is manually set.
class RtcService {
  static final RtcService instance = RtcService._();

  bool _isAvailable = false;

  RtcService._();

  Future<void> init() async {
    try {
      // Check if RTC device exists
      final rtcDevice = File('/dev/rtc0');
      if (!await rtcDevice.exists()) {
        print('RTC: /dev/rtc0 not found - RTC not available');
        _isAvailable = false;
        return;
      }

      _isAvailable = true;
      print('RTC: Found /dev/rtc0');

      // Read RTC time
      final rtcTime = await _getRtcTime();
      if (rtcTime == null) {
        print('RTC: Unable to read RTC time');
        return;
      }

      final systemTime = DateTime.now();
      final timeDiff = rtcTime.difference(systemTime).abs();

      print('RTC: RTC time: ${rtcTime.toIso8601String()}');
      print('RTC: System time: ${systemTime.toIso8601String()}');
      print('RTC: Time difference: ${timeDiff.inSeconds} seconds');

      // If RTC time is significantly newer than system time (> 60 seconds),
      // sync system time from RTC
      if (rtcTime.isAfter(systemTime) && timeDiff.inSeconds > 60) {
        await _syncSystemFromRtc();
        print('RTC: System time updated from RTC');
      } else if (timeDiff.inSeconds > 5) {
        // System time is newer or different - update RTC
        await _syncRtcFromSystem();
        print('RTC: RTC updated from system time');
      } else {
        print('RTC: Times are in sync (diff: ${timeDiff.inSeconds}s)');
      }
    } catch (e) {
      print('RTC: Error initializing RTC: $e');
      _isAvailable = false;
    }
  }

  /// Read current time from RTC
  Future<DateTime?> _getRtcTime() async {
    try {
      final result = await Process.run('hwclock', ['--show', '--utc']);
      if (result.exitCode != 0) {
        print('RTC: hwclock --show failed: ${result.stderr}');
        return null;
      }

      // Parse hwclock output (format: "2026-02-19 23:15:30.123456+00:00")
      final output = result.stdout.toString().trim();
      print('RTC: hwclock output: $output');

      // Try parsing ISO 8601 format first
      try {
        return DateTime.parse(output);
      } catch (e) {
        // If that fails, try to extract date/time components manually
        // Format might be: "Thu 19 Feb 2026 11:15:30 PM UTC"
        print(
            'RTC: Unable to parse hwclock output, using system time as fallback');
        return null;
      }
    } catch (e) {
      print('RTC: Error reading RTC time: $e');
      return null;
    }
  }

  /// Sync system time from RTC
  Future<bool> _syncSystemFromRtc() async {
    try {
      final result = await Process.run('hwclock', ['--hctosys', '--utc']);
      if (result.exitCode != 0) {
        print('RTC: hwclock --hctosys failed: ${result.stderr}');
        return false;
      }
      return true;
    } catch (e) {
      print('RTC: Error syncing system from RTC: $e');
      return false;
    }
  }

  /// Sync RTC from system time
  Future<bool> _syncRtcFromSystem() async {
    try {
      final result = await Process.run('hwclock', ['--systohc', '--utc']);
      if (result.exitCode != 0) {
        print('RTC: hwclock --systohc failed: ${result.stderr}');
        return false;
      }
      return true;
    } catch (e) {
      print('RTC: Error syncing RTC from system: $e');
      return false;
    }
  }

  /// Set system time and sync to RTC
  ///
  /// This should be called when the user manually sets the time
  Future<bool> setDateTime(DateTime dateTime) async {
    if (!_isAvailable) {
      print('RTC: RTC not available, cannot set time');
      return false;
    }

    try {
      // Set system time using date command
      final epochSeconds = (dateTime.millisecondsSinceEpoch / 1000).floor();
      final dateResult = await Process.run('date', ['-s', '@$epochSeconds']);

      if (dateResult.exitCode != 0) {
        print('RTC: Failed to set system time: ${dateResult.stderr}');
        return false;
      }

      print('RTC: System time set to: ${dateTime.toIso8601String()}');

      // Sync to RTC
      final rtcSynced = await _syncRtcFromSystem();
      if (rtcSynced) {
        print('RTC: RTC updated from system time');
        return true;
      } else {
        print('RTC: Failed to sync RTC from system time');
        return false;
      }
    } catch (e) {
      print('RTC: Error setting date/time: $e');
      return false;
    }
  }

  /// Check if RTC is available
  bool get isAvailable => _isAvailable;

  /// Get current RTC time
  Future<DateTime?> getRtcTime() => _getRtcTime();

  /// Manually trigger sync from RTC to system
  Future<bool> syncFromRtc() => _syncSystemFromRtc();

  /// Manually trigger sync from system to RTC
  Future<bool> syncToRtc() => _syncRtcFromSystem();
}
