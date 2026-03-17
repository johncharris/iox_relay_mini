import 'package:intl/intl.dart';
import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class PingMessageTable extends StatefulComponent {
  final List<PingMessage> messages;
  final List<Relay> relays;

  const PingMessageTable({required this.messages, required this.relays, super.key});

  @override
  State<PingMessageTable> createState() => _PingMessageTableState();
}

class _PingMessageTableState extends State<PingMessageTable> {
  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return '';
    return DateFormat.yMd().add_jms().format(timestamp.toLocal());
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'overflow-x-auto', [
      table(
        classes: 'min-w-full bg-white border border-gray-300',
        [
          thead(
            [
              tr(
                [
                  _headerCell('Timestamp', 'timestamp'),
                  _headerCell('Relay', 'relay'),
                  _headerCell('Success', 'success'),
                  _headerCell('Address', 'address'),
                  _headerCell('Message', 'message'),
                ],
              ),
            ],
          ),
          tbody(
            component.messages.map((event) {
              return tr(
                classes: 'hover:bg-gray-100 ${!event.success ? "bg-red-50" : ""}',
                [
                  _cell(_formatTimestamp(event.timestamp)),
                  _cell(component.relays.firstWhere((r) => r.id == event.relayId).name),
                  _successCell(event.success),
                  _cell(event.address.isNotEmpty ? event.address : '-'),
                  _cell(event.message),
                ],
              );
            }).toList(),
          ),
        ],
      )
    ]);
  }

  Component _headerCell(String text, String column) {
    return th(
      classes: 'px-4 py-2 bg-gray-100 border-b text-left cursor-pointer',
      [
        div(
          classes: 'flex items-center',
          [
            span([.text(text)]),
          ],
        ),
      ],
    );
  }

  Component _cell(String content) {
    return td(
      classes: 'px-4 py-2 border-b',
      [.text(content)],
    );
  }

  Component _successCell(bool success) {
    return td(
      classes: 'px-4 py-2 border-b',
      [
        span(
          classes: success
            ? 'px-2 py-1 text-xs font-medium rounded-full bg-green-100 text-green-800'
            : 'px-2 py-1 text-xs font-medium rounded-full bg-red-100 text-red-800',
          [.text(success ? 'OK' : 'Failed')],
        ),
      ],
    );
  }
}
