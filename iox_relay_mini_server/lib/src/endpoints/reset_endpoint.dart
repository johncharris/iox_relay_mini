import 'package:serverpod/serverpod.dart';
import '../services/reset_service.dart';

class ResetEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Performs a factory reset: clears all data, re-seeds defaults, and exits.
  /// The server process will be restarted by systemd.
  Future<bool> reset(Session session) async {
    session.log('Factory reset requested via API');

    // Run reset asynchronously so we can return a response first
    Future.delayed(Duration(seconds: 2), () async {
      await ResetService.instance.reset();
    });

    return true;
  }
}
