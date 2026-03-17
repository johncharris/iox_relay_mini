import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

class DeviceSettingsView extends StatefulComponent {
  const DeviceSettingsView(this.settings, {super.key});

  final Settings settings;

  @override
  State createState() => DeviceSettingsViewState();
}

class DeviceSettingsViewState extends State<DeviceSettingsView> {
  String _deviceName = '';
  String _deviceDescription = '';
  String _deviceLocation = '';
  String _maintainerContactInfo = '';
  bool _isRebooting = false;
  bool _showRebootConfirm = false;
  bool _isResetting = false;
  bool _showResetConfirm = false;
  String _resetConfirmationText = '';

  @override
  void initState() {
    var settings = component.settings;
    _deviceName = settings.name;
    _deviceDescription = settings.description;
    _deviceLocation = settings.location;
    _maintainerContactInfo = settings.maintainerContactInfo;
    super.initState();
  }

  @override
  Component build(BuildContext context) {
    final settings = component.settings;

    return div(classes: 'relative space-y-6', [
      // Reboot confirmation dialog
      if (_showRebootConfirm)
        div(
          classes: 'fixed inset-0 bg-gray-900 bg-opacity-50 flex justify-center items-center z-50',
          [
            div(
              classes: 'bg-white p-6 rounded-lg shadow-lg max-w-md w-full mx-4',
              [
                h3(classes: 'text-xl font-bold mb-4 text-gray-800', [
                 .text('Confirm Reboot')
                ]),
                p(classes: 'mb-4 text-gray-600', [
                 .text('Are you sure you want to reboot the device? '
                       'The device will restart and all connections will be temporarily lost. '
                       'This usually takes about 30-60 seconds.')
                ]),
                div(classes: 'mb-6 p-3 bg-red-50 border border-red-200 rounded-md', [
                  p(classes: 'text-sm font-semibold text-red-700', [
                   .text('ENSURE YOU HAVE SAVED ALL CHANGES PRIOR TO REBOOTING DEVICE OR CHANGES WILL BE LOST')
                  ]),
                ]),
                div(
                  classes: 'flex justify-end space-x-2',
                  [
                    button(
                      classes: 'px-4 py-2 bg-gray-300 text-gray-700 rounded hover:bg-gray-400 transition',
                      onClick: () => setState(() => _showRebootConfirm = false),
                      [.text('Cancel')],
                    ),
                    button(
                      classes: 'px-4 py-2 bg-red-600 text-white rounded hover:bg-red-700 transition',
                      onClick: () {
                        setState(() => _showRebootConfirm = false);
                        _rebootDevice();
                      },
                      [.text('Reboot Now')],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

      // Factory Reset confirmation dialog
      if (_showResetConfirm)
        div(
          classes: 'fixed inset-0 bg-gray-900 bg-opacity-50 flex justify-center items-center z-50',
          [
            div(
              classes: 'bg-white p-6 rounded-lg shadow-lg max-w-md w-full mx-4',
              [
                h3(classes: 'text-xl font-bold mb-4 text-gray-800', [
                 .text('Confirm Factory Reset')
                ]),

                // Warning message
                div(classes: 'mb-4 p-4 bg-red-50 border border-red-300 rounded-md', [
                  p(classes: 'text-sm font-bold text-red-800 mb-2', [
                   .text('WARNING: THIS CANNOT BE UNDONE')
                  ]),
                  p(classes: 'text-sm text-red-700', [
                   .text('Factory reset will:')
                  ]),
                  ul(classes: 'text-sm text-red-700 list-disc ml-5 mt-2 space-y-1', [
                    li([.text('Delete all port forwarding rules')]),
                    li([.text('Reset network settings to defaults')]),
                    li([.text('Erase all databases and configurations')]),
                    li([.text('Restart the device')]),
                  ]),
                ]),

                // Post-reset info box
                div(classes: 'mb-4 p-3 bg-blue-50 border border-blue-200 rounded-md', [
                  p(classes: 'text-sm font-semibold text-blue-800 mb-1', [
                   .text('After reset:')
                  ]),
                  p(classes: 'text-sm text-blue-700', [
                   .text('IP address will change to: 192.168.25.25')
                  ]),
                  p(classes: 'text-sm text-blue-700', [
                   .text('Default username: admin')
                  ]),
                  p(classes: 'text-sm text-blue-700', [
                   .text('Default password: admin')
                  ]),
                ]),

                // Confirmation text input
                p(classes: 'mb-2 text-sm font-medium text-gray-700', [
                 .text('Type RESET to confirm:')
                ]),
                input<String>(
                  classes: 'w-full px-3 py-2 mb-4 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-red-500',
                  value: _resetConfirmationText,
                  onChange: (value) => setState(() => _resetConfirmationText = value),
                  attributes: {
                    'placeholder': 'Type RESET here',
                    'autocomplete': 'off',
                  },
                ),

                // Action buttons
                div(
                  classes: 'flex justify-end space-x-2',
                  [
                    button(
                      classes: 'px-4 py-2 bg-gray-300 text-gray-700 rounded hover:bg-gray-400 transition',
                      onClick: () => setState(() {
                        _showResetConfirm = false;
                        _resetConfirmationText = '';
                      }),
                      [.text('Cancel')],
                    ),
                    button(
                      classes: _resetConfirmationText.trim().toUpperCase() == 'RESET'
                        ? 'px-4 py-2 bg-red-600 text-white rounded hover:bg-red-700 transition'
                        : 'px-4 py-2 bg-gray-400 text-white rounded cursor-not-allowed opacity-50',
                      onClick: _resetConfirmationText.trim().toUpperCase() == 'RESET'
                        ? () {
                            setState(() {
                              _showResetConfirm = false;
                              _resetConfirmationText = '';
                            });
                            _factoryResetDevice();
                          }
                        : null,
                      [.text('Factory Reset')],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

      // Header
      div(classes: 'border-b border-gray-200 pb-4', [
        h3(classes: 'text-lg font-semibold text-gray-800', [
         .text('General Settings')
        ]),
        p(classes: 'text-sm text-gray-600 mt-1', [
         .text('Configure basic device identification and location information.')
        ]),
      ]),

      // Info box
      div(classes: 'bg-blue-50 border border-blue-200 rounded-md p-4', [
        p(classes: 'text-sm text-blue-700', [
         .text('This information helps identify your IOX Relay Mini device and is used for system identification.')
        ]),
      ]),

      // Device Information Section
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Device Information')
        ]),

        div(classes: 'grid grid-cols-1 gap-4', [
          _buildTextField(
              "Device Name", settings.name, (value) => _deviceName = value),
          _buildTextField("Device Description", settings.description,
              (value) => _deviceDescription = value),
          _buildTextField("Device Location", settings.location,
              (value) => _deviceLocation = value),
        ]),
      ]),

      // Maintainer Information Section
      div(classes: 'space-y-4', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('Maintainer Information')
        ]),

        _buildTextAreaField(
            "Maintainer Contact Information",
            settings.maintainerContactInfo,
            (value) => _maintainerContactInfo = value),

        p(classes: 'text-xs text-gray-500', [
         .text('Contact information for the person or team responsible for maintaining this device.')
        ]),
      ]),

      // Save button
      div(classes: 'flex justify-end pt-6 border-t border-gray-200', [
        button(
          classes: 'px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition',
          onClick: () => _save(),
          [.text('Save Settings')],
        ),
      ]),

      // System Actions Section
      div(classes: 'space-y-4 pt-6 border-t border-gray-200', [
        h4(classes: 'text-md font-semibold text-gray-700', [
         .text('System Actions')
        ]),

        div(classes: 'bg-yellow-50 border border-yellow-200 rounded-md p-4', [
          div(classes: 'flex items-start justify-between', [
            div(classes: 'flex-1', [
              p(classes: 'text-sm font-medium text-gray-800', [
               .text('Reboot Device')
              ]),
              p(classes: 'text-sm text-gray-600 mt-1', [
               .text('Restart the device. All connections will be temporarily lost. The device will come back online automatically.')
              ]),
            ]),
            button(
              classes: _isRebooting
                ? 'px-4 py-2 bg-gray-400 text-white rounded-md cursor-not-allowed opacity-50'
                : 'px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 transition',
              onClick: _isRebooting ? null : () => _confirmReboot(),
              [.text(_isRebooting ? 'Rebooting...' : 'Reboot')],
            ),
          ]),
        ]),

        // Factory Reset section
        div(classes: 'bg-red-50 border border-red-300 rounded-md p-4', [
          div(classes: 'flex items-start justify-between', [
            div(classes: 'flex-1', [
              p(classes: 'text-sm font-medium text-gray-800', [
               .text('Factory Reset')
              ]),
              p(classes: 'text-sm text-gray-600 mt-1', [
               .text('Reset device to factory defaults. All data, configurations, and settings will be permanently deleted. Use only if you need to completely reset the device.')
              ]),
            ]),
            button(
              classes: _isResetting
                ? 'px-4 py-2 bg-gray-400 text-white rounded-md cursor-not-allowed opacity-50'
                : 'px-4 py-2 bg-red-700 text-white rounded-md hover:bg-red-800 transition',
              onClick: _isResetting ? null : () => _confirmFactoryReset(),
              [.text(_isResetting ? 'Resetting...' : 'Factory Reset')],
            ),
          ]),
        ]),
      ]),
    ]);
  }

  Component _buildTextField(
      String labelText, String initialValue, void Function(String) onChanged) {
    return div([
      div(
        classes: 'block text-sm font-medium text-gray-700 mb-2',
        [.text(labelText)],
      ),
      input<String>(
        classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
        value: initialValue,
        onChange: (value) => onChanged(value),
      ),
    ]);
  }

  Component _buildTextAreaField(
      String labelText, String initialValue, void Function(String) onChanged) {
    return div([
      div(
        classes: 'block text-sm font-medium text-gray-700 mb-2',
        [.text(labelText)],
      ),
      textarea(
        classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
        onInput: (value) => onChanged(value),
        rows: 4,
        [.text(initialValue)],
      ),
    ]);
  }

  Future<void> _save() async {
    await podClient.deviceSettings.setGeneralSettings(
        name: _deviceName,
        description: _deviceDescription,
        location: _deviceLocation,
        maintainerContactInfo: _maintainerContactInfo);

    Router.of(context).push("/");
  }

  void _confirmReboot() {
    setState(() {
      _showRebootConfirm = true;
    });
  }

  Future<void> _rebootDevice() async {
    setState(() {
      _isRebooting = true;
    });

    try {
      final success = await podClient.deviceSettings.rebootDevice();

      if (success) {
        // Reboot initiated successfully
        print('Reboot initiated successfully. Device will restart in 5 seconds.');

        // Wait a moment then reload the browser to reconnect after reboot
        await Future.delayed(Duration(seconds: 5));
        globalContext.callMethod('eval'.toJS, 'window.location.reload()'.toJS);
      } else {
        setState(() {
          _isRebooting = false;
        });
        print('Failed to initiate reboot.');
      }
    } catch (e) {
      setState(() {
        _isRebooting = false;
      });
      print('Error initiating reboot: $e');
    }
  }

  void _confirmFactoryReset() {
    setState(() {
      _showResetConfirm = true;
      _resetConfirmationText = '';
    });
  }

  Future<void> _factoryResetDevice() async {
    setState(() {
      _isResetting = true;
    });

    try {
      // Call the reset endpoint
      // Note: This will likely throw an exception because the server exits during reset
      await podClient.reset.reset();
    } catch (e) {
      // The server exits during reset, which causes a connection error
      // This is expected behavior, so we treat it as success
      print('Factory reset call completed (server exiting is expected): $e');
    }

    // Show success message
    print('Factory reset initiated. Device will reset and restart.');

    // Wait 3 seconds to let user see the "Resetting..." state
    await Future.delayed(Duration(seconds: 3));

    // Show informational dialog about IP change and redirect
    _showResetSuccessDialog();

    // Wait another 30 seconds for reset to complete, then redirect
    await Future.delayed(Duration(seconds: 30));

    // Redirect to login page at new IP address
    globalContext.callMethod('eval'.toJS,
      'window.location.href = "http://192.168.25.25/login"'.toJS);
  }

  void _showResetSuccessDialog() {
    // Create a success dialog that shows while reset is in progress
    final jsCode = '''
      (function() {
        const overlay = document.createElement('div');
        overlay.style.cssText = 'position: fixed; inset: 0; background: rgba(0,0,0,0.8); display: flex; justify-content: center; align-items: center; z-index: 9999;';

        const dialog = document.createElement('div');
        dialog.style.cssText = 'background: white; padding: 2rem; border-radius: 0.5rem; max-width: 500px; text-align: center;';

        dialog.innerHTML = `
          <h2 style="font-size: 1.5rem; font-weight: bold; margin-bottom: 1rem; color: #1f2937;">Factory Reset In Progress</h2>
          <div style="margin: 1.5rem 0; padding: 1rem; background: #fef3c7; border: 1px solid #fbbf24; border-radius: 0.375rem;">
            <p style="font-weight: 600; color: #92400e; margin-bottom: 0.5rem;">Device is resetting to factory defaults...</p>
            <p style="color: #92400e; font-size: 0.875rem;">This may take up to 60 seconds.</p>
          </div>
          <div style="padding: 1rem; background: #dbeafe; border: 1px solid #3b82f6; border-radius: 0.375rem; text-align: left;">
            <p style="font-weight: 600; color: #1e40af; margin-bottom: 0.5rem;">After reset:</p>
            <p style="color: #1e40af; font-size: 0.875rem;">New IP Address: <strong>192.168.25.25</strong></p>
            <p style="color: #1e40af; font-size: 0.875rem;">Username: <strong>admin</strong></p>
            <p style="color: #1e40af; font-size: 0.875rem;">Password: <strong>admin</strong></p>
          </div>
          <p style="margin-top: 1rem; color: #6b7280; font-size: 0.875rem;">You will be redirected to the login page automatically...</p>
        `;

        overlay.appendChild(dialog);
        document.body.appendChild(overlay);
      })();
    ''';

    globalContext.callMethod('eval'.toJS, jsCode.toJS);
  }
}
