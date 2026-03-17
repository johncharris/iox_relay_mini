import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/iox_net_service.dart';

/// Manage the IOX Net (Tailscale-based VPN) overlay network.
///
/// All operations delegate to [IoxNetService] which interacts with the
/// underlying systemd service and CLI tooling.
class IoxNetEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Get the current status of IOX Net including hostname and running state.
  Future<IoxNetStatus> getStatus(Session session) async {
    final hostname = await IoxNetService.getHostname(session);
    final statusInfo = await IoxNetService.getStatus(session);

    return IoxNetStatus(
      hostname: hostname,
      isRunning: statusInfo['running'] as bool,
      statusMessage: statusInfo['message'] as String,
      managementUrl: 'https://net.iox.tools',
      needsConfiguration:
          statusInfo['needsConfiguration'] as bool? ?? false,
    );
  }

  /// Set the system hostname.
  Future<bool> setHostname(Session session, String hostname) async {
    return await IoxNetService.setHostname(session, hostname);
  }

  /// Start IOX Net with a setup key.
  Future<IoxNetOperationResult> startIoxNet(
      Session session, String setupKey) async {
    final result = await IoxNetService.startIoxNet(session, setupKey);
    return IoxNetOperationResult(
      success: result['success'] as bool,
      message: result['message'] as String,
    );
  }

  /// Stop IOX Net.
  Future<IoxNetOperationResult> stopIoxNet(Session session) async {
    final result = await IoxNetService.stopIoxNet(session);
    return IoxNetOperationResult(
      success: result['success'] as bool,
      message: result['message'] as String,
    );
  }

  /// Permanently disable IOX Net (stop, disable on boot, mask the unit).
  Future<IoxNetOperationResult> disableIoxNet(Session session) async {
    final result = await IoxNetService.disableIoxNet(session);
    return IoxNetOperationResult(
      success: result['success'] as bool,
      message: result['message'] as String,
    );
  }

  /// Re-enable IOX Net (unmask and enable) after a previous
  /// [disableIoxNet] call.
  Future<IoxNetOperationResult> enableIoxNet(Session session) async {
    final result = await IoxNetService.enableIoxNet(session);
    return IoxNetOperationResult(
      success: result['success'] as bool,
      message: result['message'] as String,
    );
  }
}
