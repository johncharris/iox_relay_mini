import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/auth/jaspr_auth_key_provider.dart';
import 'package:iox_relay_mini_jaspr/auth/session_manager.dart';
import 'package:iox_relay_mini_jaspr/services/connection_service.dart';
import 'package:web/web.dart' as html;

late SessionManager sessionManager;
late Client podClient;

Future<void> initializeServerpodClient() async {
  String url;
  final currentHost = html.window.location.host;
  final protocol = html.window.location.protocol;

  if (currentHost.contains('localhost') || currentHost.contains('127.0.0.1')) {
    url = "http://localhost:8083/";
  } else {
    // API server runs on port 8080, web server on 8082
    final hostname = html.window.location.hostname;
    url = "$protocol//$hostname:8080/";
  }

  print('Connecting to Serverpod at: $url');

  podClient = Client(url);
  podClient.authKeyProvider = JasprAuthKeyProvider();

  print('[ServerpodClient] calling ConnectionService.initialize()');
  await ConnectionService.instance.initialize();
  print('[ServerpodClient] ConnectionService initialized, isConnected: ${ConnectionService.instance.isConnected}');

  if (ConnectionService.instance.isConnected) {
    print('[ServerpodClient] creating SessionManager');
    sessionManager = SessionManager();
    print('[ServerpodClient] calling sessionManager.initialize()');
    await sessionManager.initialize();
    print('[ServerpodClient] sessionManager initialized, signed in: ${sessionManager.isSignedIn}');
  }
  print('[ServerpodClient] initializeServerpodClient() DONE');
}
