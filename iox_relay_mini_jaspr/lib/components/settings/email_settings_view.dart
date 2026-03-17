import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/components/settings/smtp_settings_view.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class EmailSettingsView extends StatelessComponent {
  final Settings settings;
  const EmailSettingsView(this.settings, {super.key});

  @override
  Component build(BuildContext context) {
    return SmtpSettingsView(settings);
  }
}
