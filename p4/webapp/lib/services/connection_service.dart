import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as html;
import 'package:iox_relay_p4_webapp/api/api_client.dart';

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

      // Ping the health/validate endpoint — no auth required for basic reachability
      final url = '${ApiClient.instance.baseUrl}api/device/uptime';
      final response = await html.window.fetch(url.toJS).toDart.timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw TimeoutException('Server unreachable'),
      );

      if (!response.ok && response.status != 401) {
        _updateStatus(ConnectionStatus.disconnected);
        return false;
      }

      _updateStatus(ConnectionStatus.connected);
      return true;
    } catch (e) {
      print('Connection test failed: $e');
      _updateStatus(ConnectionStatus.disconnected);
      return false;
    }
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
