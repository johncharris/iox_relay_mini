import 'dart:async';

import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/components/main_layout.dart';
import 'package:iox_relay_mini_jaspr/components/not_connected_screen.dart';
import 'package:iox_relay_mini_jaspr/pages/event_history_page.dart';
import 'package:iox_relay_mini_jaspr/pages/login_page.dart';
import 'package:iox_relay_mini_jaspr/pages/ping_watch_page.dart';
import 'package:iox_relay_mini_jaspr/pages/port_forwarding_page.dart';
import 'package:iox_relay_mini_jaspr/pages/relay_page.dart';
import 'package:iox_relay_mini_jaspr/pages/settings_page.dart';
import 'package:iox_relay_mini_jaspr/pages/voltage_trend_page.dart';
import 'package:iox_relay_mini_jaspr/services/connection_service.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'pages/home.dart';

@client
class App extends StatefulComponent {
  const App({super.key});

  @override
  State<App> createState() => AppState();
}

class AppState extends State<App> {
  Future<void>? serverpodInitFuture;
  bool _serverpodIsInit = false;
  ConnectionStatus _connectionStatus = ConnectionStatus.disconnected;
  StreamSubscription<ConnectionStatus>? _connectionSubscription;

  Future initServerpod() async {
    print('[App] initServerpod() starting');
    await initializeServerpodClient();
    print('[App] initializeServerpodClient() completed, setting _serverpodIsInit = true');
    setState(() {
      _serverpodIsInit = true;
    });
    print('[App] _serverpodIsInit is now: $_serverpodIsInit');
  }

  @override
  void initState() {
    super.initState();
    print('[App] initState() called');
    serverpodInitFuture = initServerpod();

    _connectionSubscription = ConnectionService.instance.statusStream.listen((status) {
      print('[App] Connection status stream: $status (current: $_connectionStatus, serverpodIsInit: $_serverpodIsInit)');
      if ((status == ConnectionStatus.connected && _connectionStatus != ConnectionStatus.connected) ||
          (status == ConnectionStatus.disconnected && _connectionStatus == ConnectionStatus.connected) ||
          (status == ConnectionStatus.authenticationError)) {
        print('[App] Calling setState for connection status: $status');
        setState(() {
          _connectionStatus = status;
        });
      } else {
        _connectionStatus = status;
      }
    });
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    print('[App] build() called - connectionStatus: $_connectionStatus, serverpodIsInit: $_serverpodIsInit');
    final children = <Component>[];
    if (_connectionStatus == ConnectionStatus.disconnected || _connectionStatus == ConnectionStatus.authenticationError) {
      print('[App] build() -> showing NotConnectedScreen');
      children.add(const NotConnectedScreen());
      return Component.fragment(children);
    }

    children.add(FutureBuilder(
        future: serverpodInitFuture,
        builder: (context, snapshot) {
          print('[App] FutureBuilder builder called - serverpodIsInit: $_serverpodIsInit, snapshot: ${snapshot.connectionState}');
          if (!_serverpodIsInit) return div([]);

          return div(classes: 'main', [
            Router(
              routes: [
                ShellRoute(
                  builder: (context, state, child) {
                    if (state.fullpath == '/login') {
                      return child;
                    }
                    return MainLayout(
                      pageTitle: _getPageTitle(state.fullpath ?? '/'),
                      pageSubtitle: _getPageSubtitle(state.fullpath ?? '/'),
                      child: child,
                    );
                  },
                  routes: [
                    for (int i = 1; i <= 4; i++)
                      Route(
                          path: '/relay$i',
                          title: 'Relay',
                          builder: (context, state) =>
                              RelayPage(relayNumber: i)),
                    Route(
                        path: '/event-history',
                        title: 'Event History',
                        builder: (context, state) => const EventHistoryPage()),
                    Route(
                        path: '/',
                        title: 'Home',
                        builder: (context, state) => const Home()),
                    Route(
                        path: '/login',
                        title: 'Login',
                        builder: (context, state) => const LoginPage()),
                    Route(
                        path: '/settings',
                        title: 'Settings',
                        builder: (context, state) => const SettingsPage()),
                    Route(
                        path: '/pingWatch',
                        title: 'Ping Watch',
                        builder: (context, state) => const PingWatchPage()),
                    Route(
                        path: '/port-forwarding',
                        title: 'Port Forwarding',
                        builder: (context, state) => const PortForwardingPage()),
                    Route(
                        path: '/voltage-trend',
                        title: 'Voltage Trend',
                        builder: (context, state) => const VoltageTrendPage()),
                  ],
                ),
              ],
              redirect: (context, state) {
                if (!ConnectionService.instance.isConnected) {
                  return null;
                }

                try {
                  if (!sessionManager.isSignedIn) {
                    return '/login';
                  }
                } catch (e) {
                  print('Session manager not initialized: $e');
                }

                return null;
              },
            ),
          ]);
        }));
    return Component.fragment(children);
  }

  String _getPageTitle(String path) {
    if (path == '/') return 'Dashboard';
    if (path.startsWith('/event-history')) return 'Event History';
    if (path.startsWith('/relay')) return 'Relay Control';
    if (path.startsWith('/pingWatch')) return 'Ping Watch';
    if (path.startsWith('/port-forwarding')) return 'Port Forwarding';
    if (path.startsWith('/voltage-trend')) return 'Voltage Trend';
    if (path.startsWith('/settings')) return 'Settings';
    return 'IOX Relay Mini';
  }

  String _getPageSubtitle(String path) {
    if (path == '/') return 'System Overview';
    if (path.startsWith('/event-history')) return 'System Event Log';
    if (path.startsWith('/relay')) return 'Configure & Control';
    if (path.startsWith('/pingWatch')) return 'Network Monitoring';
    if (path.startsWith('/port-forwarding')) return 'Port Forwarding';
    if (path.startsWith('/voltage-trend')) return 'Voltage History';
    if (path.startsWith('/settings')) return 'System Configuration';
    return 'Control System';
  }

  @css
  static final styles = [
    css('.main', [
      css('&').styles(
          height: 100.vh,
          flexDirection: FlexDirection.column,
          flexWrap: FlexWrap.wrap),
      css('section').styles(
        flexDirection: FlexDirection.column,
        justifyContent: JustifyContent.center,
        alignItems: AlignItems.center,
        flex: Flex(grow: 1),
      ),
    ]),
  ];
}
