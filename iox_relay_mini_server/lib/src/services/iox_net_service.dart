import 'dart:io';
import 'package:serverpod/serverpod.dart';

/// Service for managing IoxNet VPN client using the ioxNet CLI.
///
/// IoxNet is a zero-configuration VPN that enables secure remote access.
/// This service manages the ioxNet daemon and provides status information.
///
/// Adapted for Serverpod Mini: the [initialize] method uses print() for
/// logging instead of session.log() since it may be called without a session.
/// All other methods still accept a Session for endpoint-driven logging.
class IoxNetService {
  static const String _managementUrl = 'https://net.iox.tools';

  /// Initialize ioxNet service - check if available.
  ///
  /// Note: The ioxNet systemd service is disabled by default and will only be
  /// enabled when the user provides a setup key via startIoxNet().
  static Future<void> initialize() async {
    try {
      print('Initializing IoxNet service...');

      // Check if ioxNet is installed
      final available = await isIoxNetAvailable();
      if (!available) {
        print('IoxNet is not installed on this system');
        return;
      }

      print('IoxNet CLI is available');

      // Check systemd service status
      final serviceStatus =
          await Process.run('systemctl', ['is-active', 'netbird.service']);
      if (serviceStatus.exitCode == 0) {
        print('IoxNet systemd service is active');
      } else {
        print(
            'IoxNet systemd service is disabled (will be enabled when configured)');
      }

      print('IoxNet service initialization complete');
    } catch (e, stackTrace) {
      print('ERROR: Failed to initialize ioxNet service: $e');
      print('Stack trace: $stackTrace');
      // Don't rethrow - ioxNet is optional, server should continue
    }
  }

  /// Check if ioxNet is installed on the system
  static Future<bool> isIoxNetAvailable() async {
    try {
      final result = await Process.run('netbird', ['version']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Get the system hostname
  static Future<String> getHostname(Session session) async {
    try {
      session.log('Reading system hostname...');
      final result = await Process.run('hostname', []);

      if (result.exitCode == 0) {
        final hostname = result.stdout.toString().trim();
        session.log('System hostname: $hostname');
        return hostname;
      } else {
        session.log('ERROR: Failed to read hostname: ${result.stderr}');
        return 'unknown';
      }
    } catch (e, stackTrace) {
      session.log('ERROR: Exception reading hostname: $e');
      session.log('Stack trace: $stackTrace');
      return 'unknown';
    }
  }

  /// Set the system hostname
  static Future<bool> setHostname(Session session, String hostname) async {
    try {
      session.log('Setting system hostname to: $hostname');

      // Validate hostname format
      final hostnameRegex = RegExp(
          r'^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)+$');
      if (!hostnameRegex.hasMatch(hostname)) {
        session.log(
            'ERROR: Invalid hostname format. Must be a fully qualified domain name (FQDN) with at least one dot.');
        return false;
      }

      // Set hostname using hostnamectl (systemd-based systems)
      final hostnameCtlResult =
          await Process.run('hostnamectl', ['set-hostname', hostname]);

      if (hostnameCtlResult.exitCode == 0) {
        session.log('Hostname set successfully using hostnamectl');
        return true;
      } else {
        // Fallback to hostname command
        session.log('hostnamectl failed, trying hostname command...');
        final hostnameResult = await Process.run('hostname', [hostname]);

        if (hostnameResult.exitCode == 0) {
          session.log('Hostname set successfully using hostname command');

          // Try to make it persistent by updating /etc/hostname
          try {
            final file = File('/etc/hostname');
            await file.writeAsString('$hostname\n');
            session.log('Updated /etc/hostname for persistence');
          } catch (e) {
            session.log('WARNING: Could not update /etc/hostname: $e');
            session.log(
                'Hostname set for current session but may not persist after reboot.');
          }

          return true;
        } else {
          session.log(
              'ERROR: Failed to set hostname: ${hostnameResult.stderr}');
          return false;
        }
      }
    } catch (e, stackTrace) {
      session.log('ERROR: Exception setting hostname: $e');
      session.log('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Check if ioxNet is running and get status information
  static Future<Map<String, dynamic>> getStatus(Session session) async {
    try {
      session.log('Checking ioxNet status...');

      // Check if ioxNet is available
      final available = await isIoxNetAvailable();
      if (!available) {
        session.log('ioxNet is not installed on this system');
        return {
          'available': false,
          'running': false,
          'needsConfiguration': false,
          'message': 'ioxNet is not installed on this system',
        };
      }

      // Get ioxNet status
      final result = await Process.run('netbird', ['status']);
      final output = result.stdout.toString();
      final stderr = result.stderr.toString();

      session.log('ioxNet status output:\n$output');
      if (stderr.isNotEmpty) {
        session.log('ioxNet status stderr:\n$stderr');
      }

      // Check if daemon is not running
      if (output.contains('Daemon is not running') ||
          stderr.contains('connection refused') ||
          stderr.contains('context deadline exceeded')) {
        session.log('IoxNet daemon is not running');
        return {
          'available': true,
          'running': false,
          'needsConfiguration': false,
          'message':
              'IoxNet daemon is not running. Please contact support.',
          'rawOutput': output,
        };
      }

      // Check if ioxNet needs login/configuration
      if (output.contains('Daemon status: NeedsLogin') ||
          output.contains('NeedsLogin')) {
        session.log('IoxNet daemon is running but needs configuration');
        return {
          'available': true,
          'running': false,
          'needsConfiguration': true,
          'message':
              'IoxNet daemon is ready. Enter a setup key below to connect.',
          'rawOutput': output,
        };
      }

      // IoxNet is connected - extract status info
      String message = '';
      final lines = output.split('\n');
      for (final line in lines) {
        if (line.contains('Status:') ||
            line.contains('IOX Net IP:') ||
            line.contains('Management:') ||
            line.contains('Peers:') ||
            line.contains('Daemon status:')) {
          message += '${line.trim()}\n';
        }
      }
      message = message.trim();
      if (message.isEmpty) {
        message = 'IoxNet is connected';
      }

      session.log('IoxNet is connected and running');

      return {
        'available': true,
        'running': true,
        'needsConfiguration': false,
        'message': message,
        'rawOutput': output,
      };
    } catch (e, stackTrace) {
      session.log('ERROR: Exception checking ioxNet status: $e');
      session.log('Stack trace: $stackTrace');
      return {
        'available': false,
        'running': false,
        'needsConfiguration': false,
        'message': 'Error checking ioxNet status: $e',
      };
    }
  }

  /// Start ioxNet with a setup key
  static Future<Map<String, dynamic>> startIoxNet(
      Session session, String setupKey) async {
    try {
      session.log('Starting ioxNet with setup key...');

      // Validate setup key
      if (setupKey.trim().isEmpty) {
        return {
          'success': false,
          'message': 'Setup key cannot be empty',
        };
      }

      // Check hostname first
      final hostname = await getHostname(session);
      if (hostname == 'unknown' || hostname.isEmpty) {
        return {
          'success': false,
          'message':
              'Hostname must be set before enabling IoxNet. Please set a hostname first.',
        };
      }

      // Prevent using the default hostname
      if (hostname == 'iox-router.local') {
        return {
          'success': false,
          'message':
              'Cannot enable IoxNet with the default hostname "iox-router.local". Please set a unique hostname first.',
        };
      }

      // Start ioxNet with management URL and setup key
      session.log(
          'Executing: ioxNet up --management-url $_managementUrl --setup-key ********');
      final result = await Process.run('netbird', [
        'up',
        '--management-url',
        _managementUrl,
        '--setup-key',
        setupKey.trim(),
      ]);

      final output = result.stdout.toString();
      final stderr = result.stderr.toString();

      session.log('ioxNet up output:\n$output');
      if (stderr.isNotEmpty) {
        session.log('ioxNet up stderr:\n$stderr');
      }

      if (result.exitCode == 0) {
        session.log('IoxNet started successfully');

        // Enable and start the systemd service
        session.log('Enabling ioxNet systemd service...');
        final enableResult = await Process.run(
            'systemctl', ['enable', '--now', 'ioxNet.service']);
        if (enableResult.exitCode == 0) {
          session.log('IoxNet systemd service enabled and started');
        } else {
          session.log(
              'WARNING: Failed to enable ioxNet systemd service: ${enableResult.stderr}');
          session
              .log('IoxNet is running but may not restart on reboot');
        }

        return {
          'success': true,
          'message': 'IoxNet started successfully\n$output',
        };
      } else {
        session.log(
            'ERROR: Failed to start ioxNet (exit code ${result.exitCode})');
        String errorMessage = 'Failed to start ioxNet';

        if (stderr.contains('invalid setup key') ||
            output.contains('invalid setup key')) {
          errorMessage =
              'Invalid setup key. Please check your setup key and try again.';
        } else if (stderr.contains('already running') ||
            output.contains('already running')) {
          errorMessage = 'IoxNet is already running.';
        } else if (stderr.contains('permission denied')) {
          errorMessage =
              'Permission denied. The server may need elevated privileges to run ioxNet.';
        } else if (stderr.isNotEmpty) {
          errorMessage = stderr;
        } else if (output.isNotEmpty) {
          errorMessage = output;
        }

        return {
          'success': false,
          'message': errorMessage,
        };
      }
    } catch (e, stackTrace) {
      session.log('ERROR: Exception starting ioxNet: $e');
      session.log('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Error starting ioxNet: $e',
      };
    }
  }

  /// Stop ioxNet
  static Future<Map<String, dynamic>> stopIoxNet(Session session) async {
    try {
      session.log('Stopping ioxNet...');

      final result = await Process.run('netbird', ['down']);

      final output = result.stdout.toString();
      final stderr = result.stderr.toString();

      session.log('ioxNet down output:\n$output');
      if (stderr.isNotEmpty) {
        session.log('ioxNet down stderr:\n$stderr');
      }

      if (result.exitCode == 0) {
        session.log('IoxNet stopped successfully');

        // Disable the systemd service
        session.log('Disabling ioxNet systemd service...');
        final disableResult = await Process.run(
            'systemctl', ['disable', '--now', 'ioxNet.service']);
        if (disableResult.exitCode == 0) {
          session.log('IoxNet systemd service disabled and stopped');
        } else {
          session.log(
              'WARNING: Failed to disable ioxNet systemd service: ${disableResult.stderr}');
        }

        return {
          'success': true,
          'message': 'IoxNet stopped successfully',
        };
      } else {
        session.log(
            'ERROR: Failed to stop ioxNet (exit code ${result.exitCode})');
        String errorMessage = 'Failed to stop ioxNet';

        if (stderr.contains('not running') ||
            output.contains('not running')) {
          errorMessage = 'IoxNet is not running.';
        } else if (stderr.isNotEmpty) {
          errorMessage = stderr;
        } else if (output.isNotEmpty) {
          errorMessage = output;
        }

        return {
          'success': false,
          'message': errorMessage,
        };
      }
    } catch (e, stackTrace) {
      session.log('ERROR: Exception stopping ioxNet: $e');
      session.log('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Error stopping ioxNet: $e',
      };
    }
  }

  /// Disable ioxNet completely - stops service, disables on boot, and
  /// masks the service.
  static Future<Map<String, dynamic>> disableIoxNet(
      Session session) async {
    try {
      session.log('Disabling ioxNet completely...');

      // First stop ioxNet if running
      session.log('Stopping ioxNet daemon...');
      final downResult = await Process.run('netbird', ['down']);
      session.log('netbird down: ${downResult.stdout}');
      if (downResult.stderr.toString().isNotEmpty) {
        session.log('netbird down stderr: ${downResult.stderr}');
      }

      // Stop the systemd service
      session.log('Stopping netbird.service...');
      final stopResult =
          await Process.run('systemctl', ['stop', 'netbird.service']);
      if (stopResult.exitCode != 0) {
        session.log(
            'WARNING: Failed to stop service: ${stopResult.stderr}');
      }

      // Disable the systemd service
      session.log('Disabling netbird.service...');
      final disableResult =
          await Process.run('systemctl', ['disable', 'netbird.service']);
      if (disableResult.exitCode != 0) {
        session.log(
            'WARNING: Failed to disable service: ${disableResult.stderr}');
      }

      // Mask the service to prevent it from being started by anything
      session.log('Masking netbird.service...');
      final maskResult =
          await Process.run('systemctl', ['mask', 'netbird.service']);
      if (maskResult.exitCode != 0) {
        session.log(
            'WARNING: Failed to mask service: ${maskResult.stderr}');
      }

      // Verify the service is disabled
      final statusResult = await Process.run(
          'systemctl', ['is-enabled', 'netbird.service']);
      final serviceStatus = statusResult.stdout.toString().trim();
      session.log('Service status after disable: $serviceStatus');

      if (serviceStatus == 'masked' || serviceStatus == 'disabled') {
        session.log('IoxNet service has been disabled and masked');
        return {
          'success': true,
          'message':
              'IoxNet has been disabled. The service will not run on this device.',
        };
      } else {
        session.log(
            'WARNING: Service may not be fully disabled. Status: $serviceStatus');
        return {
          'success': true,
          'message':
              'IoxNet has been stopped and disabled. Service status: $serviceStatus',
        };
      }
    } catch (e, stackTrace) {
      session.log('ERROR: Exception disabling ioxNet: $e');
      session.log('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Error disabling ioxNet: $e',
      };
    }
  }

  /// Enable ioxNet service (unmask and enable) - allows it to be started
  /// again. This reverses the effect of disableIoxNet.
  static Future<Map<String, dynamic>> enableIoxNet(
      Session session) async {
    try {
      session.log('Enabling ioxNet service...');

      // Unmask the service first
      session.log('Unmasking netbird.service...');
      final unmaskResult =
          await Process.run('systemctl', ['unmask', 'netbird.service']);
      if (unmaskResult.exitCode != 0) {
        session.log(
            'WARNING: Failed to unmask service: ${unmaskResult.stderr}');
      }

      // Enable the service
      session.log('Enabling netbird.service...');
      final enableResult =
          await Process.run('systemctl', ['enable', 'netbird.service']);
      if (enableResult.exitCode != 0) {
        session.log(
            'WARNING: Failed to enable service: ${enableResult.stderr}');
      }

      // Verify the service is enabled
      final statusResult = await Process.run(
          'systemctl', ['is-enabled', 'netbird.service']);
      final serviceStatus = statusResult.stdout.toString().trim();
      session.log('Service status after enable: $serviceStatus');

      if (serviceStatus == 'enabled') {
        session.log('IoxNet service has been enabled');
        return {
          'success': true,
          'message':
              'IoxNet service has been enabled. Use a setup key to connect.',
        };
      } else {
        return {
          'success': true,
          'message':
              'IoxNet service status: $serviceStatus. You may need to use a setup key to connect.',
        };
      }
    } catch (e, stackTrace) {
      session.log('ERROR: Exception enabling ioxNet: $e');
      session.log('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Error enabling ioxNet: $e',
      };
    }
  }
}
