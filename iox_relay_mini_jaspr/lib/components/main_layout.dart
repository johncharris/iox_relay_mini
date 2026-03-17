import 'dart:async';
import 'package:iox_relay_mini_jaspr/components/sidebar_navigation.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class MainLayout extends StatefulComponent {
  final Component child;
  final String pageTitle;
  final String pageSubtitle;

  const MainLayout({
    required this.child,
    this.pageTitle = 'Dashboard',
    this.pageSubtitle = 'System Overview',
    super.key,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _sidebarOpen = false;
  double? _voltage;
  StreamSubscription? _voltageSubscription;

  @override
  void initState() {
    super.initState();
    _voltageSubscription = podClient.deviceMetric.watchVoltage().listen(
      (voltage) {
        if (mounted) setState(() => _voltage = voltage);
      },
      onError: (error) => print('Voltage stream error: $error'),
      cancelOnError: false,
    );
  }

  @override
  void dispose() {
    _voltageSubscription?.cancel();
    super.dispose();
  }

  void _toggleSidebar() {
    setState(() => _sidebarOpen = !_sidebarOpen);
  }

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex h-screen overflow-hidden',
      [
        div(
          id: 'mobile-overlay',
          classes: 'mobile-overlay ${_sidebarOpen ? 'active' : ''}',
          events: {'click': (e) => _toggleSidebar()},
          [],
        ),
        SidebarNavigation(isOpen: _sidebarOpen, onClose: _toggleSidebar),
        div(
          id: 'main-content',
          classes: 'flex-1 flex flex-col overflow-hidden',
          [
            header(
              classes: 'bg-white shadow-sm border-b border-gray-200',
              [
                div(
                  classes: 'flex items-center justify-between px-4 md:px-6 py-3 md:py-4',
                  [
                    div(classes: 'flex items-center space-x-4', [
                      button(
                        id: 'sidebar-toggle',
                        classes: 'mobile-menu-btn p-2 rounded-lg hover:bg-gray-100',
                        events: {'click': (event) => _toggleSidebar()},
                        [RawText('<svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"/></svg>')],
                      ),
                      div(classes: 'min-w-0', [
                        h2(id: 'page-title', classes: 'text-lg md:text-xl font-bold text-gray-800 truncate', [.text(component.pageTitle)]),
                        p(id: 'page-subtitle', classes: 'text-xs md:text-sm text-gray-500 truncate hidden sm:block', [.text(component.pageSubtitle)]),
                      ]),
                    ]),
                    div(classes: 'flex items-center space-x-2 md:space-x-4', [
                      div(classes: 'hidden md:flex items-center space-x-2 px-2 md:px-3 py-1 md:py-2 bg-yellow-50 rounded-lg', [
                        RawText('<svg class="w-4 h-4 md:w-5 md:h-5 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z"/></svg>'),
                        span(classes: 'text-xs md:text-sm font-medium text-yellow-900', [.text(_voltage != null ? '${_voltage!.toStringAsFixed(1)}V' : '-')]),
                      ]),
                      div(classes: 'flex items-center space-x-1 md:space-x-2 px-2 md:px-3 py-1 md:py-2 bg-green-50 rounded-lg', [
                        div(classes: 'w-2 h-2 bg-green-500 rounded-full status-pulse', []),
                        span(classes: 'text-xs md:text-sm font-medium text-green-900 hidden sm:inline', [.text('Connected')]),
                      ]),
                    ]),
                  ],
                ),
              ],
            ),
            main_(
              classes: 'flex-1 overflow-y-auto bg-gray-50 p-3 sm:p-4 md:p-6',
              [component.child],
            ),
          ],
        ),
      ],
    );
  }
}
