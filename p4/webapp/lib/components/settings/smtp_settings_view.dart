import 'package:iox_relay_p4_webapp/api/api_service.dart';
import 'package:iox_relay_p4_webapp/api/models.dart';
import 'package:iox_relay_p4_webapp/utils/event_helpers.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class SmtpSettingsView extends StatefulComponent {
  final Settings settings;

  const SmtpSettingsView(this.settings, {super.key});

  @override
  State createState() => SmtpSettingsViewState();
}

class SmtpSettingsViewState extends State<SmtpSettingsView> with EventHelpers {
  late String _smtpHost;
  late int _smtpPort;
  late String _smtpUsername;
  late String _smtpPassword;
  late String _smtpFromEmail;
  late String _smtpFromName;
  late bool _smtpUseTls;
  late bool _smtpUseStartTls;
  late bool _relayNotificationEnabled;
  late String _relayNotificationEmail;
  late bool _deviceRestartNotificationEnabled;
  late String _deviceRestartNotificationEmail;
  late bool _voltageNotificationEnabled;
  late String _voltageNotificationEmail;
  late double _voltageHighThreshold;
  late double _voltageLowThreshold;
  late bool _relayNotificationPreventDuplicates;
  late int _relayNotificationCooldownMinutes;

  bool _isLoading = false;
  bool _isLoadingSettings = true;
  String? _message;
  bool _passwordVisible = false;
  String _testEmail = '';
  bool _showTestEmailDialog = false;
  bool _showGmailInstructions = false;

  @override
  void initState() {
    super.initState();
    // Initialize with passed-in settings first as fallback
    _populateFromSettings(component.settings);
    // Then fetch latest from server
    _fetchLatestSettings();
  }

  void _populateFromSettings(Settings settings) {
    _smtpHost = settings.smtpHost;
    _smtpPort = settings.smtpPort;
    _smtpUsername = settings.smtpUsername;
    _smtpPassword = settings.smtpPassword;
    _smtpFromEmail = settings.smtpFromEmail;
    _smtpFromName = settings.smtpFromName;
    _smtpUseTls = settings.smtpUseTls;
    _smtpUseStartTls = settings.smtpUseStartTls;
    _relayNotificationEnabled = settings.relayNotificationEnabled;
    _relayNotificationEmail = settings.relayNotificationEmail;
    _deviceRestartNotificationEnabled = settings.deviceRestartNotificationEnabled;
    _deviceRestartNotificationEmail = settings.deviceRestartNotificationEmail;
    _voltageNotificationEnabled = settings.voltageNotificationEnabled;
    _voltageNotificationEmail = settings.voltageNotificationEmail;
    _voltageHighThreshold = settings.voltageHighThreshold;
    _voltageLowThreshold = settings.voltageLowThreshold;
    _relayNotificationPreventDuplicates = settings.relayNotificationPreventDuplicates;
    _relayNotificationCooldownMinutes = settings.relayNotificationCooldownMinutes;
  }

  Future<void> _fetchLatestSettings() async {
    try {
      final settings = await ApiService.getSettings();
      if (mounted) {
        setState(() {
          _populateFromSettings(settings);
          _isLoadingSettings = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingSettings = false;
          _message = 'Note: Could not fetch latest settings from server. Showing cached values.';
        });
      }
    }
  }

  Future<void> _saveSettings() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      await ApiService.setSmtpSettings({
        'smtpHost': _smtpHost,
        'smtpPort': _smtpPort,
        'smtpUsername': _smtpUsername,
        'smtpPassword': _smtpPassword,
        'smtpFromEmail': _smtpFromEmail,
        'smtpFromName': _smtpFromName,
        'smtpUseTls': _smtpUseTls,
        'smtpUseStartTls': _smtpUseStartTls,
        'relayNotificationEnabled': _relayNotificationEnabled,
        'relayNotificationEmail': _relayNotificationEmail,
        'deviceRestartNotificationEnabled': _deviceRestartNotificationEnabled,
        'deviceRestartNotificationEmail': _deviceRestartNotificationEmail,
        'voltageNotificationEnabled': _voltageNotificationEnabled,
        'voltageNotificationEmail': _voltageNotificationEmail,
        'voltageHighThreshold': _voltageHighThreshold,
        'voltageLowThreshold': _voltageLowThreshold,
        'relayNotificationPreventDuplicates': _relayNotificationPreventDuplicates,
        'relayNotificationCooldownMinutes': _relayNotificationCooldownMinutes,
      });
      setState(() {
        _message = 'SMTP settings saved successfully!';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _message = 'Error saving settings: $e';
        _isLoading = false;
      });
    }
  }

  void _applyGmailSettings() {
    setState(() {
      _smtpHost = 'smtp.gmail.com';
      _smtpPort = 587;
      _smtpUseTls = false;
      _smtpUseStartTls = true;
      _showGmailInstructions = true;
      _message = 'Gmail settings applied. Enter your Gmail address and App Password below.';
    });
  }

  Future<void> _testConnection() async {
    if (_testEmail.isEmpty) {
      setState(() {
        _showTestEmailDialog = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      final result = await ApiService.testSmtpConnection({
        'smtpHost': _smtpHost,
        'smtpPort': _smtpPort,
        'smtpUsername': _smtpUsername,
        'smtpPassword': _smtpPassword,
        'smtpFromEmail': _smtpFromEmail,
        'smtpFromName': _smtpFromName,
        'smtpUseTls': _smtpUseTls,
        'smtpUseStartTls': _smtpUseStartTls,
        'testEmail': _testEmail,
      });

      setState(() {
        _message = result['message'] as String?;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _message = 'Error testing connection: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Component build(BuildContext context) {
    // Show loading indicator while fetching settings
    if (_isLoadingSettings) {
      return div(classes: 'space-y-6', [
        div(classes: 'flex items-center justify-center py-8', [
          span(classes: 'text-gray-600', [.text('Loading email settings...')]),
        ]),
      ]);
    }

    return div(classes: 'space-y-6', [
      // Test Email Dialog
      if (_showTestEmailDialog)
        div(classes: 'fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50', [
          div(classes: 'bg-white rounded-lg p-6 max-w-md w-full mx-4', [
            h3(classes: 'text-lg font-semibold mb-4', [.text('Enter Test Email Address')]),
            p(classes: 'text-sm text-gray-600 mb-4', [
             .text('A test email will be sent to this address to verify your SMTP configuration.')
            ]),
            input<String>(
              type: InputType.email,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 mb-4',
              value: _testEmail,
              attributes: {'placeholder': 'test@example.com', 'autofocus': ''},
              onChange: (value) => setState(() => _testEmail = value),
            ),
            div(classes: 'flex justify-end space-x-2', [
              button(
                classes: 'px-4 py-2 text-gray-600 hover:text-gray-800',
                onClick: () => setState(() {
                  _showTestEmailDialog = false;
                  _testEmail = '';
                }),
                [.text('Cancel')],
              ),
              button(
                classes: 'px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50',
                attributes: {if (_testEmail.isEmpty) 'disabled': ''},
                onClick: () {
                  setState(() => _showTestEmailDialog = false);
                  _testConnection();
                },
                [.text('Send Test Email')],
              ),
            ]),
          ]),
        ]),

      // Header
      div(classes: 'border-b border-gray-200 pb-4', [
        h3(classes: 'text-lg font-semibold text-gray-800', [
         .text('Email (SMTP) Settings')
        ]),
        p(classes: 'text-sm text-gray-600 mt-1', [
         .text('Configure SMTP settings for sending email notifications.')
        ]),
      ]),

      // Quick Setup Buttons
      div(classes: 'flex flex-wrap gap-2', [
        button(
          classes: 'px-4 py-2 bg-red-500 text-white rounded-md hover:bg-red-600 transition flex items-center gap-2',
          onClick: _applyGmailSettings,
          [
            span([.text('📧')]),
            .text('Gmail Quick Setup'),
          ],
        ),
        button(
          classes: 'px-4 py-2 bg-blue-500 text-white rounded-md hover:bg-blue-600 transition flex items-center gap-2',
          onClick: () => setState(() {
            _smtpHost = 'smtp.office365.com';
            _smtpPort = 587;
            _smtpUseTls = false;
            _smtpUseStartTls = true;
            _showGmailInstructions = false;
            _message = 'Office 365 settings applied. Enter your email and password below.';
          }),
          [
            span([.text('📬')]),
            .text('Office 365 Setup'),
          ],
        ),
      ]),

      // Gmail App Password Instructions
      if (_showGmailInstructions)
        div(classes: 'bg-amber-50 border border-amber-300 rounded-lg p-4', [
          div(classes: 'flex items-start gap-3', [
            span(classes: 'text-2xl', [.text('⚠️')]),
            div(classes: 'flex-1', [
              h4(classes: 'font-semibold text-amber-800 mb-2', [
                .text('Gmail Requires an App Password')
              ]),
              p(classes: 'text-sm text-amber-700 mb-3', [
                .text('Gmail does not allow regular passwords for SMTP. You must create an App Password:')
              ]),
              ol(classes: 'text-sm text-amber-700 space-y-2 list-decimal list-inside', [
                li([.text('Go to your Google Account settings')]),
                li([.text('Navigate to Security > 2-Step Verification (must be enabled)')]),
                li([.text('Scroll down and click "App passwords"')]),
                li([.text('Select "Mail" and your device, then click "Generate"')]),
                li([.text('Copy the 16-character password and paste it in the Password field below')]),
              ]),
              div(classes: 'mt-3', [
                a(
                  href: 'https://myaccount.google.com/apppasswords',
                  target: Target.blank,
                  classes: 'inline-flex items-center gap-2 px-4 py-2 bg-amber-600 text-white rounded-md hover:bg-amber-700 transition text-sm',
                  [
                    .text('Open Google App Passwords'),
                    span([.text('↗')]),
                  ],
                ),
              ]),
              button(
                classes: 'mt-2 text-sm text-amber-600 hover:text-amber-800 underline',
                onClick: () => setState(() => _showGmailInstructions = false),
                [.text('Hide instructions')],
              ),
            ]),
          ]),
        ]),

      // Message display
      if (_message != null)
        div(
          classes: 'p-4 rounded-md ${_message!.contains('Error') || _message!.contains('failed') ? "bg-red-50 text-red-700 border border-red-200" : "bg-green-50 text-green-700 border border-green-200"}',
          [.text(_message!)],
        ),

      // Server Configuration
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Server Configuration')
        ]),

        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('SMTP Host')
            ]),
            input<String>(
              type: InputType.text,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _smtpHost,
              attributes: {'placeholder': 'smtp.gmail.com'},
              onChange: (value) => setState(() => _smtpHost = value),
            ),
          ]),

          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('SMTP Port')
            ]),
            input<num?>(
              type: InputType.number,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _smtpPort.toString(),
              onChange: (value) => setState(() => _smtpPort = value?.toInt() ?? 587),
            ),
          ]),
        ]),

        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('Username')
            ]),
            input<String>(
              type: InputType.text,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _smtpUsername,
              attributes: {'placeholder': 'your-email@gmail.com'},
              onChange: (value) => setState(() => _smtpUsername = value),
            ),
          ]),

          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('Password')
            ]),
            div(classes: 'relative', [
              input<String>(
                type: _passwordVisible ? InputType.text : InputType.password,
                classes: 'w-full px-3 py-2 pr-10 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
                value: _smtpPassword,
                attributes: {'placeholder': 'App password or SMTP password'},
                onChange: (value) => setState(() => _smtpPassword = value),
              ),
              button(
                classes: 'absolute inset-y-0 right-0 px-3 flex items-center text-gray-600 hover:text-gray-800',
                onClick: () => setState(() => _passwordVisible = !_passwordVisible),
                [.text(_passwordVisible ? '🙈' : '👁️')],
              ),
            ]),
          ]),
        ]),
      ]),

      // Email Configuration
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Email Configuration')
        ]),

        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('From Email Address')
            ]),
            input<String>(
              type: InputType.email,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _smtpFromEmail,
              attributes: {'placeholder': 'iot-system@yourcompany.com'},
              onChange: (value) => setState(() => _smtpFromEmail = value),
            ),
          ]),

          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('From Name')
            ]),
            input<String>(
              type: InputType.text,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _smtpFromName,
              attributes: {'placeholder': 'IOX Relay Mini System'},
              onChange: (value) => setState(() => _smtpFromName = value),
            ),
          ]),
        ]),
      ]),

      // Security Settings
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Security Settings')
        ]),

        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div(classes: 'flex items-center', [
            input<bool?>(
              type: InputType.checkbox,
              classes: 'mr-3',
              checked: _smtpUseTls,
              onChange: (value) => setState(() => _smtpUseTls = value ?? false),
            ),
            div([
              label(classes: 'text-sm font-medium text-gray-700', [
               .text('Use TLS/SSL')
              ]),
              p(classes: 'text-xs text-gray-500', [
               .text('Encrypt the connection (recommended)')
              ]),
            ]),
          ]),

          div(classes: 'flex items-center', [
            input<bool?>(
              type: InputType.checkbox,
              classes: 'mr-3',
              checked: _smtpUseStartTls,
              onChange: (value) => setState(() => _smtpUseStartTls = value ?? false),
            ),
            div([
              label(classes: 'text-sm font-medium text-gray-700', [
               .text('Use STARTTLS')
              ]),
              p(classes: 'text-xs text-gray-500', [
               .text('Upgrade connection to TLS (Gmail, Outlook)')
              ]),
            ]),
          ]),
        ]),
      ]),

      // Relay Notification Settings
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Relay Notification Settings')
        ]),

        div(classes: 'bg-yellow-50 border border-yellow-200 rounded-md p-3 mb-4', [
          p(classes: 'text-sm text-yellow-700', [
           .text('Enable email notifications when relays are turned on, off, or cycled.')
          ]),
        ]),

        div(classes: 'flex items-center mb-4', [
          input<bool?>(
            type: InputType.checkbox,
            classes: 'mr-3',
            checked: _relayNotificationEnabled,
            onChange: (value) => setState(() => _relayNotificationEnabled = value ?? false),
          ),
          div([
            label(classes: 'text-sm font-medium text-gray-700', [
             .text('Enable Relay Action Notifications')
            ]),
            p(classes: 'text-xs text-gray-500', [
             .text('Send email alerts for relay state changes')
            ]),
          ]),
        ]),

        if (_relayNotificationEnabled) ...[
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('Notification Email Address')
            ]),
            input<String>(
              type: InputType.email,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _relayNotificationEmail,
              attributes: {'placeholder': 'notifications@example.com'},
              onChange: (value) => setState(() => _relayNotificationEmail = value),
            ),
            p(classes: 'text-xs text-gray-500 mt-1', [
             .text('Email address to receive relay action notifications')
            ]),
          ]),

          div(classes: 'mt-4', [
            div(classes: 'flex items-center mb-3', [
              input<bool?>(
                type: InputType.checkbox,
                classes: 'mr-3',
                checked: _relayNotificationPreventDuplicates,
                onChange: (value) => setState(() => _relayNotificationPreventDuplicates = value ?? false),
              ),
              div([
                label(classes: 'text-sm font-medium text-gray-700', [
                 .text('Prevent Duplicate Notifications')
                ]),
                p(classes: 'text-xs text-gray-500', [
                 .text('Avoid email spam during restart loops or rapid relay changes')
                ]),
              ]),
            ]),

            if (_relayNotificationPreventDuplicates)
              div([
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
                 .text('Cooldown Period (Minutes)')
                ]),
                input<num?>(
                  type: InputType.number,
                  classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
                  value: _relayNotificationCooldownMinutes.toString(),
                  attributes: {'min': '1', 'max': '1440'},
                  onChange: (value) => setState(() => _relayNotificationCooldownMinutes = value?.toInt() ?? 5),
                ),
                p(classes: 'text-xs text-gray-500 mt-1', [
                 .text('Minimum time between duplicate notifications for the same relay action')
                ]),
              ]),
          ]),
        ],
      ]),

      // Device Restart Notification Settings
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Device Restart Notification Settings')
        ]),

        div(classes: 'bg-blue-50 border border-blue-200 rounded-md p-3 mb-4', [
          p(classes: 'text-sm text-blue-700', [
           .text('Receive email notifications when the device restarts or reboots.')
          ]),
        ]),

        div(classes: 'flex items-center mb-4', [
          input<bool?>(
            type: InputType.checkbox,
            classes: 'mr-3',
            checked: _deviceRestartNotificationEnabled,
            onChange: (value) => setState(() => _deviceRestartNotificationEnabled = value ?? false),
          ),
          div([
            label(classes: 'text-sm font-medium text-gray-700', [
             .text('Enable Device Restart Notifications')
            ]),
            p(classes: 'text-xs text-gray-500', [
             .text('Send email alerts when the system restarts')
            ]),
          ]),
        ]),

        if (_deviceRestartNotificationEnabled)
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('Restart Notification Email Address')
            ]),
            input<String>(
              type: InputType.email,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              value: _deviceRestartNotificationEmail,
              attributes: {'placeholder': 'admin@example.com'},
              onChange: (value) => setState(() => _deviceRestartNotificationEmail = value),
            ),
            p(classes: 'text-xs text-gray-500 mt-1', [
             .text('Email address to receive device restart notifications')
            ]),
          ]),
      ]),

      // Voltage Monitoring Settings
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Voltage Monitoring Settings')
        ]),

        div(classes: 'bg-orange-50 border border-orange-200 rounded-md p-3 mb-4', [
          p(classes: 'text-sm text-orange-700', [
           .text('Monitor system voltage and receive alerts when it goes above or below configured thresholds.')
          ]),
        ]),

        div(classes: 'flex items-center mb-4', [
          input<bool?>(
            type: InputType.checkbox,
            classes: 'mr-3',
            checked: _voltageNotificationEnabled,
            onChange: (value) => setState(() => _voltageNotificationEnabled = value ?? false),
          ),
          div([
            label(classes: 'text-sm font-medium text-gray-700', [
             .text('Enable Voltage Monitoring Alerts')
            ]),
            p(classes: 'text-xs text-gray-500', [
             .text('Send email alerts for voltage threshold violations')
            ]),
          ]),
        ]),

        if (_voltageNotificationEnabled) ...[
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
             .text('Voltage Alert Email Address')
            ]),
            input<String>(
              type: InputType.email,
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 mb-4',
              value: _voltageNotificationEmail,
              attributes: {'placeholder': 'alerts@example.com'},
              onChange: (value) => setState(() => _voltageNotificationEmail = value),
            ),
          ]),

          div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
            div([
              label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
               .text('High Voltage Threshold (V)')
              ]),
              input<num?>(
                type: InputType.number,
                classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
                value: _voltageHighThreshold.toString(),
                attributes: {'step': '0.1', 'min': '0', 'max': '30'},
                onChange: (value) => setState(() => _voltageHighThreshold = value?.toDouble() ?? 14.0),
              ),
              p(classes: 'text-xs text-gray-500 mt-1', [
               .text('Alert when voltage exceeds this value')
              ]),
            ]),

            div([
              label(classes: 'block text-sm font-medium text-gray-700 mb-2', [
               .text('Low Voltage Threshold (V)')
              ]),
              input<num?>(
                type: InputType.number,
                classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
                value: _voltageLowThreshold.toString(),
                attributes: {'step': '0.1', 'min': '0', 'max': '30'},
                onChange: (value) => setState(() => _voltageLowThreshold = value?.toDouble() ?? 11.0),
              ),
              p(classes: 'text-xs text-gray-500 mt-1', [
               .text('Alert when voltage falls below this value')
              ]),
            ]),
          ]),

          div(classes: 'bg-gray-50 border border-gray-200 rounded-md p-3 mt-4', [
            h5(classes: 'text-sm font-semibold text-gray-700 mb-2', [
             .text('Typical 12V System Thresholds:')
            ]),
            div(classes: 'text-sm text-gray-600 space-y-1', [
              p([.text('Low voltage: 10.5V - 11.5V (battery protection)')]),
              p([.text('Normal range: 11.5V - 14.4V')]),
              p([.text('High voltage: 14.4V - 15.0V (overcharge protection)')]),
              p([.text('Critical high: >15.0V (potential damage)')]),
            ]),
          ]),
        ],
      ]),

      // Actions
      div(classes: 'flex justify-between items-center pt-6 border-t border-gray-200', [
        button(
          classes: 'px-4 py-2 bg-gray-600 text-white rounded-md hover:bg-gray-700 disabled:opacity-50',
          attributes: {if (_isLoading) 'disabled': ''},
          onClick: () {
            setState(() => _showTestEmailDialog = true);
          },
          [
            if (_isLoading)
              span(classes: 'mr-2', [.text('⏳')])
            else
              span(classes: 'mr-2', [.text('🔧')]),
           .text('Test Connection'),
          ],
        ),

        button(
          classes: 'px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50',
          attributes: {if (_isLoading) 'disabled': ''},
          onClick: _saveSettings,
          [
            if (_isLoading)
              span(classes: 'mr-2', [.text('⏳')])
            else
              span(classes: 'mr-2', [.text('💾')]),
           .text('Save Settings'),
          ],
        ),
      ]),

      // Help Text
      div(classes: 'bg-blue-50 border border-blue-200 rounded-md p-4', [
        h5(classes: 'text-sm font-semibold text-blue-800 mb-2', [
         .text('Common SMTP Settings:')
        ]),
        div(classes: 'text-sm text-blue-700 space-y-1', [
          p([.text('Gmail: smtp.gmail.com:587 (use app password)')]),
          p([.text('Outlook: smtp-mail.outlook.com:587')]),
          p([.text('Yahoo: smtp.mail.yahoo.com:587')]),
          p([.text('Office 365: smtp.office365.com:587')]),
        ]),
      ]),
    ]);
  }
}
