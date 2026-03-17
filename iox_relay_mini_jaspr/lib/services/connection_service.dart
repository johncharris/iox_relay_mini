import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as html;
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:iox_relay_mini_jaspr/auth/jaspr_auth_key_provider.dart';

enum ConnectionStatus {
  connected,
  disconnected,
  connecting,
  authenticationError,
}

class ConnectionService {
  static final ConnectionService _instance = ConnectionService._internal();
  factory ConnectionService() => _instance;
  ConnectionService._internal();

  static ConnectionService get instance => _instance;

  final StreamController<ConnectionStatus> _statusController =
      StreamController<ConnectionStatus>.broadcast();

  ConnectionStatus _currentStatus = ConnectionStatus.disconnected;
  Timer? _heartbeatTimer;

  Stream<ConnectionStatus> get statusStream => _statusController.stream;
  ConnectionStatus get currentStatus => _currentStatus;

  bool get isConnected => _currentStatus == ConnectionStatus.connected;

  void _updateStatus(ConnectionStatus status) {
    if (_currentStatus != status) {
      _currentStatus = status;
      _statusController.add(status);
    }
  }

  Future<bool> testConnection() async {
    try {
      if (_currentStatus != ConnectionStatus.connected &&
          _currentStatus != ConnectionStatus.authenticationError) {
        _updateStatus(ConnectionStatus.connecting);
      }

      // First, check basic server reachability with a simple fetch
      // to the root URL (returns "OK <timestamp>" without auth)
      final apiUrl = _getApiBaseUrl();
      final response = await html.window.fetch(apiUrl.toJS).toDart.timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw TimeoutException('Server unreachable'),
      );
      final reachable = response.ok;

      if (!reachable) {
        _updateStatus(ConnectionStatus.disconnected);
        return false;
      }

      // Server is reachable — mark as connected
      // Auth validation happens separately via session manager
      _updateStatus(ConnectionStatus.connected);
      return true;
    } catch (e) {
      print('Connection test failed: $e');
      _updateStatus(ConnectionStatus.disconnected);
      return false;
    }
  }

  String _getApiBaseUrl() {
    final currentHost = html.window.location.host;
    final protocol = html.window.location.protocol;
    if (currentHost.contains('localhost') || currentHost.contains('127.0.0.1')) {
      return 'http://localhost:8083/';
    }
    final hostname = html.window.location.hostname;
    return '$protocol//$hostname:8080/';
  }

  void startHeartbeat({Duration interval = const Duration(seconds: 10)}) {
    _heartbeatTimer?.cancel();
    int failureCount = 0;

    _heartbeatTimer = Timer.periodic(interval, (_) async {
      if (_currentStatus == ConnectionStatus.authenticationError) {
        stopHeartbeat();
        return;
      }

      final success = await testConnection();

      if (!success) {
        if (_currentStatus == ConnectionStatus.authenticationError) {
          stopHeartbeat();
          return;
        }

        failureCount++;
        if (failureCount >= 5 && interval.inSeconds < 30) {
          startHeartbeat(interval: const Duration(seconds: 30));
        }
      } else {
        if (failureCount > 0 && interval.inSeconds > 10) {
          failureCount = 0;
          startHeartbeat(interval: const Duration(seconds: 10));
        } else {
          failureCount = 0;
        }
      }
    });
  }

  void stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  Future<void> initialize() async {
    await testConnection();
    startHeartbeat();
  }

  void dispose() {
    stopHeartbeat();
    _statusController.close();
  }
}
