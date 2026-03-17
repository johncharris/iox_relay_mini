import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import '../components/port_forwarding_view.dart';

class PortForwardingPage extends StatelessComponent {
  final String? targetHost;
  final int? port;
  final int? editId;

  const PortForwardingPage({
    this.targetHost,
    this.port,
    this.editId,
    super.key,
  });

  @override
  Component build(BuildContext context) {
    return div(classes: 'container mx-auto px-4 py-8', [
      PortForwardingView(
        initialTargetHost: targetHost,
        initialPort: port,
        editForwardId: editId,
      ),
    ]);
  }
}
