import 'package:iox_relay_p4_webapp/api/api_service.dart';
import 'package:iox_relay_p4_webapp/api/models.dart';
import 'package:iox_relay_p4_webapp/components/ping_message_table.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class PingWatchPage extends StatefulComponent {
  const PingWatchPage({super.key});
  @override
  State<PingWatchPage> createState() => PingWatchPageState();
}

class PingWatchPageState extends State<PingWatchPage> {
  final List<PingMessage> _pingMessages = [];
  bool _loadedRecentMessages = false;
  static const int _maxMessages = 500;

  void _clearMessages() {
    setState(() {
      _pingMessages.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    _loadRecentMessages();
  }

  Future<void> _loadRecentMessages() async {
    try {
      final recentMessages = await ApiService.getRecentPingMessages(50);
      if (mounted) {
        setState(() {
          _pingMessages.clear();
          _pingMessages.addAll(recentMessages.reversed);
          _loadedRecentMessages = true;
        });
      }
    } catch (e) {
      print('Error loading recent ping messages: $e');
      if (mounted) {
        setState(() {
          _loadedRecentMessages = true;
        });
      }
    }
  }

  @override
  Component build(BuildContext context) {
    return div(classes: "p-6", [
      div(classes: 'flex justify-between items-center mb-4', [
        h2(classes: 'text-2xl font-bold text-gray-800', [.text('Ping Watch')]),
        button(
          classes: 'px-3 py-2 bg-red-600 text-white rounded hover:bg-red-700 text-sm',
          onClick: _clearMessages,
          [.text('Clear')],
        ),
      ]),
      FutureBuilder(
          future: ApiService.getRelays(),
          builder: (context, relaysSnapshot) {
            if (!relaysSnapshot.hasData) {
              return.text("loading");
            }

            if (!_loadedRecentMessages) {
              return div(classes: 'flex items-center justify-center p-4', [
                div(classes: 'text-gray-600', [.text('Loading recent ping messages...')]),
              ]);
            }

            return div([
              StreamBuilder(
                stream: ApiService.watchPingMessages(),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data != null) {
                    _pingMessages.insert(0, snapshot.data!);

                    if (_pingMessages.length > _maxMessages) {
                      _pingMessages.removeRange(_maxMessages, _pingMessages.length);
                    }
                  }

                  return div([PingMessageTable(messages: _pingMessages, relays: relaysSnapshot.data!)]);
                },
              )
            ]);
          })
    ]);
  }
}
