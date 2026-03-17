import 'dart:async';
import 'package:iox_relay_mini_jaspr/components/relay_contact_diagram.dart';
import 'package:iox_relay_mini_jaspr/constants/theme.dart';
import 'package:iox_relay_mini_jaspr/services/connection_service.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

class NotConnectedScreen extends StatefulComponent {
  const NotConnectedScreen({super.key});

  @override
  State createState() => _NotConnectedScreenState();
}

class _NotConnectedScreenState extends State {
  bool _isRetrying = false;
  Timer? _countdownTimer;
  int _secondsUntilRetry = 10;
  StreamSubscription<ConnectionStatus>? _connectionSubscription;
  DateTime _lastHeartbeat = DateTime.now();
  bool _isMounted = true;

  @override
  void initState() {
    super.initState();
    print('[NotConnectedScreen] Component created');
    _startCountdown();

    // Listen for connection status changes
    _connectionSubscription = ConnectionService.instance.statusStream.listen((status) {
      print('[NotConnectedScreen] Status update: $status');
      if (!_isMounted) return;

      if (status == ConnectionStatus.authenticationError) {
        // Authentication error - redirect to login
        print('[NotConnectedScreen] Authentication error detected, redirecting to login');
        _stopTimer();

        // Use Future.microtask to ensure we're not in a build phase
        Future.microtask(() {
          if (_isMounted) {
            Router.of(context).push('/login');
          }
        });
      } else if (status == ConnectionStatus.connecting) {
        setState(() {
          _isRetrying = true;
          _lastHeartbeat = DateTime.now();
        });
      } else if (status == ConnectionStatus.disconnected) {
        setState(() {
          _isRetrying = false;
          // Reset countdown on disconnect
          _secondsUntilRetry = 10;
        });
      } else if (status == ConnectionStatus.connected) {
        // Connection restored - the app will automatically rebuild
        // and show the main content instead of this screen
        _stopTimer();
      }
    });
  }

  @override
  void dispose() {
    print('[NotConnectedScreen] Component disposed');
    _isMounted = false;
    _stopTimer();
    _connectionSubscription?.cancel();
    super.dispose();
  }

  void _stopTimer() {
    _countdownTimer?.cancel();
  }

  void _startCountdown() {
    _stopTimer();
    _secondsUntilRetry = 10;

    // Start countdown timer that updates every second
    // This is just for UI display - the actual retry is handled by ConnectionService
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isMounted) {
        timer.cancel();
        return;
      }
      setState(() {
        // Calculate seconds until next heartbeat based on ConnectionService's 10-second interval
        final now = DateTime.now();
        final elapsed = now.difference(_lastHeartbeat).inSeconds;
        _secondsUntilRetry = 10 - (elapsed % 10);
        if (_secondsUntilRetry <= 0) {
          _secondsUntilRetry = 10;
        }
      });
    });
  }

  Future<void> _retry({bool isAutomatic = false}) async {
    if (_isRetrying || !_isMounted) return;

    // Manual retry - just trigger a single connection test
    if (_isMounted) {
      setState(() {
        _isRetrying = true;
        _lastHeartbeat = DateTime.now();
      });
    }

    await ConnectionService.instance.testConnection();

    if (_isMounted) {
      setState(() {
        _isRetrying = false;
      });
    }
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'flex flex-col min-h-screen bg-gray-100', [
      main_(classes: 'flex-grow flex items-center justify-center p-8', [
        div(classes: 'bg-white rounded-lg shadow-md p-8 max-w-md w-full text-center', [
          // Connection icon and relay state visualization
          div(classes: 'mb-6', [
            // Use the demo component that shows both states
            RelayContactDiagramDemo(
              width: 90,
              height: 100,
            ),
            h1(classes: 'text-3xl font-extrabold text-gray-900 mb-2', [
             .text('Connection Lost')
            ]),
            p(classes: 'text-gray-600', [
             .text('Unable to connect to the IOX Relay Mini Server')
            ]),
          ]),

          // Troubleshooting section
          div(classes: 'mb-6 text-left', [
            p(classes: 'text-sm font-medium text-gray-700 mb-3', [
             .text('Please check:')
            ]),
            ul(classes: 'list-disc list-inside space-y-1 text-sm text-gray-600', [
              li([.text('Server is running and accessible')]),
              li([.text('Network connectivity is available')]),
              li([.text('Firewall settings allow connections')]),
              li([.text('Server address and port are correct')]),
            ]),
          ]),

          // Retry button
          button(
            classes: _isRetrying
              ? 'w-full px-4 py-2 bg-gray-500 text-white rounded hover:bg-gray-600 focus:outline-none focus:ring-2 focus:ring-gray-500 focus:ring-opacity-50 cursor-not-allowed'
              : 'w-full px-4 py-2 text-white rounded hover:opacity-90 focus:outline-none focus:ring-2 focus:ring-opacity-50',
            styles: Styles(
              backgroundColor: _isRetrying ? null : primaryColor,
            ),
            events: {
              'click': (event) => _retry(isAutomatic: false),
            },
            [
              if (_isRetrying) ...[
                span(classes: 'inline-block mr-2', [.text('⏳')]),
               .text('Connecting...')
              ] else
               .text('Retry Now'),
            ],
          ),

          // Status info
          div(classes: 'mt-6 pt-4 border-t border-gray-200', [
            // Connection status
            div(classes: 'flex items-center justify-between mb-3', [
              p(classes: 'text-sm text-gray-600', [
               .text('Status: '),
                if (_isRetrying)
                  span(classes: 'font-semibold text-yellow-600', [
                   .text('Connecting...')
                  ])
                else
                  span(classes: 'font-semibold text-red-600', [
                   .text('Disconnected')
                  ]),
              ]),
              // Countdown timer
              if (!_isRetrying)
                p(classes: 'text-sm font-medium text-gray-700', [
                 .text('Next retry in ${_secondsUntilRetry}s')
                ]),
            ]),

            // Auto-retry indicator with animation
            div(classes: 'relative', [
              // Progress bar background
              div(classes: 'w-full bg-gray-200 rounded-full h-2', [
                // Progress bar fill
                div(
                  classes: 'bg-blue-500 h-2 rounded-full transition-all duration-1000',
                  styles: Styles(
                    width: Unit.percent(((10 - _secondsUntilRetry) / 10 * 100)),
                  ),
                  [],
                ),
              ]),
            ]),

            // Info text
            p(classes: 'text-xs text-gray-500 mt-3 text-center', [
             .text('Automatically retrying every 10 seconds. '),
             .text('The page will update when connection is restored.')
            ]),
          ]),
        ]),
      ]),
    ]);
  }
}
