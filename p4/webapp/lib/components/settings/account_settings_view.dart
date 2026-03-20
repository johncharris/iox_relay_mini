import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:iox_relay_p4_webapp/api/api_service.dart';
import 'package:iox_relay_p4_webapp/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

@client
class AccountSettingsView extends StatefulComponent {
  const AccountSettingsView({super.key});

  @override
  State<AccountSettingsView> createState() => AccountSettingsViewState();
}

class AccountSettingsViewState extends State<AccountSettingsView> {
  // Form state
  String _currentPassword = '';
  String _newPassword = '';
  String _confirmPassword = '';

  // UI state
  bool _isLoading = false;
  String? _message;
  bool _isError = false;
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  @override
  Component build(BuildContext context) {
    return div(classes: 'space-y-6', [
      // Header
      div([
        h3(classes: 'text-lg font-semibold text-gray-900', [
          .text('Account Settings'),
        ]),
        p(classes: 'text-sm text-gray-600 mt-1', [
          .text('Manage your account security'),
        ]),
      ]),

      // Password Change Section
      div(classes: 'border-t border-gray-200 pt-6', [
        h4(classes: 'text-md font-medium text-gray-800 mb-4', [
          .text('Change Password'),
        ]),

        div(classes: 'space-y-4 max-w-md', [
          // Current Password
          _buildPasswordField(
            id: 'current-password',
            labelText: 'Current Password',
            value: _currentPassword,
            showPassword: _showCurrentPassword,
            onChanged: (value) => setState(() => _currentPassword = value),
            onToggleVisibility: () =>
                setState(() => _showCurrentPassword = !_showCurrentPassword),
            placeholder: 'Enter your current password',
          ),

          // New Password
          _buildPasswordField(
            id: 'new-password',
            labelText: 'New Password',
            value: _newPassword,
            showPassword: _showNewPassword,
            onChanged: (value) => setState(() => _newPassword = value),
            onToggleVisibility: () =>
                setState(() => _showNewPassword = !_showNewPassword),
            placeholder: 'Enter new password (min 6 characters)',
          ),

          // Confirm New Password
          _buildPasswordField(
            id: 'confirm-password',
            labelText: 'Confirm New Password',
            value: _confirmPassword,
            showPassword: _showConfirmPassword,
            onChanged: (value) => setState(() => _confirmPassword = value),
            onToggleVisibility: () =>
                setState(() => _showConfirmPassword = !_showConfirmPassword),
            placeholder: 'Confirm new password',
          ),

          // Message display (error or success)
          if (_message != null)
            div(
              classes: _isError
                  ? 'bg-red-50 border border-red-200 rounded-lg p-3'
                  : 'bg-green-50 border border-green-200 rounded-lg p-3',
              [
                div(classes: 'flex items-start', [
                  RawText(_isError
                      ? '<svg class="w-5 h-5 text-red-500 mt-0.5 mr-2 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>'
                      : '<svg class="w-5 h-5 text-green-500 mt-0.5 mr-2 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/></svg>'),
                  p(
                    classes: _isError
                        ? 'text-sm text-red-700 font-medium'
                        : 'text-sm text-green-700 font-medium',
                    [.text(_message!)],
                  ),
                ]),
              ],
            ),

          // Submit Button
          div(classes: 'pt-2', [
            button(
              classes: _isLoading
                  ? 'px-6 py-2 bg-blue-400 text-white rounded-md cursor-not-allowed text-sm font-medium'
                  : 'px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition text-sm font-medium',
              attributes: {
                'type': 'button',
                if (_isLoading) 'disabled': '',
              },
              events: {
                'click': (event) {
                  if (!_isLoading) _changePassword();
                },
              },
              [
                .text(_isLoading ? 'Changing Password...' : 'Change Password'),
              ],
            ),
          ]),
        ]),
      ]),

      // Session Info Section
      div(classes: 'border-t border-gray-200 pt-6', [
        h4(classes: 'text-md font-medium text-gray-800 mb-4', [
          .text('Session'),
        ]),
        div(classes: 'p-4 bg-gray-50 rounded-lg', [
          div(classes: 'flex items-center justify-between', [
            div([
              p(classes: 'text-sm text-gray-600', [
                .text('Signed in as:'),
              ]),
              p(classes: 'text-sm font-medium text-gray-900', [
                .text(sessionManager.username ?? 'Unknown'),
              ]),
            ]),
            button(
              classes:
                  'px-4 py-2 bg-gray-600 text-white rounded-md hover:bg-gray-700 transition text-sm font-medium',
              events: {
                'click': (event) async {
                  await sessionManager.signOutDevice();
                  Router.of(context).replace('/login');
                },
              },
              [.text('Sign Out')],
            ),
          ]),
        ]),
      ]),
    ]);
  }

  Component _buildPasswordField({
    required String id,
    required String labelText,
    required String value,
    required bool showPassword,
    required void Function(String) onChanged,
    required void Function() onToggleVisibility,
    String? placeholder,
  }) {
    return div([
      label(
        attributes: {'for': id},
        classes: 'block text-sm font-medium text-gray-700 mb-1',
        [.text(labelText)],
      ),
      div(classes: 'relative', [
        input(
          id: id,
          classes: [
            'appearance-none',
            'block',
            'w-full',
            'px-4',
            'py-3',
            'pr-12',
            'border',
            'border-gray-300',
            'text-gray-900',
            'rounded-lg',
            'focus:outline-none',
            'focus:ring-2',
            'focus:ring-blue-500',
            'focus:border-transparent',
            'transition-colors',
            'text-sm'
          ].join(' '),
          attributes: {
            'type': showPassword ? 'text' : 'password',
            'value': value,
            if (placeholder != null) 'placeholder': placeholder,
          },
          events: {
            'input': (event) {
              try {
                var target =
                    (event as JSObject).getProperty('target'.toJS) as JSObject;
                var inputValue = target.getProperty('value'.toJS).toString();
                onChanged(inputValue);
              } catch (_) {}
            },
          },
        ),
        button(
          classes: [
            'absolute',
            'right-0',
            'top-0',
            'pr-4',
            'flex',
            'items-center',
            'h-full',
            'text-gray-400',
            'hover:text-gray-600',
            'transition-colors'
          ].join(' '),
          attributes: {'type': 'button'},
          events: {'click': (event) => onToggleVisibility()},
          [
            svg(
              classes: 'h-5 w-5',
              attributes: {
                'fill': 'none',
                'viewBox': '0 0 24 24',
                'stroke': 'currentColor',
              },
              [
                path([], attributes: {
                  'stroke-linecap': 'round',
                  'stroke-linejoin': 'round',
                  'stroke-width': '2',
                  'd': showPassword
                      ? 'M15 12a3 3 0 11-6 0 3 3 0 016 0z M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z'
                      : 'M13.875 18.825A10.05 10.05 0 0112 19c-4.478 0-8.268-2.943-9.543-7a9.97 9.97 0 011.563-3.029m5.858.908a3 3 0 114.243 4.243M9.878 9.878l4.242 4.242M9.88 9.88l-3.29-3.29m7.532 7.532l3.29 3.29M3 3l3.59 3.59m0 0A9.953 9.953 0 0112 5c4.478 0 8.268 2.943 9.543 7a10.025 10.025 0 01-4.132 5.411m0 0L21 21',
                }),
              ],
            ),
          ],
        ),
      ]),
    ]);
  }

  bool _validateForm() {
    if (_currentPassword.isEmpty) {
      setState(() {
        _message = 'Please enter your current password';
        _isError = true;
      });
      return false;
    }

    if (_newPassword.isEmpty) {
      setState(() {
        _message = 'Please enter a new password';
        _isError = true;
      });
      return false;
    }

    if (_newPassword.length < 6) {
      setState(() {
        _message = 'New password must be at least 6 characters';
        _isError = true;
      });
      return false;
    }

    if (_newPassword != _confirmPassword) {
      setState(() {
        _message = 'New passwords do not match';
        _isError = true;
      });
      return false;
    }

    if (_newPassword == _currentPassword) {
      setState(() {
        _message = 'New password must be different from current password';
        _isError = true;
      });
      return false;
    }

    return true;
  }

  Future<void> _changePassword() async {
    // Validate first
    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
      _message = null;
      _isError = false;
    });

    try {
      // Call custom auth changePassword endpoint
      final success = await ApiService.changePassword(
        _currentPassword,
        _newPassword,
      );

      if (success) {
        setState(() {
          _isLoading = false;
          _message =
              'Password changed successfully. Please log in with your new password.';
          _isError = false;
        });

        // Wait a moment for user to see success message
        await Future.delayed(Duration(seconds: 2));

        // Sign out and redirect to login
        await sessionManager.signOutDevice();
        Router.of(context).replace('/login');
      } else {
        setState(() {
          _isLoading = false;
          _message = 'Current password is incorrect.';
          _isError = true;
          _currentPassword = '';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _message = 'Failed to change password. Please try again.';
        _isError = true;
      });
    }
  }
}
