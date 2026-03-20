import 'package:iox_relay_p4_webapp/api/api_client.dart';
import 'package:iox_relay_p4_webapp/auth/jaspr_auth_key_provider.dart';
import 'package:iox_relay_p4_webapp/auth/session_manager.dart';
import 'package:iox_relay_p4_webapp/services/connection_service.dart';

late SessionManager sessionManager;

Future<void> initializeServerpodClient() async {
  // Load persisted token and wire it into ApiClient
  final keyProvider = JasprAuthKeyProvider();
  final token = await keyProvider.authHeaderValue;
  if (token != null && token.startsWith('Bearer ')) {
    ApiClient.instance.setToken(token.substring(7));
  }

  print('[Client] calling ConnectionService.initialize()');
  await ConnectionService.instance.initialize();
  print('[Client] ConnectionService initialized, isConnected: ${ConnectionService.instance.isConnected}');

  sessionManager = SessionManager();

  if (ConnectionService.instance.isConnected) {
    print('[Client] calling sessionManager.initialize()');
    await sessionManager.initialize();
    print('[Client] sessionManager initialized, signed in: ${sessionManager.isSignedIn}');
  }

  print('[Client] initializeServerpodClient() DONE');
}
