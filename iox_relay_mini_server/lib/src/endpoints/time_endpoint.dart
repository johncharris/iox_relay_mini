import 'dart:io';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/rtc_service.dart';
import 'package:serverpod/server.dart';

class TimeEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<TimeInfo> getSystemTime(Session session) async {
    if (!Platform.isLinux) {
      return TimeInfo(
          timeZone: 'Etc/UTC', dateTime: DateTime.now(), ntp: false);
    }

    // Read timezone from /etc/timezone (Buildroot)
    String timeZone = 'Etc/UTC';
    try {
      final tzFile = File('/etc/timezone');
      if (await tzFile.exists()) {
        timeZone = (await tzFile.readAsString()).trim();
      } else {
        // Fallback: resolve /etc/localtime symlink
        final link = Link('/etc/localtime');
        if (await link.exists()) {
          final target = await link.resolveSymbolicLinks();
          // Extract timezone from path like /usr/share/zoneinfo/America/Denver
          final zoneinfoIndex = target.indexOf('zoneinfo/');
          if (zoneinfoIndex != -1) {
            timeZone = target.substring(zoneinfoIndex + 9);
          }
        }
      }
    } catch (e) {
      print('Time: Error reading timezone: $e');
    }

    // Check if NTP is running (ntpd or chronyd)
    bool ntp = false;
    try {
      final result = await Process.run('pgrep', ['-x', 'ntpd|chronyd']);
      ntp = result.exitCode == 0;
    } catch (_) {}

    return TimeInfo(
      dateTime: DateTime.now(),
      timeZone: timeZone,
      ntp: ntp,
    );
  }

  Future<TimeOperationResult> setTimeZone(
      Session session, String timezone) async {
    try {
      // Validate timezone exists
      final zoneFile = File('/usr/share/zoneinfo/$timezone');
      if (!await zoneFile.exists()) {
        return TimeOperationResult(
          status: 400,
          error: 'Invalid timezone: $timezone',
        );
      }

      // Update /etc/timezone
      await File('/etc/timezone').writeAsString('$timezone\n');

      // Update /etc/localtime symlink
      final localtime = Link('/etc/localtime');
      if (await localtime.exists()) {
        await localtime.delete();
      }
      await localtime.create('/usr/share/zoneinfo/$timezone');

      // Sync RTC
      await RtcService.instance.syncToRtc();

      return TimeOperationResult(
        status: 200,
        message: 'Timezone set to $timezone',
      );
    } catch (e) {
      return TimeOperationResult(
        status: 500,
        error: e.toString(),
      );
    }
  }

  Future<TimeOperationResult> setHardwareClock(
    Session session,
    DateTime dateTime,
  ) async {
    try {
      // Set system time
      final epochSeconds = (dateTime.millisecondsSinceEpoch / 1000).floor();
      final dateResult = await Process.run('date', ['-s', '@$epochSeconds']);
      if (dateResult.exitCode != 0) {
        return TimeOperationResult(
          status: 500,
          error: 'Failed to set system time: ${dateResult.stderr}',
        );
      }

      // Sync to RTC
      await RtcService.instance.setDateTime(dateTime);

      return TimeOperationResult(
        status: 200,
        message: 'Hardware clock set successfully',
      );
    } catch (e) {
      return TimeOperationResult(
        status: 500,
        error: e.toString(),
      );
    }
  }
}
