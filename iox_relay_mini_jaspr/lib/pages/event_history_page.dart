import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class EventHistoryPage extends StatefulComponent {
  const EventHistoryPage({super.key});

  @override
  State<EventHistoryPage> createState() => _EventHistoryPageState();
}

class _EventHistoryPageState extends State<EventHistoryPage> {
  List<Relay>? _relays;
  List<RelayEvent>? _events;
  Set<int> _selectedRelayIds = {};
  bool _isLoading = true;
  String? _error;
  DateTime? _startTime;
  DateTime? _endTime;

  @override
  void initState() {
    super.initState();
    _loadRelays();
  }

  Future<void> _loadRelays() async {
    try {
      final relays = await podClient.relays.getRelays();
      setState(() {
        _relays = relays;
        // Start with nothing selected - shows all events
        _selectedRelayIds = {};
      });
      // Load all events on initial page load
      await _loadEvents();
    } catch (e) {
      setState(() {
        _error = 'Failed to load relays: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      final events = await podClient.relayEvents.getAllRelayEvents(
        relayIds: _selectedRelayIds.isEmpty ? null : _selectedRelayIds.toList(),
        startTime: _startTime,
        endTime: _endTime,
      );
      setState(() {
        _events = events;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load events: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _clearEvents() async {
    try {
      await podClient.relayEvents.clearAllEvents(
        relayIds: _selectedRelayIds.isEmpty ? null : _selectedRelayIds.toList(),
      );
      await _loadEvents();
    } catch (e) {
      setState(() => _error = 'Failed to clear events: $e');
    }
  }

  void _toggleRelay(int relayId) {
    setState(() {
      if (_selectedRelayIds.contains(relayId)) {
        _selectedRelayIds.remove(relayId);
      } else {
        _selectedRelayIds.add(relayId);
      }
    });
    _loadEvents();
  }

  void _selectAll() {
    if (_relays == null) return;
    setState(() {
      _selectedRelayIds = _relays!.map((r) => r.id!).toSet();
    });
    _loadEvents();
  }

  void _selectNone() {
    setState(() {
      _selectedRelayIds = {};
    });
    _loadEvents();
  }

  String _getRelayName(int relayId) {
    final relay = _relays?.firstWhere((r) => r.id == relayId, orElse: () => Relay(
      relayNumber: 0,
      name: 'Unknown',
      gpioPin: 0,
      state: RelayState.deEnergized,
    ));
    if (relay == null) return 'Relay $relayId';
    return relay.name.isNotEmpty ? relay.name : 'Relay ${relay.relayNumber}';
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} '
           '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }

  String _formatDateTimeForInput(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}T${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _getTriggerSourceName(RelayTriggerSource source) {
    switch (source) {
      case RelayTriggerSource.rule:
        return 'Rule';
      case RelayTriggerSource.api:
        return 'API';
    }
  }

  String _getEventReason(RelayEvent event) {
    final parts = <String>[];
    parts.add(_getTriggerSourceName(event.triggerSource));
    if (event.state == RelayState.energized) {
      parts.add('Energized');
    } else {
      parts.add('De-Energized');
    }
    return parts.join(' - ');
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'p-6', [
      // Header
      div(classes: 'mb-6', [
        div(classes: 'flex justify-between items-center mb-4', [
          div([
            h2(classes: 'text-2xl font-bold text-gray-800', [.text('Event History')]),
            p(classes: 'text-sm text-gray-600', [
              .text('View relay state change events'),
            ]),
          ]),
          button(
            classes: 'px-4 py-2 bg-red-600 text-white rounded hover:bg-red-700 flex items-center gap-2',
            onClick: _clearEvents,
            [
              RawText('<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/></svg>'),
              .text('Clear Selected'),
            ],
          ),
        ]),

        // Relay selector
        if (_relays != null)
          div(classes: 'bg-white rounded-lg shadow-md p-4 mb-4', [
            div(classes: 'flex items-center justify-between mb-3', [
              span(classes: 'text-sm font-medium text-gray-700', [.text('Filter by Relay')]),
              div(classes: 'flex gap-2', [
                button(
                  classes: 'text-xs px-2 py-1 bg-blue-100 text-blue-700 rounded hover:bg-blue-200',
                  onClick: _selectAll,
                  [.text('Select All')],
                ),
                button(
                  classes: 'text-xs px-2 py-1 bg-gray-100 text-gray-700 rounded hover:bg-gray-200',
                  onClick: _selectNone,
                  [.text('Select None')],
                ),
              ]),
            ]),
            div(classes: 'flex flex-wrap gap-2', [
              for (final relay in _relays!)
                button(
                  classes: _selectedRelayIds.contains(relay.id)
                      ? 'px-3 py-1 rounded-full text-sm bg-blue-600 text-white'
                      : 'px-3 py-1 rounded-full text-sm bg-gray-200 text-gray-700 hover:bg-gray-300',
                  onClick: () => _toggleRelay(relay.id!),
                  [.text(relay.name.isNotEmpty ? relay.name : 'Relay ${relay.relayNumber}')],
                ),
            ]),
          ]),

        // Date/Time filters
        div(classes: 'bg-white rounded-lg shadow-md p-4 mb-4', [
          div(classes: 'flex items-center justify-between mb-3', [
            span(classes: 'text-sm font-medium text-gray-700', [.text('Filter by Date/Time')]),
            if (_startTime != null || _endTime != null)
              button(
                classes: 'text-xs px-2 py-1 bg-gray-100 text-gray-700 rounded hover:bg-gray-200',
                onClick: () {
                  setState(() {
                    _startTime = null;
                    _endTime = null;
                  });
                  _loadEvents();
                },
                [.text('Clear Dates')],
              ),
          ]),
          div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
            div([
              label(classes: 'block text-sm font-medium text-gray-700 mb-1', [.text('Start Date/Time')]),
              input<String>(
                type: InputType.text,
                classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
                value: _startTime != null ? _formatDateTimeForInput(_startTime!) : '',
                attributes: {'type': 'datetime-local'},
                onChange: (value) {
                  if (value.isNotEmpty) {
                    setState(() => _startTime = DateTime.tryParse(value));
                    _loadEvents();
                  }
                },
              ),
            ]),
            div([
              label(classes: 'block text-sm font-medium text-gray-700 mb-1', [.text('End Date/Time')]),
              input<String>(
                type: InputType.text,
                classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
                value: _endTime != null ? _formatDateTimeForInput(_endTime!) : '',
                attributes: {'type': 'datetime-local'},
                onChange: (value) {
                  if (value.isNotEmpty) {
                    setState(() => _endTime = DateTime.tryParse(value));
                    _loadEvents();
                  }
                },
              ),
            ]),
          ]),
        ]),
      ]),

      // Error message
      if (_error != null)
        div(classes: 'bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-4', [
          .text(_error!),
        ]),

      // Loading state
      if (_isLoading)
        div(classes: 'flex justify-center items-center h-64', [
          div(classes: 'animate-spin rounded-full h-16 w-16 border-b-2 border-blue-600', []),
        ])
      else if (_events == null || _events!.isEmpty)
        div(classes: 'bg-white rounded-lg shadow-md p-8 text-center text-gray-500', [
          RawText('<svg class="w-16 h-16 mx-auto mb-4 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/></svg>'),
          p(classes: 'text-lg', [.text('No events found')]),
          p(classes: 'text-sm', [.text(_selectedRelayIds.isEmpty ? 'No relay events have been recorded yet' : 'No events for selected relays')]),
        ])
      else
        // Events table
        div(classes: 'bg-white rounded-lg shadow-md overflow-hidden', [
          div(classes: 'overflow-x-auto', [
            table(classes: 'min-w-full divide-y divide-gray-200', [
              thead(classes: 'bg-gray-50', [
                tr([
                  th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider', [.text('Timestamp')]),
                  th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider', [.text('Relay')]),
                  th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider', [.text('State')]),
                  th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider', [.text('Trigger')]),
                  th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider', [.text('Reason')]),
                ]),
              ]),
              tbody(classes: 'bg-white divide-y divide-gray-200', [
                for (final event in _events!)
                  tr(classes: 'hover:bg-gray-50', [
                    td(classes: 'px-4 py-3 whitespace-nowrap text-sm text-gray-600 font-mono', [
                      .text(_formatTimestamp(event.timestamp)),
                    ]),
                    td(classes: 'px-4 py-3 whitespace-nowrap text-sm', [
                      .text(_getRelayName(event.relayId)),
                    ]),
                    td(classes: 'px-4 py-3 whitespace-nowrap text-sm', [
                      span(
                        classes: event.state == RelayState.energized
                            ? 'px-2 py-1 rounded-full text-xs bg-green-100 text-green-800'
                            : 'px-2 py-1 rounded-full text-xs bg-gray-100 text-gray-800',
                        [.text(event.state == RelayState.energized ? 'ON' : 'OFF')],
                      ),
                    ]),
                    td(classes: 'px-4 py-3 whitespace-nowrap text-sm text-gray-600', [
                      .text(_getTriggerSourceName(event.triggerSource)),
                    ]),
                    td(classes: 'px-4 py-3 text-sm text-gray-600', [
                      .text(_getEventReason(event)),
                    ]),
                  ]),
              ]),
            ]),
          ]),
          // Event count
          div(classes: 'px-4 py-3 bg-gray-50 border-t text-sm text-gray-500', [
            .text('Showing ${_events!.length} events'),
          ]),
        ]),
    ]);
  }
}
