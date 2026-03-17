import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

class SidebarNavigation extends StatefulComponent {
  final bool isOpen;
  final VoidCallback? onClose;

  const SidebarNavigation({this.isOpen = false, this.onClose, super.key});

  @override
  State<SidebarNavigation> createState() => _SidebarNavigationState();
}

class _SidebarNavigationState extends State<SidebarNavigation> {
  String _currentPath = '/';

  void _navigateTo(String path) {
    setState(() => _currentPath = path);
    Router.of(context).push(path);
    if (component.onClose != null && component.isOpen) {
      component.onClose!();
    }
  }

  bool _isActive(String path) {
    if (path == '/' && _currentPath == '/') return true;
    if (path != '/' && _currentPath.startsWith(path)) return true;
    return false;
  }

  @override
  Component build(BuildContext context) {
    final sidebarClasses = component.isOpen ? 'sidebar-nav sidebar-open' : 'sidebar-nav sidebar-closed';

    return aside(id: 'sidebar', classes: sidebarClasses, [
      div(classes: 'p-6 border-b border-industrial-700', [
        div(classes: 'flex items-center justify-between', [
          div(classes: 'flex items-center space-x-3', [
            div(classes: 'w-10 h-10 bg-blue-500 rounded-lg flex items-center justify-center', [
              RawText('<svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z"/></svg>'),
            ]),
            div([
              h1(classes: 'text-lg font-bold', [.text('IOX Relay Mini')]),
              p(classes: 'text-xs text-industrial-400', [.text('Control System')]),
            ]),
          ]),
          button(
            classes: 'mobile-close-btn p-2 hover:bg-industrial-800 rounded-lg',
            events: {'click': (event) { if (component.onClose != null) component.onClose!(); }},
            [RawText('<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>')],
          ),
        ]),
      ]),

      nav(classes: 'flex-1 overflow-y-auto py-4', [
        a(key: const ValueKey('nav-dashboard'), href: '#', classes: 'sidebar-link ${_isActive('/') ? 'active' : ''}', events: {'click': (e) => _navigateTo('/')}, [
          _navIcon('M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6'),
          .text('Dashboard'),
        ]),

        div(classes: 'px-6 py-2 mt-4 sidebar-category', [
          p(classes: 'text-xs font-semibold text-industrial-400 uppercase tracking-wider', [.text('I/O Control')]),
        ]),
        a(key: const ValueKey('nav-relays'), href: '#', classes: 'sidebar-link', events: {'click': (e) => _navigateTo('/')}, [
          _navIcon('M13 10V3L4 14h7v7l9-11h-7z'),
          .text('Relays'),
        ]),

        div(key: const ValueKey('nav-section-network'), classes: 'px-6 py-2 mt-4 sidebar-category', [
          p(classes: 'text-xs font-semibold text-industrial-400 uppercase tracking-wider', [.text('Network')]),
        ]),
        a(key: const ValueKey('nav-ping-watch'), href: '#', classes: 'sidebar-link ${_isActive('/pingWatch') ? 'active' : ''}', events: {'click': (e) => _navigateTo('/pingWatch')}, [
          _navIcon('M8.111 16.404a5.5 5.5 0 017.778 0M12 20h.01m-7.08-7.071c3.904-3.905 10.236-3.905 14.141 0M1.394 9.393c5.857-5.857 15.355-5.857 21.213 0'),
          .text('Ping Watch'),
        ]),
        a(key: const ValueKey('nav-port-forwarding'), href: '#', classes: 'sidebar-link ${_isActive('/port-forwarding') ? 'active' : ''}', events: {'click': (e) => _navigateTo('/port-forwarding')}, [
          _navIcon('M8 7h12m0 0l-4-4m4 4l-4 4m0 6H4m0 0l4 4m-4-4l4-4'),
          .text('Port Forwarding'),
        ]),

        div(classes: 'px-6 py-2 mt-4 sidebar-category', [
          p(classes: 'text-xs font-semibold text-industrial-400 uppercase tracking-wider', [.text('System')]),
        ]),
        a(key: const ValueKey('nav-event-history'), href: '#', classes: 'sidebar-link ${_isActive('/event-history') ? 'active' : ''}', events: {'click': (e) => _navigateTo('/event-history')}, [
          _navIcon('M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z'),
          .text('Event History'),
        ]),
        a(key: const ValueKey('nav-voltage-trend'), href: '#', classes: 'sidebar-link ${_isActive('/voltage-trend') ? 'active' : ''}', events: {'click': (e) => _navigateTo('/voltage-trend')}, [
          _navIcon('M13 7h8m0 0v8m0-8l-8 8-4-4-6 6'),
          .text('Voltage Trend'),
        ]),
        a(key: const ValueKey('nav-settings'), href: '#', classes: 'sidebar-link ${_isActive('/settings') ? 'active' : ''}', events: {'click': (e) => _navigateTo('/settings')}, [
          _navIcon('M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065zM15 12a3 3 0 11-6 0 3 3 0 016 0z'),
          .text('Settings'),
        ]),
      ]),

      div(classes: 'p-4 border-t border-industrial-700', [
        div(classes: 'flex items-center justify-between', [
          div(classes: 'flex items-center space-x-3', [
            div(classes: 'w-10 h-10 bg-industrial-700 rounded-full flex items-center justify-center', [
              RawText('<svg class="w-6 h-6 text-industrial-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/></svg>'),
            ]),
            div(classes: 'text-sm', [
              p(classes: 'font-medium', [.text('Admin User')]),
              p(classes: 'text-xs text-industrial-400', [.text('System Administrator')]),
            ]),
          ]),
          button(
            classes: 'p-2 hover:bg-industrial-800 rounded-lg transition',
            attributes: {'title': 'Logout'},
            events: {'click': (event) async {
              await sessionManager.signOutDevice();
              Router.of(context).replace('/login');
            }},
            [RawText('<svg class="w-5 h-5 text-industrial-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/></svg>')],
          ),
        ]),
      ]),
    ]);
  }

  Component _navIcon(String pathD) {
    return RawText('<svg class="w-5 h-5 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="$pathD"/></svg>');
  }
}
