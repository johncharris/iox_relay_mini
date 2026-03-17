import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';

/// Real-time device metric streams.
///
/// Voltage readings are pushed by the hardware monitoring service via
/// Serverpod's internal message bus.
class DeviceMetricEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// WebSocket stream that yields supply voltage readings as they are
  /// measured by the hardware service.
  Stream<double> watchVoltage(Session session) async* {
    final stream =
        session.messages.createStream<ValueHolder>('voltage');

    await for (final v in stream) {
      yield v.value;
    }
  }
}
