import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:iox_relay_p4_webapp/api/api_client.dart';
import 'package:iox_relay_p4_webapp/api/api_service.dart';
import 'package:iox_relay_p4_webapp/components/footer.dart';
import 'package:iox_relay_p4_webapp/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

@client
class LoginPage extends StatefulComponent {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  String username = "";
  String password = "";
  String _errorMessage = "";
  bool _showPassword = false;

  @override
  Component build(BuildContext context) {
    return div(classes: "flex flex-col min-h-screen bg-gradient-to-br from-gray-50 to-gray-100", [
      main_(
        classes: 'flex flex-grow items-center justify-center px-4 sm:px-6 lg:px-8 py-12',
        [
          div(
            classes: 'max-w-md w-full',
            [
              div(classes: 'text-center mb-8', [
                h1(
                  classes: 'text-3xl font-bold text-gray-900 mb-2',
                  [.text('IOX Relay Mini')],
                ),
                p(
                  classes: 'text-sm text-gray-600 font-medium',
                  [.text('Relay Control System')],
                ),
              ]),
              div(
                classes: 'bg-white rounded-xl shadow-xl border border-gray-200 p-8',
                [
                  form(
                    events: {
                      'submit': (event) {
                        (event as JSObject).callMethod('preventDefault'.toJS);
                        _login();
                      }
                    },
                    [
                    div([
                      h2(classes: 'text-xl font-bold text-gray-800 mb-2', [.text('Sign In')]),
                      p(classes: 'text-sm text-gray-600 mb-6', [.text('Access the control panel')]),
                    ]),
                    input(attributes: {'type': 'hidden', 'name': 'remember', 'value': 'true'}),
                    div(classes: 'space-y-4', [
                      div([
                        label(
                          attributes: {'for': 'username'},
                          classes: 'block text-sm font-medium text-gray-700 mb-1',
                          [.text('Username')],
                        ),
                        input(
                            id: 'username',
                            classes: 'appearance-none block w-full px-4 py-3 border border-gray-300 placeholder-gray-400 text-gray-900 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-colors text-sm',
                            attributes: {
                              'name': 'username',
                              'type': 'text',
                              'autocomplete': 'username',
                              'required': '',
                              'placeholder': 'Enter your username',
                              'value': username
                            },
                            events: {'input': (event) {
                              try {
                                var target = (event as JSObject).getProperty('target'.toJS) as JSObject;
                                var value = target.getProperty('value'.toJS).toString();
                                setState(() => username = value);
                              } catch (_) {}
                            }},
                            ),
                      ]),
                      div(
                        classes: 'relative',
                        [
                          label(
                            attributes: {'for': 'password'},
                            classes: 'block text-sm font-medium text-gray-700 mb-1',
                            [.text('Password')],
                          ),
                          input(
                              id: 'password',
                              classes: 'appearance-none block w-full px-4 py-3 pr-12 border border-gray-300 placeholder-gray-400 text-gray-900 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-colors text-sm',
                              attributes: {
                                'name': 'password',
                                'type': _showPassword ? 'text' : 'password',
                                'autocomplete': 'current-password',
                                'required': '',
                                'placeholder': 'Enter your password',
                                'value': password
                              },
                              events: {
                                'input': (event) {
                                  try {
                                    var target = (event as JSObject).getProperty('target'.toJS) as JSObject;
                                    var value = target.getProperty('value'.toJS).toString();
                                    setState(() => password = value);
                                  } catch (_) {}
                                },
                                'keyup': (e) {
                                  var keyCode = (e as JSObject).getProperty('keyCode'.toJS).toString();
                                  if (keyCode == '13') {
                                    _login();
                                  }
                                }
                              },
                              ),
                          button(
                            classes: 'absolute right-0 top-8 pr-4 flex items-center h-12 text-gray-400 hover:text-gray-600 transition-colors',
                            events: {'click': (event) => setState(() => _showPassword = !_showPassword)},
                            [
                              svg(
                                classes: 'h-5 w-5',
                                attributes: {'fill': 'none', 'viewBox': '0 0 24 24', 'stroke': 'currentColor'},
                                [
                                  path([], attributes: {
                                    'stroke-linecap': 'round',
                                    'stroke-linejoin': 'round',
                                    'stroke-width': '2',
                                    'd': _showPassword
                                        ? 'M15 12a3 3 0 11-6 0 3 3 0 616 0z M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z'
                                        : 'M13.875 18.825A10.05 10.05 0 0112 19c-4.478 0-8.268-2.943-9.543-7a9.97 9.97 0 011.563-3.029m5.858.908a3 3 0 114.243 4.243M9.878 9.878l4.242 4.242M9.88 9.88l-3.29-3.29m7.532 7.532l3.29 3.29M3 3l3.59 3.59m0 0A9.953 9.953 0 0112 5c4.478 0 8.268 2.943 9.543 7a10.025 10.025 0 01-4.132 5.411m0 0L21 21',
                                  }),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ]),
                    if (_errorMessage.isNotEmpty)
                      div(classes: 'bg-red-50 border border-red-200 rounded-lg p-3 mt-4', [
                        div(classes: 'flex items-start', [
                          RawText('<svg class="w-5 h-5 text-red-500 mt-0.5 mr-2 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>'),
                          p(classes: 'text-sm text-red-700 font-medium', [.text(_errorMessage)]),
                        ]),
                      ]),
                    div(classes: 'mt-6', [
                      button(
                        attributes: {'type': 'button'},
                        events: {'click': (event) => _login()},
                        classes: 'w-full flex justify-center items-center py-3 px-4 border border-transparent text-sm font-semibold rounded-lg text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 shadow-sm transition-colors',
                        [
                          .text('Sign in'),
                          RawText('<svg class="w-5 h-5 ml-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16l4-4m0 0l-4-4m4 4H3m5-4V7a3 3 0 013-3h7a3 3 0 013 3v10a3 3 0 01-3 3h-7a3 3 0 01-3-3v-1"/></svg>'),
                        ],
                      ),
                    ]),
                    ]),
                ],
              ),
            ],
          ),
        ],
      ),
      Footer()
    ]);
  }

  Future _login() async {
    final response = await ApiService.login(username, password);

    if (response.success) {
      setState(() {
        password = '';
      });

      // Store token in ApiClient
      ApiClient.instance.setToken(response.token!);
      await sessionManager.registerSignedInUser(response.token!, response.username!);
      await Future.delayed(Duration(milliseconds: 100));
      Router.of(context).push('/');
    } else {
      setState(() {
        _errorMessage = response.message ?? "Invalid username or password";
        username = "";
        password = "";
      });
    }
  }
}
