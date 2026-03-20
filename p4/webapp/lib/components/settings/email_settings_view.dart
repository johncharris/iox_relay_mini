import 'package:iox_relay_p4_webapp/api/models.dart';
import 'package:iox_relay_p4_webapp/components/settings/smtp_settings_view.dart';
import 'package:jaspr/jaspr.dart';

class EmailSettingsView extends StatelessComponent {
  final Settings settings;
  const EmailSettingsView(this.settings, {super.key});

  @override
  Component build(BuildContext context) {
    return SmtpSettingsView(settings);
  }
}
