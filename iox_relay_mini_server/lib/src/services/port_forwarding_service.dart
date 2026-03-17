import 'dart:io';
import 'package:serverpod/serverpod.dart';
import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import '../database/database.dart' as db;
import 'converter.dart';

/// Service for managing port forwarding rules using nftables.
///
/// This service provides a modern alternative to iptables-based port forwarding
/// by using the nftables framework. It handles the creation, management, and
/// removal of DNAT rules for incoming traffic redirection.
class PortForwardingService {
  static const String _tableName = 'iox_relay_nat';
  static const String _chainName = 'port_forwards';

  bool _initialized = false;
  final Map<int, String> _activeRules = {}; // Track rule handles by port forward ID

  /// Parse nftables error messages and provide user-friendly feedback
  static String _parseNftablesError(String stderr) {
    final error = stderr.toLowerCase();

    if (error.contains('permission denied') || error.contains('operation not permitted')) {
      return 'Insufficient permissions to configure firewall. The server needs root/sudo privileges.';
    }

    if (error.contains('no such file or directory') && error.contains('nft')) {
      return 'nftables is not installed on this system. Please install nftables to use port forwarding.';
    }

    if (error.contains('table') && error.contains('does not exist')) {
      return 'Firewall table not found. The port forwarding service may need to be reinitialized.';
    }

    if (error.contains('chain') && error.contains('does not exist')) {
      return 'Firewall chain not found. The port forwarding service may need to be reinitialized.';
    }

    if (error.contains('file exists')) {
      return 'A conflicting firewall rule already exists.';
    }

    if (error.contains('invalid argument') || error.contains('syntax error')) {
      return 'Invalid firewall rule configuration. Please check your port forwarding settings.';
    }

    if (error.contains('resource temporarily unavailable')) {
      return 'Firewall is temporarily busy. Please try again in a moment.';
    }

    if (error.contains('network is unreachable')) {
      return 'Network configuration error. Check that IP forwarding is enabled on the system.';
    }

    // If no specific pattern matches, return a cleaned version of the error
    // Remove common nftables noise
    String cleaned = stderr
        .replaceAll(RegExp(r'Error:?\s*'), '')
        .replaceAll(RegExp(r'nft:\s*'), '')
        .trim();

    if (cleaned.length > 200) {
      cleaned = '${cleaned.substring(0, 200)}...';
    }

    return cleaned.isNotEmpty ? cleaned : 'Unknown firewall configuration error';
  }

  /// Check if nftables is available on the system
  static Future<bool> isNftablesAvailable() async {
    try {
      final result = await Process.run('nft', ['--version']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Enable IP forwarding for port forwarding to work
  /// This configures both runtime and persistent settings
  Future<void> _enableIpForwarding(Session session) async {
    try {
      // Check current IP forwarding status
      session.log('Checking current IP forwarding status...');
      final checkResult = await Process.run('sysctl', ['net.ipv4.ip_forward']);

      if (checkResult.exitCode == 0) {
        final output = checkResult.stdout.toString().trim();
        session.log('Current IP forwarding status: $output');

        if (output.contains('net.ipv4.ip_forward = 1')) {
          session.log('IP forwarding is already enabled');
        } else {
          // Enable IP forwarding at runtime
          session.log('Enabling IP forwarding at runtime...');
          final enableResult = await Process.run('sysctl', ['-w', 'net.ipv4.ip_forward=1']);

          if (enableResult.exitCode != 0) {
            session.log('ERROR: Failed to enable IP forwarding: ${enableResult.stderr}');
            throw Exception('Failed to enable IP forwarding. The server needs root/sudo privileges. Error: ${enableResult.stderr}');
          }

          session.log('Enabled IP forwarding at runtime');
        }
      }

      // Make IP forwarding persistent across reboots
      session.log('Ensuring IP forwarding persists across reboots...');
      await _persistIpForwarding(session);

    } catch (e, stackTrace) {
      session.log('ERROR: Failed to configure IP forwarding: $e');
      session.log('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Make IP forwarding persistent by writing to sysctl configuration
  Future<void> _persistIpForwarding(Session session) async {
    try {
      const configFile = '/etc/sysctl.d/99-iox-relay-forwarding.conf';
      const configContent = '# IOX Router - Enable IP forwarding for port forwarding\nnet.ipv4.ip_forward=1\n';

      session.log('Writing IP forwarding configuration to $configFile...');

      // Check if the file already has the correct content
      try {
        final readResult = await Process.run('cat', [configFile]);
        if (readResult.exitCode == 0 && readResult.stdout.toString().contains('net.ipv4.ip_forward=1')) {
          session.log('IP forwarding persistence already configured in $configFile');
          return;
        }
      } catch (e) {
        // File doesn't exist or can't be read, will create it
        session.log('Configuration file does not exist yet, will create it');
      }

      // Write the configuration file
      final writeResult = await Process.run('sh', [
        '-c',
        'echo "$configContent" > $configFile',
      ], environment: {'configContent': configContent});

      if (writeResult.exitCode != 0) {
        session.log('WARNING: Failed to write persistent IP forwarding config: ${writeResult.stderr}');
        session.log('IP forwarding is enabled for this session but may not persist after reboot.');
        session.log('You may need to manually add "net.ipv4.ip_forward=1" to /etc/sysctl.conf or run as root.');
      } else {
        session.log('IP forwarding persistence configured in $configFile');
        session.log('IP forwarding will remain enabled after system reboots');
      }
    } catch (e) {
      session.log('WARNING: Failed to persist IP forwarding configuration: $e');
      session.log('IP forwarding is enabled for this session but may not persist after reboot.');
      // Don't rethrow - this is not critical enough to fail the entire initialization
    }
  }

  /// Initialize the nftables service and create required tables/chains
  Future<void> initialize(Session session) async {
    if (_initialized) {
      session.log('PortForwardingService already initialized');
      return;
    }

    try {
      session.log('=== STARTING PortForwardingService initialization ===');
      session.log('Checking if nftables is available...');

      // Check if nftables is available first
      final available = await isNftablesAvailable();
      session.log('nftables available: $available');
      if (!available) {
        throw Exception('nftables is not available on this system');
      }

      // Enable IP forwarding (required for port forwarding to work)
      session.log('Checking IP forwarding status...');
      await _enableIpForwarding(session);

      // Create nftables table
      session.log('Creating nftables table: $_tableName');
      final tableResult = await Process.run('nft', [
        'add', 'table', 'ip', _tableName
      ]);

      if (tableResult.exitCode != 0) {
        // Check if table already exists
        if (tableResult.stderr.toString().contains('File exists')) {
          session.log('Table $_tableName already exists');
        } else {
          session.log('ERROR creating table: ${tableResult.stderr}');
          final friendlyError = _parseNftablesError(tableResult.stderr.toString());
          throw Exception('Failed to create firewall table: $friendlyError');
        }
      } else {
        session.log('Created nftables table: $_tableName');
      }

      // Create PREROUTING chain for DNAT rules
      session.log('Creating nftables chain: $_chainName');
      final chainResult = await Process.run('nft', [
        'add', 'chain', 'ip', _tableName, _chainName,
        '{ type nat hook prerouting priority -100; policy accept; }'
      ]);

      if (chainResult.exitCode != 0) {
        // Check if chain already exists
        if (chainResult.stderr.toString().contains('File exists')) {
          session.log('Chain $_chainName already exists');
        } else {
          session.log('ERROR creating chain: ${chainResult.stderr}');
          final friendlyError = _parseNftablesError(chainResult.stderr.toString());
          throw Exception('Failed to create firewall chain: $friendlyError');
        }
      } else {
        session.log('Created nftables chain: $_chainName');
      }

      // Create POSTROUTING chain for MASQUERADE (return traffic)
      session.log('Creating POSTROUTING chain for masquerade');
      final postRoutingResult = await Process.run('nft', [
        'add', 'chain', 'ip', _tableName, 'postrouting',
        '{ type nat hook postrouting priority 100; policy accept; }'
      ]);

      if (postRoutingResult.exitCode != 0) {
        if (!postRoutingResult.stderr.toString().contains('File exists')) {
          session.log('WARNING: Failed to create postrouting chain: ${postRoutingResult.stderr}');
        }
      } else {
        session.log('Created postrouting chain');
      }

      // Create filter table and forward chain for allowing forwarded traffic
      session.log('Creating filter table and forward chain');
      final filterTableResult = await Process.run('nft', [
        'add', 'table', 'ip', 'iox_relay_filter'
      ]);

      if (filterTableResult.exitCode != 0 && !filterTableResult.stderr.toString().contains('File exists')) {
        session.log('WARNING: Failed to create filter table: ${filterTableResult.stderr}');
      }

      final forwardChainResult = await Process.run('nft', [
        'add', 'chain', 'ip', 'iox_relay_filter', 'forward',
        '{ type filter hook forward priority 0; policy accept; }'
      ]);

      if (forwardChainResult.exitCode != 0 && !forwardChainResult.stderr.toString().contains('File exists')) {
        session.log('WARNING: Failed to create forward chain: ${forwardChainResult.stderr}');
      } else {
        session.log('Created filter forward chain');
      }

      // Add base rule for established connections
      session.log('Adding rule for established connections');
      await Process.run('nft', [
        'add', 'rule', 'ip', 'iox_relay_filter', 'forward',
        'ct', 'state', 'established,related', 'accept'
      ]);

      _initialized = true;
      session.log('=== PortForwardingService initialization COMPLETED SUCCESSFULLY ===');

      // Verify the table was actually created
      session.log('Verifying table creation...');
      final verifyResult = await Process.run('nft', ['list', 'table', 'ip', _tableName]);
      if (verifyResult.exitCode == 0) {
        session.log('Table verification successful - table exists in kernel');
        session.log('Table contents:\n${verifyResult.stdout}');
      } else {
        session.log('Table verification failed');
        session.log('nft stderr: ${verifyResult.stderr}');
        final friendlyError = _parseNftablesError(verifyResult.stderr.toString());
        throw Exception('Firewall table verification failed: $friendlyError');
      }

      // Reconcile database with actual nftables state
      session.log('Reconciling port forwards with nftables...');
      await reconcilePortForwards(session);

    } catch (e, stackTrace) {
      session.log('=== FATAL ERROR: PortForwardingService initialization FAILED ===');
      session.log('Error type: ${e.runtimeType}');
      session.log('Error message: $e');
      session.log('Full stack trace:');
      session.log(stackTrace.toString());
      session.log('=== END ERROR DETAILS ===');
      rethrow;
    }
  }

  /// Create a port forwarding rule using nftables DNAT
  Future<void> createPortForward(Session session, PortForward portForward) async {
    session.log('PortForwardingService.createPortForward() called for: ${portForward.name}');
    session.log('Port forward details: external=${portForward.externalPortStart}${portForward.externalPortEnd != null ? '-${portForward.externalPortEnd}' : ''}, '
        'internal=${portForward.internalPortStart}${portForward.internalPortEnd != null ? '-${portForward.internalPortEnd}' : ''}, '
        'target=${portForward.targetHost}, protocol=${portForward.protocol}');

    if (!_initialized) {
      session.log('Service not initialized, calling initialize()');
      await initialize(session);
    }

    try {
      session.log('Creating DNAT rule(s) for port forward');

      // Determine protocol(s) to handle
      final protocols = <String>[];
      switch (portForward.protocol) {
        case PortForwardProtocol.tcp:
          protocols.add('tcp');
          break;
        case PortForwardProtocol.udp:
          protocols.add('udp');
          break;
        case PortForwardProtocol.both:
          protocols.addAll(['tcp', 'udp']);
          break;
      }

      final ruleHandles = <String>[];

      // Create rules for each protocol
      for (final protocol in protocols) {
        session.log('Creating DNAT rule for protocol: $protocol');

        // Handle port ranges - create individual rules for each port in the range
        final externalStart = portForward.externalPortStart;
        final externalEnd = portForward.externalPortEnd ?? portForward.externalPortStart;
        final internalStart = portForward.internalPortStart;

        for (int i = 0; i <= (externalEnd - externalStart); i++) {
          final externalPort = externalStart + i;
          final internalPort = internalStart + i;

          // Create the nftables rule
          final ruleCommand = [
            'add', 'rule', 'ip', _tableName, _chainName,
            protocol, 'dport', '$externalPort',
            'counter',
            'dnat', 'to', '${portForward.targetHost}:$internalPort'
          ];

          session.log('Applying nftables rule: nft ${ruleCommand.join(' ')}');
          final result = await Process.run('nft', ruleCommand);

          if (result.exitCode != 0) {
            session.log('ERROR applying nftables rule: ${result.stderr}');
            final friendlyError = _parseNftablesError(result.stderr.toString());
            throw Exception('Failed to create port forwarding rule for $protocol port $externalPort: $friendlyError');
          }

          session.log('Successfully applied nftables DNAT rule for port: $externalPort -> $internalPort (protocol: $protocol)');

          // Add corresponding FORWARD rule to allow the traffic
          session.log('Adding FORWARD rule for $protocol traffic to ${portForward.targetHost}:$internalPort');
          final forwardResult = await Process.run('nft', [
            'add', 'rule', 'ip', 'iox_relay_filter', 'forward',
            'ip', 'daddr', portForward.targetHost,
            protocol, 'dport', '$internalPort',
            'accept'
          ]);

          if (forwardResult.exitCode != 0) {
            session.log('WARNING: Failed to add FORWARD rule: ${forwardResult.stderr}');
          } else {
            session.log('Added FORWARD rule');
          }

          // Add MASQUERADE rule for return traffic (only once per port forward)
          if (i == 0 && protocol == protocols.first) { // Only add once per port forward
            session.log('Adding MASQUERADE rule for return traffic from ${portForward.targetHost}');
            final masqResult = await Process.run('nft', [
              'add', 'rule', 'ip', _tableName, 'postrouting',
              'ip', 'daddr', portForward.targetHost,
              'masquerade'
            ]);

            if (masqResult.exitCode != 0 && !masqResult.stderr.toString().contains('File exists')) {
              session.log('WARNING: Failed to add MASQUERADE rule: ${masqResult.stderr}');
            } else {
              session.log('Added MASQUERADE rule');
            }
          }

          // Get the rule handle for tracking
          final handleResult = await Process.run('nft', [
            '-a', 'list', 'table', 'ip', _tableName
          ]);

          if (handleResult.exitCode == 0) {
            // Extract the handle from the last rule added (this is a simplified approach)
            final lines = handleResult.stdout.toString().split('\n');
            final handleLine = lines.reversed.firstWhere(
              (line) => line.contains('handle') && line.contains('$protocol dport $externalPort'),
              orElse: () => '',
            );
            if (handleLine.isNotEmpty) {
              final match = RegExp(r'handle (\d+)').firstMatch(handleLine);
              if (match != null) {
                ruleHandles.add(match.group(1)!);
                session.log('DNAT rule handle: ${match.group(1)}');
              }
            }
          }

          // Also track FORWARD rule handle for cleanup
          final forwardHandleResult = await Process.run('nft', [
            '-a', 'list', 'chain', 'ip', 'iox_relay_filter', 'forward'
          ]);

          if (forwardHandleResult.exitCode == 0) {
            final lines = forwardHandleResult.stdout.toString().split('\n');
            final handleLine = lines.reversed.firstWhere(
              (line) => line.contains('handle') &&
                        line.contains(portForward.targetHost) &&
                        line.contains('dport $internalPort'),
              orElse: () => '',
            );
            if (handleLine.isNotEmpty) {
              final match = RegExp(r'handle (\d+)').firstMatch(handleLine);
              if (match != null) {
                ruleHandles.add('forward:${match.group(1)}');
                session.log('FORWARD rule handle: ${match.group(1)}');
              }
            }
          }
        }
      }

      // Track the rules for future deletion
      if (portForward.id != null) {
        _activeRules[portForward.id!] = ruleHandles.join(',');
        session.log('Tracking ${ruleHandles.length} rule handle(s) for port forward ID: ${portForward.id}');
      } else {
        session.log('WARNING: Port forward has no ID, cannot track rules for deletion');
      }

      final portRange = portForward.externalPortEnd != null
          ? '${portForward.externalPortStart}-${portForward.externalPortEnd}'
          : '${portForward.externalPortStart}';
      final internalPortRange = portForward.internalPortEnd != null
          ? '${portForward.internalPortStart}-${portForward.internalPortEnd}'
          : '${portForward.internalPortStart}';

      session.log('Created port forward: ${portForward.name} '
          '($portRange -> ${portForward.targetHost}:$internalPortRange) for ${portForward.protocol}');
    } catch (e, stackTrace) {
      session.log('ERROR: Failed to create port forward ${portForward.name}: $e');
      session.log('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Remove a port forwarding rule
  Future<void> removePortForward(Session session, PortForward portForward) async {
    session.log('PortForwardingService.removePortForward() called for: ${portForward.name}');

    if (!_initialized) {
      session.log('Service not initialized, calling initialize()');
      await initialize(session);
    }

    try {
      int removedCount = 0;

      // First try to remove rules using tracked handles if available
      if (portForward.id != null && _activeRules.containsKey(portForward.id!)) {
        final ruleHandles = _activeRules[portForward.id!]!.split(',');
        session.log('Found ${ruleHandles.length} tracked rule handle(s) for port forward ID: ${portForward.id}');

        for (final handle in ruleHandles) {
          if (handle.isNotEmpty) {
            if (handle.startsWith('forward:')) {
              // Remove FORWARD rule
              final forwardHandle = handle.substring(8);
              session.log('Removing FORWARD rule with handle: $forwardHandle');
              final result = await Process.run('nft', [
                'delete', 'rule', 'ip', 'iox_relay_filter', 'forward', 'handle', forwardHandle
              ]);

              if (result.exitCode != 0) {
                session.log('WARNING: Failed to remove FORWARD rule handle $forwardHandle: ${result.stderr}');
              } else {
                session.log('Successfully removed FORWARD rule handle: $forwardHandle');
                removedCount++;
              }
            } else {
              // Remove DNAT rule
              session.log('Removing DNAT rule with handle: $handle');
              final result = await Process.run('nft', [
                'delete', 'rule', 'ip', _tableName, _chainName, 'handle', handle
              ]);

              if (result.exitCode != 0) {
                session.log('WARNING: Failed to remove DNAT rule handle $handle: ${result.stderr}');
              } else {
                session.log('Successfully removed DNAT rule handle: $handle');
                removedCount++;
              }
            }
          }
        }

        _activeRules.remove(portForward.id!);
      } else {
        // Handles not tracked (service restarted) - find and remove rules by matching ports/protocol/target
        session.log('No tracked handles found - searching for rules by port/protocol/target');
        removedCount += await _removeRulesByMatching(session, portForward);
      }

      session.log('Removed port forward: ${portForward.name} ($removedCount rules removed)');
    } catch (e, stackTrace) {
      session.log('ERROR: Failed to remove port forward ${portForward.name}: $e');
      session.log('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Remove rules by matching port/protocol/target when handles are not tracked
  Future<int> _removeRulesByMatching(Session session, PortForward portForward) async {
    int removedCount = 0;

    // Determine protocols to search for
    final protocols = <String>[];
    switch (portForward.protocol) {
      case PortForwardProtocol.tcp:
        protocols.add('tcp');
        break;
      case PortForwardProtocol.udp:
        protocols.add('udp');
        break;
      case PortForwardProtocol.both:
        protocols.addAll(['tcp', 'udp']);
        break;
    }

    // Get port range
    final externalStart = portForward.externalPortStart;
    final externalEnd = portForward.externalPortEnd ?? portForward.externalPortStart;
    final internalStart = portForward.internalPortStart;

    // List all rules in DNAT chain with handles
    final listResult = await Process.run('nft', ['-a', 'list', 'table', 'ip', _tableName]);

    if (listResult.exitCode != 0) {
      session.log('ERROR: Failed to list nftables rules: ${listResult.stderr}');
      return removedCount;
    }

    final output = listResult.stdout.toString();
    final lines = output.split('\n');

    // Find and remove matching DNAT rules
    for (final protocol in protocols) {
      for (int i = 0; i <= (externalEnd - externalStart); i++) {
        final externalPort = externalStart + i;
        final internalPort = internalStart + i;
        final targetPattern = '${portForward.targetHost}:$internalPort';

        // Search for matching rule: "tcp dport 5022 ... dnat to 192.168.10.5:22 ... handle 123"
        for (final line in lines) {
          if (line.contains('$protocol dport $externalPort') &&
              line.contains('dnat to $targetPattern') &&
              line.contains('handle')) {
            // Extract handle number
            final handleMatch = RegExp(r'handle (\d+)').firstMatch(line);
            if (handleMatch != null) {
              final handle = handleMatch.group(1)!;
              session.log('Found matching DNAT rule: $protocol port $externalPort -> $targetPattern (handle: $handle)');

              // Remove the rule
              final deleteResult = await Process.run('nft', [
                'delete', 'rule', 'ip', _tableName, _chainName, 'handle', handle
              ]);

              if (deleteResult.exitCode == 0) {
                session.log('Removed DNAT rule handle: $handle');
                removedCount++;
              } else {
                session.log('WARNING: Failed to remove DNAT rule handle $handle: ${deleteResult.stderr}');
              }
            }
          }
        }
      }
    }

    // Find and remove matching FORWARD rules
    final forwardListResult = await Process.run('nft', ['-a', 'list', 'chain', 'ip', 'iox_relay_filter', 'forward']);

    if (forwardListResult.exitCode == 0) {
      final forwardOutput = forwardListResult.stdout.toString();
      final forwardLines = forwardOutput.split('\n');

      for (final protocol in protocols) {
        for (int i = 0; i <= (externalEnd - externalStart); i++) {
          final internalPort = internalStart + i;

          for (final line in forwardLines) {
            if (line.contains('ip daddr ${portForward.targetHost}') &&
                line.contains('$protocol dport $internalPort') &&
                line.contains('handle')) {
              final handleMatch = RegExp(r'handle (\d+)').firstMatch(line);
              if (handleMatch != null) {
                final handle = handleMatch.group(1)!;
                session.log('Found matching FORWARD rule for ${portForward.targetHost}:$internalPort (handle: $handle)');

                final deleteResult = await Process.run('nft', [
                  'delete', 'rule', 'ip', 'iox_relay_filter', 'forward', 'handle', handle
                ]);

                if (deleteResult.exitCode == 0) {
                  session.log('Removed FORWARD rule handle: $handle');
                  removedCount++;
                } else {
                  session.log('WARNING: Failed to remove FORWARD rule handle $handle: ${deleteResult.stderr}');
                }
              }
            }
          }
        }
      }
    }

    return removedCount;
  }

  /// Reconcile port forwards: remove orphaned nftables rules and ensure database rules are applied
  Future<void> reconcilePortForwards(Session session) async {
    try {
      print('=== RECONCILIATION: Starting port forward reconciliation ===');
      session.log('=== Starting port forward reconciliation ===');

      // Get all enabled port forwards from database via Drift/SQLite
      print('RECONCILIATION: Querying database for enabled port forwards...');
      final database = db.DatabaseProvider.instance;
      final rows = await (database.select(database.portForwards)..where((t) => t.isEnabled.equals(true))).get();
      final dbPortForwards = rows.map(portForwardFromRow).toList();
      print('RECONCILIATION: Found ${dbPortForwards.length} enabled port forwards in database');
      session.log('Found ${dbPortForwards.length} enabled port forwards in database');

      // Get all actual nftables DNAT rules
      print('RECONCILIATION: Listing nftables rules...');
      final listResult = await Process.run('nft', ['-a', 'list', 'table', 'ip', _tableName]);
      if (listResult.exitCode != 0) {
        print('RECONCILIATION ERROR: Failed to list nftables rules: ${listResult.stderr}');
        session.log('ERROR: Failed to list nftables rules: ${listResult.stderr}');
        return;
      }

      final output = listResult.stdout.toString();
      final lines = output.split('\n');
      print('RECONCILIATION: Got ${lines.length} lines from nftables');

      // Parse all DNAT rules from nftables
      final nftRules = <Map<String, dynamic>>[];
      for (final line in lines) {
        // Match lines like: tcp dport 5022 counter packets 28 bytes 1680 dnat to 192.168.10.5:22 # handle 123
        final match = RegExp(r'(tcp|udp)\s+dport\s+(\d+).*dnat\s+to\s+([\d\.]+):(\d+).*handle\s+(\d+)').firstMatch(line);
        if (match != null) {
          nftRules.add({
            'protocol': match.group(1),
            'externalPort': int.parse(match.group(2)!),
            'targetHost': match.group(3),
            'internalPort': int.parse(match.group(4)!),
            'handle': match.group(5),
          });
        }
      }
      print('RECONCILIATION: Found ${nftRules.length} DNAT rules in nftables');
      session.log('Found ${nftRules.length} DNAT rules in nftables');

      // Find orphaned rules (in nftables but not in enabled database records)
      // Build a set of expected rule signatures from the database
      print('RECONCILIATION: Building expected rules from database...');
      final expectedRules = <String>{};
      for (final dbForward in dbPortForwards) {
        final protocols = <String>[];
        switch (dbForward.protocol) {
          case PortForwardProtocol.tcp:
            protocols.add('tcp');
            break;
          case PortForwardProtocol.udp:
            protocols.add('udp');
            break;
          case PortForwardProtocol.both:
            protocols.addAll(['tcp', 'udp']);
            break;
        }

        final externalStart = dbForward.externalPortStart;
        final externalEnd = dbForward.externalPortEnd ?? dbForward.externalPortStart;
        final internalStart = dbForward.internalPortStart;

        for (final protocol in protocols) {
          for (int i = 0; i <= (externalEnd - externalStart); i++) {
            final externalPort = externalStart + i;
            final internalPort = internalStart + i;
            // Create a unique signature for this rule
            final signature = '$protocol:$externalPort:${dbForward.targetHost}:$internalPort';
            expectedRules.add(signature);
          }
        }
      }
      print('RECONCILIATION: Expected ${expectedRules.length} unique rules from database');

      // Check each nftables rule against expected rules
      print('RECONCILIATION: Checking for orphaned rules...');
      int orphanedCount = 0;
      final matchedRules = <String>{}; // Track which rules we've already matched

      for (final nftRule in nftRules) {
        final signature = '${nftRule['protocol']}:${nftRule['externalPort']}:${nftRule['targetHost']}:${nftRule['internalPort']}';

        // Check if this rule is expected AND hasn't been matched yet (detect duplicates)
        if (!expectedRules.contains(signature) || matchedRules.contains(signature)) {
          // This is an orphaned or duplicate rule - remove it
          final ruleType = matchedRules.contains(signature) ? 'duplicate' : 'orphaned';
          print('RECONCILIATION: Found $ruleType rule: ${nftRule['protocol']} port ${nftRule['externalPort']} -> ${nftRule['targetHost']}:${nftRule['internalPort']} (handle: ${nftRule['handle']})');
          session.log('Found $ruleType rule: ${nftRule['protocol']} port ${nftRule['externalPort']} -> ${nftRule['targetHost']}:${nftRule['internalPort']} (handle: ${nftRule['handle']})');

          final deleteResult = await Process.run('nft', [
            'delete', 'rule', 'ip', _tableName, _chainName, 'handle', nftRule['handle']
          ]);

          if (deleteResult.exitCode == 0) {
            print('RECONCILIATION: Removed $ruleType DNAT rule handle: ${nftRule['handle']}');
            session.log('Removed $ruleType DNAT rule handle: ${nftRule['handle']}');
            orphanedCount++;
          } else {
            print('RECONCILIATION WARNING: Failed to remove $ruleType rule: ${deleteResult.stderr}');
            session.log('WARNING: Failed to remove $ruleType rule: ${deleteResult.stderr}');
          }
        } else {
          // Mark this rule as matched
          matchedRules.add(signature);
        }
      }

      print('RECONCILIATION: Removed $orphanedCount orphaned/duplicate nftables rule(s)');
      session.log('Removed $orphanedCount orphaned/duplicate nftables rule(s)');

      // Check for missing rules (in database but not in nftables)
      int missingCount = 0;
      for (final dbForward in dbPortForwards) {
        final protocols = <String>[];
        switch (dbForward.protocol) {
          case PortForwardProtocol.tcp:
            protocols.add('tcp');
            break;
          case PortForwardProtocol.udp:
            protocols.add('udp');
            break;
          case PortForwardProtocol.both:
            protocols.addAll(['tcp', 'udp']);
            break;
        }

        final externalStart = dbForward.externalPortStart;
        final externalEnd = dbForward.externalPortEnd ?? dbForward.externalPortStart;
        final internalStart = dbForward.internalPortStart;

        for (final protocol in protocols) {
          for (int i = 0; i <= (externalEnd - externalStart); i++) {
            final externalPort = externalStart + i;
            final internalPort = internalStart + i;

            // Check if this rule exists in nftables
            bool exists = nftRules.any((nftRule) =>
                nftRule['protocol'] == protocol &&
                nftRule['externalPort'] == externalPort &&
                nftRule['targetHost'] == dbForward.targetHost &&
                nftRule['internalPort'] == internalPort);

            if (!exists) {
              session.log('Missing rule in nftables: ${dbForward.name} - $protocol port $externalPort -> ${dbForward.targetHost}:$internalPort');
              missingCount++;
            }
          }
        }
      }

      if (missingCount > 0) {
        print('RECONCILIATION: Found $missingCount missing rule(s) - reapplying all enabled port forwards');
        session.log('Found $missingCount missing rule(s) - reapplying all enabled port forwards');
        await applyAllPortForwards(session);
      }

      print('=== RECONCILIATION: Port forward reconciliation complete ===');
      session.log('=== Port forward reconciliation complete ===');
    } catch (e, stackTrace) {
      print('RECONCILIATION ERROR: $e');
      print('Stack trace: $stackTrace');
      session.log('ERROR during reconciliation: $e');
      session.log('Stack trace: $stackTrace');
      // Don't rethrow - reconciliation errors shouldn't prevent initialization
    }
  }

  /// Update an existing port forwarding rule
  Future<void> updatePortForward(Session session, PortForward oldForward, PortForward newForward) async {
    session.log('PortForwardingService.updatePortForward() called');
    final oldExtRange = oldForward.externalPortEnd != null
        ? '${oldForward.externalPortStart}-${oldForward.externalPortEnd}'
        : '${oldForward.externalPortStart}';
    final oldIntRange = oldForward.internalPortEnd != null
        ? '${oldForward.internalPortStart}-${oldForward.internalPortEnd}'
        : '${oldForward.internalPortStart}';
    final newExtRange = newForward.externalPortEnd != null
        ? '${newForward.externalPortStart}-${newForward.externalPortEnd}'
        : '${newForward.externalPortStart}';
    final newIntRange = newForward.internalPortEnd != null
        ? '${newForward.internalPortStart}-${newForward.internalPortEnd}'
        : '${newForward.internalPortStart}';

    session.log('Old forward: ${oldForward.name} ($oldExtRange -> ${oldForward.targetHost}:$oldIntRange)');
    session.log('New forward: ${newForward.name} ($newExtRange -> ${newForward.targetHost}:$newIntRange)');

    try {
      // For nftables, we remove the old rule and create a new one
      session.log('Removing old port forward rule');
      await removePortForward(session, oldForward);
      session.log('Creating new port forward rule');
      await createPortForward(session, newForward);
      session.log('Successfully updated port forward');
    } catch (e, stackTrace) {
      session.log('ERROR: Failed to update port forward: $e');
      session.log('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Apply all enabled port forwarding rules from the database
  Future<void> applyAllPortForwards(Session session) async {
    session.log('PortForwardingService.applyAllPortForwards() called');

    if (!_initialized) {
      session.log('Service not initialized, calling initialize()');
      await initialize(session);
    }

    try {
      session.log('Fetching enabled port forwards from database');
      // Get all enabled port forwards from database via Drift/SQLite
      final database = db.DatabaseProvider.instance;
      final rows = await (database.select(database.portForwards)..where((t) => t.isEnabled.equals(true))).get();
      final portForwards = rows.map(portForwardFromRow).toList();
      session.log('Found ${portForwards.length} enabled port forwards in database');

      // Clear existing rules in our chain
      session.log('Clearing existing rules from nftables chain');
      await _clearChainRules(session);

      // Apply each port forward rule
      session.log('Applying each port forward rule');
      for (final forward in portForwards) {
        session.log('Applying port forward: ${forward.name}');
        await createPortForward(session, forward);
      }

      session.log('Applied ${portForwards.length} port forwarding rules');
    } catch (e, stackTrace) {
      session.log('ERROR: Failed to apply port forwarding rules: $e');
      session.log('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Clear all rules from the port forwarding chain
  Future<void> _clearChainRules(Session session) async {
    session.log('PortForwardingService._clearChainRules() called');
    session.log('Active rules to clear: ${_activeRules.length}');

    try {
      // Delete all tracked rules
      for (final entry in _activeRules.entries) {
        final portForwardId = entry.key;
        final ruleHandles = entry.value.split(',');
        session.log('Removing ${ruleHandles.length} rule(s) for port forward ID: $portForwardId');

        for (final handle in ruleHandles) {
          if (handle.isNotEmpty) {
            if (handle.startsWith('forward:')) {
              // Remove FORWARD rule
              final forwardHandle = handle.substring(8);
              final result = await Process.run('nft', [
                'delete', 'rule', 'ip', 'iox_relay_filter', 'forward', 'handle', forwardHandle
              ]);

              if (result.exitCode != 0) {
                session.log('WARNING: Failed to remove FORWARD rule handle $forwardHandle: ${result.stderr}');
              } else {
                session.log('Successfully removed FORWARD rule handle: $forwardHandle');
              }
            } else {
              // Remove DNAT rule
              final result = await Process.run('nft', [
                'delete', 'rule', 'ip', _tableName, _chainName, 'handle', handle
              ]);

              if (result.exitCode != 0) {
                session.log('WARNING: Failed to remove DNAT rule handle $handle: ${result.stderr}');
              } else {
                session.log('Successfully removed DNAT rule handle: $handle');
              }
            }
          }
        }
      }

      _activeRules.clear();
      session.log('Successfully cleared all tracked rules');

      session.log('Cleared existing port forwarding rules');
    } catch (e, stackTrace) {
      session.log('ERROR: Failed to clear port forwarding rules: $e');
      session.log('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get the current status of the port forwarding service
  Future<PortForwardServiceStatusDto> getStatus(Session session) async {
    try {
      session.log('PortForwardingService.getStatus() called');
      final isAvailable = await isNftablesAvailable();
      session.log('nftables availability check: $isAvailable');

      if (!isAvailable) {
        session.log('nftables not available on system');
        return PortForwardServiceStatusDto(
          available: false,
          initialized: false,
          error: 'nftables not available on system',
        );
      }

      // Check IP forwarding status
      bool? ipForwardingEnabled;
      try {
        final checkResult = await Process.run('sysctl', ['net.ipv4.ip_forward']);
        if (checkResult.exitCode == 0) {
          ipForwardingEnabled = checkResult.stdout.toString().contains('net.ipv4.ip_forward = 1');
          session.log('IP forwarding enabled: $ipForwardingEnabled');
        }
      } catch (e) {
        session.log('WARNING: Could not check IP forwarding status: $e');
      }

      final status = PortForwardServiceStatusDto(
        available: true,
        initialized: _initialized,
        ipForwardingEnabled: ipForwardingEnabled,
        tableName: _tableName,
        chainName: _chainName,
        activeRules: _activeRules.length,
      );
      session.log('PortForwardingService status: ${status.toJson()}');
      return status;
    } catch (e, stackTrace) {
      session.log('ERROR in PortForwardingService.getStatus(): $e');
      session.log('Stack trace: $stackTrace');
      return PortForwardServiceStatusDto(
        available: false,
        initialized: false,
        error: e.toString(),
      );
    }
  }

  /// Validate a port forwarding rule before creation
  static String? validatePortForward(PortForward portForward) {
    // Check external port range
    if (portForward.externalPortStart < 1 || portForward.externalPortStart > 65535) {
      return 'External port start must be between 1 and 65535';
    }

    if (portForward.externalPortEnd != null) {
      if (portForward.externalPortEnd! < 1 || portForward.externalPortEnd! > 65535) {
        return 'External port end must be between 1 and 65535';
      }
      if (portForward.externalPortEnd! <= portForward.externalPortStart) {
        return 'External port end must be greater than port start';
      }
    }

    // Check internal port range
    if (portForward.internalPortStart < 1 || portForward.internalPortStart > 65535) {
      return 'Internal port start must be between 1 and 65535';
    }

    if (portForward.internalPortEnd != null) {
      if (portForward.internalPortEnd! < 1 || portForward.internalPortEnd! > 65535) {
        return 'Internal port end must be between 1 and 65535';
      }
      if (portForward.internalPortEnd! <= portForward.internalPortStart) {
        return 'Internal port end must be greater than port start';
      }
    }

    // Check that port ranges match in size
    final externalRange = portForward.externalPortEnd != null
        ? (portForward.externalPortEnd! - portForward.externalPortStart + 1)
        : 1;
    final internalRange = portForward.internalPortEnd != null
        ? (portForward.internalPortEnd! - portForward.internalPortStart + 1)
        : 1;

    if (externalRange != internalRange) {
      return 'External and internal port ranges must be the same size';
    }

    // Basic hostname/IP validation
    if (portForward.targetHost.trim().isEmpty) {
      return 'Target host cannot be empty';
    }

    // Validate target host format (basic check for IP or hostname)
    final hostRegex = RegExp(r'^[a-zA-Z0-9\.\-]+$');
    if (!hostRegex.hasMatch(portForward.targetHost)) {
      return 'Target host contains invalid characters. Use only letters, numbers, dots, and hyphens.';
    }

    return null; // No validation errors
  }

  /// Clean up resources
  Future<void> dispose() async {
    print('PortForwardingService.dispose() called');
    print('Cleaning up ${_activeRules.length} tracked rules');

    // Clean up tracked rules
    for (final entry in _activeRules.entries) {
      try {
        print('Disposing rules for port forward ID: ${entry.key}');
        final ruleHandles = entry.value.split(',');
        for (final handle in ruleHandles) {
          if (handle.isNotEmpty) {
            if (handle.startsWith('forward:')) {
              // Remove FORWARD rule
              final forwardHandle = handle.substring(8);
              await Process.run('nft', [
                'delete', 'rule', 'ip', 'iox_relay_filter', 'forward', 'handle', forwardHandle
              ]);
            } else {
              // Remove DNAT rule
              await Process.run('nft', [
                'delete', 'rule', 'ip', _tableName, _chainName, 'handle', handle
              ]);
            }
          }
        }
      } catch (e) {
        print('WARNING: Failed to remove rule during dispose for ID ${entry.key}: $e');
        // Ignore cleanup errors
      }
    }
    _activeRules.clear();
    _initialized = false;
    print('PortForwardingService disposed');
  }

  /// Get traffic statistics for all port forwarding rules from nftables counters.
  /// Returns a list of PortForwardTrafficStats with packet/byte counts per rule.
  Future<List<PortForwardTrafficStats>> getTrafficStats(Session session) async {
    final stats = <PortForwardTrafficStats>[];

    try {
      // List all rules in the port_forwards chain with handle numbers
      final result = await Process.run('nft', ['-a', 'list', 'chain', 'ip', _tableName, _chainName]);

      if (result.exitCode != 0) {
        session.log('Failed to list nftables rules for traffic stats: ${result.stderr}', level: LogLevel.warning);
        return stats;
      }

      final output = result.stdout.toString();
      final lines = output.split('\n');

      // Get database port forwards for name lookup via Drift/SQLite
      final database = db.DatabaseProvider.instance;
      final dbRows = await database.select(database.portForwards).get();
      final dbForwards = dbRows.map(portForwardFromRow).toList();
      final forwardsBySignature = <String, PortForward>{};
      for (final pf in dbForwards) {
        // Build signatures for all ports in this forward
        final protocols = <String>[];
        switch (pf.protocol) {
          case PortForwardProtocol.tcp:
            protocols.add('tcp');
            break;
          case PortForwardProtocol.udp:
            protocols.add('udp');
            break;
          case PortForwardProtocol.both:
            protocols.addAll(['tcp', 'udp']);
            break;
        }

        final externalStart = pf.externalPortStart;
        final externalEnd = pf.externalPortEnd ?? pf.externalPortStart;
        final internalStart = pf.internalPortStart;

        for (final protocol in protocols) {
          for (int i = 0; i <= (externalEnd - externalStart); i++) {
            final externalPort = externalStart + i;
            final internalPort = internalStart + i;
            final signature = '$protocol:$externalPort:${pf.targetHost}:$internalPort';
            forwardsBySignature[signature] = pf;
          }
        }
      }

      // Parse rules with counter data
      // Example: tcp dport 5022 counter packets 28 bytes 1680 dnat to 192.168.10.5:22 # handle 123
      final counterRegex = RegExp(
        r'(tcp|udp)\s+dport\s+(\d+)\s+counter\s+packets\s+(\d+)\s+bytes\s+(\d+)\s+dnat\s+to\s+([\d\.]+):(\d+)',
      );

      for (final line in lines) {
        final match = counterRegex.firstMatch(line);
        if (match != null) {
          final protocol = match.group(1)!;
          final externalPort = int.parse(match.group(2)!);
          final packets = int.parse(match.group(3)!);
          final bytes = int.parse(match.group(4)!);
          final targetHost = match.group(5)!;
          final internalPort = int.parse(match.group(6)!);

          // Look up the port forward name
          final signature = '$protocol:$externalPort:$targetHost:$internalPort';
          final pf = forwardsBySignature[signature];

          stats.add(PortForwardTrafficStats(
            portForwardId: pf?.id,
            name: pf?.name ?? 'Unknown ($externalPort)',
            protocol: protocol,
            externalPort: externalPort,
            targetHost: targetHost,
            internalPort: internalPort,
            packetsCount: packets,
            bytesTransferred: bytes,
            timestamp: DateTime.now(),
          ));
        }
      }

      session.log('Retrieved traffic stats for ${stats.length} port forward rules');
    } catch (e, stackTrace) {
      session.log('Error getting traffic stats: $e', level: LogLevel.error);
      session.log('Stack trace: $stackTrace', level: LogLevel.debug);
    }

    return stats;
  }
}
