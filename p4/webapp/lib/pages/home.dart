import 'dart:async';
import 'package:iox_relay_p4_webapp/api/api_service.dart';
import 'package:iox_relay_p4_webapp/api/models.dart';
import 'package:iox_relay_p4_webapp/components/relay_card.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class Home extends StatefulComponent {
  const Home({super.key});

  @override
  State<Home> createState() => HomeState();
}

class HomeState extends State<Home> {
  bool _showHidden = false;
  Map<int, Relay> relaysByNumber = {};
  int _activeRulesCount = 0;
  String _uptimeText = '--';
  String _pingAddresses = '';
  bool _relaysLoaded = false;
  StreamSubscription<Relay>? _wsSub;

  IoxNetStatus? _ioxNetStatus;
  bool _ioxNetLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRelays();
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        _loadUptime();
        _loadIoxNetStatus();
      }
    });
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadRelays() async {
    try {
      final relays = await ApiService.getRelays();
      if (mounted) {
        setState(() {
          for (final r in relays) {
            relaysByNumber[r.relayNumber] = r;
          }
          _relaysLoaded = true;
        });
        _connectWebSocket();
      }
    } catch (e) {
      // Retry after a delay
      if (mounted) {
        Future.delayed(Duration(seconds: 3), () {
          if (mounted) _loadRelays();
        });
      }
    }
  }

  void _connectWebSocket() {
    _wsSub?.cancel();
    _wsSub = ApiService.relayStream().listen(
      (relay) {
        if (mounted) {
          setState(() {
            relaysByNumber[relay.relayNumber] = relay;
          });
        }
      },
      onError: (_) => _scheduleWsReconnect(),
      onDone: () => _scheduleWsReconnect(),
    );
  }

  void _scheduleWsReconnect() {
    if (!mounted) return;
    Future.delayed(Duration(seconds: 5), () {
      if (mounted) _connectWebSocket();
    });
  }

  Future<void> _loadIoxNetStatus() async {
    try {
      final status = await ApiService.getIoxNetStatus();
      if (mounted) {
        setState(() {
          _ioxNetStatus = status;
          _ioxNetLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _ioxNetLoading = false;
        });
      }
    }

    if (mounted) {
      Future.delayed(Duration(minutes: 1), () {
        if (mounted) _loadIoxNetStatus();
      });
    }
  }

  Future<void> _loadUptime() async {
    try {
      final uptimeSeconds = await ApiService.getUptimeSeconds();
      if (uptimeSeconds != null && mounted) {
        setState(() {
          _uptimeText = _formatUptime(uptimeSeconds);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _uptimeText = '--');
      }
    }

    if (mounted) {
      Future.delayed(Duration(minutes: 1), () {
        if (mounted) _loadUptime();
      });
    }
  }

  String _formatUptime(int seconds) {
    final days = seconds ~/ 86400;
    final hours = (seconds % 86400) ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (days > 0) return '${days}d ${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  void _updateStatsFromRelays(List<Relay> relays) {
    int rulesCount = 0;
    final Set<String> pingAddrs = {};
    for (var relay in relays) {
      if (relay.rules != null) {
        rulesCount += relay.rules!.length;
        for (var rule in relay.rules!) {
          if (rule.pingAddress1.isNotEmpty) pingAddrs.add(rule.pingAddress1);
          if (rule.pingAddress2.isNotEmpty) pingAddrs.add(rule.pingAddress2);
        }
      }
    }
    final pingText = pingAddrs.join(', ');
    if (_activeRulesCount != rulesCount || _pingAddresses != pingText) {
      setState(() {
        _activeRulesCount = rulesCount;
        _pingAddresses = pingText;
      });
    }
  }

  Component _buildIoxNetStatusCard(BuildContext context) {
    if (_ioxNetLoading) {
      return div(
        classes: 'bg-white rounded-lg shadow p-6 border-l-4 border-cyan-500',
        [
          div(classes: 'flex items-center justify-between', [
            div([
              p(classes: 'text-sm text-gray-600 font-medium', [.text('IOX Net')]),
              p(classes: 'text-lg font-bold text-gray-400 mt-2', [.text('Loading...')]),
            ]),
            div(
              classes: 'w-12 h-12 bg-cyan-100 rounded-lg flex items-center justify-center',
              [RawText('<svg class="w-6 h-6 text-cyan-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 12a9 9 0 01-9 9m9-9a9 9 0 00-9-9m9 9H3m9 9a9 9 0 01-9-9m9 9c1.657 0 3-4.03 3-9s-1.343-9-3-9m0 18c-1.657 0-3-4.03-3-9s1.343-9 3-9m-9 9a9 9 0 019-9"></path></svg>')],
            ),
          ]),
          p(classes: 'text-xs text-gray-500 mt-2', [.text('Checking status...')]),
        ],
      );
    }

    final status = _ioxNetStatus;
    final isConnected = status != null && status.isRunning && !status.needsConfiguration && !status.statusMessage.contains('IOX Net IP: N/A');
    final isRunning = status?.isRunning ?? false;

    String? ipAddress;
    if (status != null && status.statusMessage.isNotEmpty) {
      final ipMatch = RegExp(r'IOX Net IP:\s*(\S+)').firstMatch(status.statusMessage);
      if (ipMatch != null && ipMatch.group(1) != 'N/A') {
        ipAddress = ipMatch.group(1);
      }
    }

    final borderColor = isConnected ? 'border-green-500' : (isRunning ? 'border-yellow-500' : 'border-gray-400');
    final bgColor = isConnected ? 'bg-green-100' : (isRunning ? 'bg-yellow-100' : 'bg-gray-100');
    final iconColor = isConnected ? 'text-green-600' : (isRunning ? 'text-yellow-600' : 'text-gray-500');
    final statusText = isConnected ? 'Connected' : (isRunning ? 'Disconnected' : 'Stopped');
    final statusTextColor = isConnected ? 'text-green-600' : (isRunning ? 'text-yellow-600' : 'text-gray-500');
    final subtitle = isConnected && ipAddress != null ? ipAddress : (status?.hostname ?? 'Not configured');

    return div(
      classes: 'bg-white rounded-lg shadow p-6 border-l-4 $borderColor',
      [
        div(classes: 'flex items-center justify-between', [
          div([
            p(classes: 'text-sm text-gray-600 font-medium', [.text('IOX Net')]),
            p(classes: 'text-lg font-bold $statusTextColor mt-2', [.text(statusText)]),
          ]),
          div(
            classes: 'w-12 h-12 $bgColor rounded-lg flex items-center justify-center',
            [RawText('<svg class="w-6 h-6 $iconColor" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 12a9 9 0 01-9 9m9-9a9 9 0 00-9-9m9 9H3m9 9a9 9 0 01-9-9m9 9c1.657 0 3-4.03 3-9s-1.343-9-3-9m0 18c-1.657 0-3-4.03-3-9s1.343-9 3-9m-9 9a9 9 0 019-9"></path></svg>')],
          ),
        ]),
        p(classes: 'text-xs text-gray-500 mt-2', [.text(subtitle)]),
      ],
    );
  }

  @override
  Component build(BuildContext context) {
    if (!_relaysLoaded) {
      return div(classes: 'flex items-center justify-center h-64', [.text("Loading relays...")]);
    }

    var relays = relaysByNumber.values.toList()..sort((a, b) => a.relayNumber.compareTo(b.relayNumber));
    _updateStatsFromRelays(relays);

    return div([
      div(
        classes: 'grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 md:gap-6 mb-4 md:mb-6',
        [
          // Active Rules
          div(classes: 'bg-white rounded-lg shadow p-6 border-l-4 border-purple-500', [
            div(classes: 'flex items-center justify-between', [
              div([
                p(classes: 'text-sm text-gray-600 font-medium', [.text('Active Rules')]),
                p(classes: 'text-3xl font-bold text-gray-900 mt-2', [.text('$_activeRulesCount')]),
              ]),
              div(classes: 'w-12 h-12 bg-purple-100 rounded-lg flex items-center justify-center', [
                RawText('<svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6V4m0 2a2 2 0 100 4m0-4a2 2 0 110 4m-6 8a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4m6 6v10m6-2a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4"></path></svg>'),
              ]),
            ]),
            p(classes: 'text-xs text-gray-500 mt-2', [.text(_pingAddresses.isNotEmpty ? _pingAddresses : 'No ping addresses configured')]),
          ]),

          // System Uptime
          div(classes: 'bg-white rounded-lg shadow p-6 border-l-4 border-gray-500', [
            div(classes: 'flex items-center justify-between', [
              div([
                p(classes: 'text-sm text-gray-600 font-medium', [.text('System Uptime')]),
                p(classes: 'text-3xl font-bold text-gray-900 mt-2', [.text(_uptimeText)]),
              ]),
              div(classes: 'w-12 h-12 bg-gray-100 rounded-lg flex items-center justify-center', [
                RawText('<svg class="w-6 h-6 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>'),
              ]),
            ]),
            p(classes: 'text-xs text-gray-500 mt-2', [.text('Running smoothly')]),
          ]),

          // IOX Net Status
          _buildIoxNetStatusCard(context),
        ],
      ),

      // Relay Control Section
      div(classes: 'mb-6', [
        div(classes: 'flex items-center justify-between mb-4', [
          h3(classes: 'text-lg font-bold text-gray-800', [.text('Relay Control')]),
          button(
            attributes: {'title': 'Show Hidden Relays'},
            classes: 'flex items-center space-x-2 px-4 py-2 bg-white rounded-lg hover:bg-gray-50 shadow transition text-sm font-medium',
            events: {'click': (event) => setState(() => _showHidden = !_showHidden)},
            [span([.text(_showHidden ? 'Hide Hidden' : 'Show Hidden')])],
          ),
        ]),
        div(
          classes: 'grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-2 xl:grid-cols-4 gap-4 md:gap-6',
          relays.map((relay) => RelayCard(relay, _showHidden)).toList(),
        ),
      ]),
    ]);
  }
}
