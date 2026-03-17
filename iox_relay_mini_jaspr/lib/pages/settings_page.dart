import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/components/port_forwarding_view.dart';
import 'package:iox_relay_mini_jaspr/components/settings/device_settings_view.dart';
import 'package:iox_relay_mini_jaspr/components/settings/email_settings_view.dart';
import 'package:iox_relay_mini_jaspr/components/settings/account_settings_view.dart';
import 'package:iox_relay_mini_jaspr/components/settings/date_time_settings_view.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

@client
class SettingsPage extends StatefulComponent {
  const SettingsPage();

  @override
  State<SettingsPage> createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  final Future<Settings> _settingsFuture =
      podClient.deviceSettings.getSettings();

  String _selectedSetting = 'general';

  @override
  Component build(BuildContext context) {
    return FutureBuilder(
        future: _settingsFuture,
        builder: (context, settingsSnapshot) {
          if (!settingsSnapshot.hasData) {
            return div(classes: 'flex items-center justify-center h-64', [
             .text("Loading settings..."),
            ]);
          }

          var settings = settingsSnapshot.data!;

          String selectedButtonClasses =
              "px-4 py-2 text-sm font-medium text-white bg-blue-600 rounded-lg transition";
          String unselectedButtonClasses =
              "px-4 py-2 text-sm font-medium text-gray-700 bg-white hover:bg-gray-50 rounded-lg transition border border-gray-300";

          return div(classes: 'space-y-6', [
            // Tab Navigation - Desktop
            div(classes: "hidden md:block bg-white rounded-lg shadow-md p-4", [
              div(classes: "flex flex-wrap gap-2", [
                button(
                    onClick: () => setState(() => _selectedSetting = "general"),
                    classes: _selectedSetting == "general"
                        ? selectedButtonClasses
                        : unselectedButtonClasses,
                    [.text("General")]),
                button(
                    onClick: () => setState(() => _selectedSetting = "smtp"),
                    classes: _selectedSetting == "smtp"
                        ? selectedButtonClasses
                        : unselectedButtonClasses,
                    [.text("Email")]),
                button(
                    onClick: () => setState(() => _selectedSetting = "port-forwarding"),
                    classes: _selectedSetting == "port-forwarding"
                        ? selectedButtonClasses
                        : unselectedButtonClasses,
                    [.text("Port Forwarding")]),
                button(
                    onClick: () => setState(() => _selectedSetting = "datetime"),
                    classes: _selectedSetting == "datetime"
                        ? selectedButtonClasses
                        : unselectedButtonClasses,
                    [.text("Date & Time")]),
                button(
                    onClick: () => setState(() => _selectedSetting = "account"),
                    classes: _selectedSetting == "account"
                        ? selectedButtonClasses
                        : unselectedButtonClasses,
                    [.text("Account")]),
              ])
            ]),

            // Tab Navigation - Mobile
            div(classes: "md:hidden", [
              label(
                classes: 'block text-sm font-medium text-gray-700 mb-2',
                [.text('Settings Category')],
              ),
              select(
                  classes: "w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500",
                  value: _selectedSetting,
                  onChange: (value) =>
                      setState(() => _selectedSetting = value.first),
                  [
                    option(value: 'general', [.text('General')]),
                    option(value: 'smtp', [.text('Email')]),
                    option(value: 'port-forwarding', [.text('Port Forwarding')]),
                    option(value: 'datetime', [.text('Date & Time')]),
                    option(value: 'account', [.text('Account')]),
                  ]),
            ]),

            // Settings Content Cards
            if (_selectedSetting == 'general')
              div(classes: 'bg-white rounded-lg shadow-md p-6', [
                DeviceSettingsView(settings),
              ]),
            if (_selectedSetting == 'smtp')
              div(classes: 'bg-white rounded-lg shadow-md p-6', [
                EmailSettingsView(settings),
              ]),
            if (_selectedSetting == 'port-forwarding')
              div(classes: 'bg-white rounded-lg shadow-md p-6', [
                PortForwardingView()
              ]),
            if (_selectedSetting == 'datetime')
              div(classes: 'bg-white rounded-lg shadow-md p-6', [
                DateTimeSettingsView(),
              ]),
            if (_selectedSetting == 'account')
              div(classes: 'bg-white rounded-lg shadow-md p-6', [
                AccountSettingsView(),
              ]),
          ]);
        });
  }
}
