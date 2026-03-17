import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/relay_scheduler_service.dart';

/// Real-time and historical ping monitoring.
///
/// Ping results are produced by [RelaySchedulerService] for rules that use
/// the `ping` trigger and are distributed via Serverpod's message bus.
class PingWatchEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const String watchPingChannelName = 'ping-updates';

  /// WebSocket stream that yields [PingMessage]s as pings are executed.
  Stream<PingMessage> watchPingMessages(Session session) async* {
    final pingStream =
        session.messages.createStream<PingMessage>(watchPingChannelName);

    await for (final message in pingStream) {
      yield message;
    }
  }

  /// Return up to [limit] most-recent ping messages kept in the
  /// in-memory ring buffer.
  Future<List<PingMessage>> getRecentPingMessages(
    Session session, {
    int? limit,
  }) async {
    return RelaySchedulerService.instance
        .getRecentPingMessages(limit: limit ?? 50);
  }
}
