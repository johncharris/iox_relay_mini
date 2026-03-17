import 'package:intl/intl.dart';
import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/components/relay_contact_diagram.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

class RelayCard extends StatefulComponent {
  const RelayCard(this.relay, this.showHidden);
  final Relay relay;
  final bool showHidden;

  @override
  State<RelayCard> createState() => RelayCardState();
}

class RelayCardState extends State<RelayCard> {
  bool _showReasonDialog = false;
  String _reason = '';
  String _pendingAction = ''; // 'on', 'off', or 'cycle'
  bool _ignoreSettingsClick = false; // Prevents navigation immediately after dialog closes
  bool _actionInProgress = false; // Prevents multiple action buttons from triggering simultaneously

  Relay get relay => component.relay;
  bool get showHidden => component.showHidden;

  void _showReasonDialogForAction(String action) {
    // Prevent multiple simultaneous triggers
    if (_actionInProgress) return;
    _actionInProgress = true;

    setState(() {
      _showReasonDialog = true;
      _pendingAction = action;
      _reason = '';
    });
  }

  Future<void> _executeActionWithoutClosingDialog() async {
    try {
      final reasonText = _reason.isNotEmpty ? _reason : null;

      switch (_pendingAction) {
        case 'cycle':
          await podClient.relays.cycleRelay(relay.id!, reasonText);
          break;
        case 'on':
          await podClient.relays.setRelayEnergizedState(relay.id!, relay.defaultRelayState == RelayState.energized, reasonText);
          break;
        case 'off':
          await podClient.relays.setRelayEnergizedState(relay.id!, relay.defaultRelayState == RelayState.deEnergized, reasonText);
          break;
      }
    } catch (e) {
      print('Relay action failed: $e');
    }
  }

  @override
  Component build(BuildContext context) {
    // Reason dialog
    return Component.fragment([
      if (_showReasonDialog)
        div(
          classes: 'fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50',
          attributes: {'data-relay': '${relay.relayNumber}', 'data-action': _pendingAction},
          events: {'click': (event) {
            // Stop propagation on the overlay to prevent clicks from reaching elements behind
            event.stopPropagation();
            event.preventDefault();
          }},
          [
          div(
            classes: 'bg-white rounded-lg p-6 max-w-md w-full mx-4',
            events: {'click': (event) {
              // Stop propagation on the dialog content
              event.stopPropagation();
            }},
            [
            h3(classes: 'text-lg font-semibold mb-4', [
             .text('Action Reason (Optional)')
            ]),
            p(classes: 'text-sm text-gray-600 mb-4', [
             .text('Enter a reason for this relay action. This will be included in the notification email.')
            ]),
            textarea(
              [.text(_reason)],
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 mb-4',
              attributes: {'placeholder': 'e.g., Maintenance required, Testing system, Scheduled restart...'},
              rows: 3,
              onInput: (value) => setState(() => _reason = value),
            ),
            div(classes: 'flex justify-end space-x-2', [
              button(
                key: Key('cancel-btn-${relay.relayNumber}'),
                classes: 'px-4 py-2 text-gray-600 hover:text-gray-800',
                attributes: {'type': 'button'},
                events: {'click': (event) {
                  event.stopPropagation();
                  event.preventDefault();
                  _actionInProgress = false; // Reset the lock
                  setState(() {
                    _showReasonDialog = false;
                    _reason = '';
                  });
                }},
                [.text('Cancel')],
              ),
              button(
                key: Key('confirm-btn-${relay.relayNumber}'),
                classes: 'px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700',
                attributes: {'type': 'button'},
                events: {'click': (event) {
                  event.stopPropagation();
                  event.preventDefault();
                  // Set flag to prevent settings gear click during dialog close transition
                  _ignoreSettingsClick = true;
                  // Reset the action lock
                  _actionInProgress = false;
                  // Close the dialog synchronously first, then execute the action
                  setState(() => _showReasonDialog = false);
                  // Execute the action after state update
                  _executeActionWithoutClosingDialog();
                  // Reset the flag after a brief delay
                  Future.delayed(Duration(milliseconds: 100), () {
                    _ignoreSettingsClick = false;
                  });
                }},
                [.text(_pendingAction == 'cycle'
                          ? (relay.cycleButtonLabel ?? 'Cycle Relay')
                          : _pendingAction == 'on'
                              ? (relay.turnOnButtonLabel ?? 'Turn Equipment On')
                              : (relay.turnOffButtonLabel ?? 'Turn Equipment Off'))],
              ),
            ]),
          ]),
        ]),


      div(
          classes:
              'bg-white rounded-lg shadow-md overflow-hidden ${relay.showOnHomeScreen || showHidden ? 'block' : 'hidden'} ${_showReasonDialog ? 'pointer-events-none' : ''}',
          [
            // Header with status color
            // De-energized is always grey; energized uses red or green based on redIsEnergized
            div(
              classes:
                  'bg-gradient-to-r p-4 ${relay.state == RelayState.deEnergized ? 'from-gray-500 to-gray-600' : (relay.redIsEnergized ? 'from-red-500 to-red-600' : 'from-green-500 to-green-600')}',
              [
                div(classes: 'flex items-center justify-between text-white', [
                  div([
                    p(classes: 'text-lg font-bold mt-1', [.text(relay.name)]),
                    p(classes: 'text-sm font-medium opacity-90', [
                     .text('Configured ${relay.defaultRelayState == RelayState.deEnergized ? 'Normally Closed': 'Normally Open'}')
                    ]),
                  ]),
                  button(
                    key: Key('settings-btn-${relay.relayNumber}'),
                    classes:
                        'w-10 h-10 bg-white bg-opacity-20 hover:bg-opacity-30 rounded-full flex items-center justify-center transition',
                    attributes: {'title': 'Relay Settings', 'type': 'button'},
                    events: {'click': (event) {
                        event.stopPropagation();
                        event.preventDefault();
                        // Ignore click if triggered during dialog close transition
                        if (_ignoreSettingsClick) return;
                        Router.of(context).push('/relay${relay.relayNumber}');
                    }},
                    [
                      RawText('<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/></svg>'),
                    ],
                  ),
                ]),
              ],
            ),

            // Card body
            div(classes: 'p-4', [
              // Relay state diagram and status
              div(classes: 'flex items-center justify-between mb-4', [
                // Relay state diagram - using the new component with larger size
                div(classes: 'flex-shrink-0', [
                  RelayContactDiagram(
                    isEnergized: relay.state == RelayState.energized,
                    width: 92,
                    height: 88,
                  ),
                ]),
                // Status info
                div(classes: 'flex-grow ml-4', [
                  div(classes: 'mb-2', [
                    span(classes: 'text-sm font-medium text-gray-600',
                        [.text('Equipment Status')]),
                  ]),
                  // Status badge: grey when de-energized, red/green when energized based on redIsEnergized
                  span(
                    classes:
                        'px-3 py-1 text-lg rounded-full ${relay.state == RelayState.deEnergized ? 'bg-gray-100 text-gray-800' : (relay.redIsEnergized ? 'bg-red-100 text-red-800' : 'bg-green-100 text-green-800')}',
                    [
                     .text(relay.state == RelayState.deEnergized
                          ? relay.onText
                          : relay.offText)
                    ],
                  ),
                ]),
              ]),

              // Action buttons - use keys to force unique component identities (Jaspr event bug workaround)
              div(classes: 'flex space-x-2 mt-4', [
                if (relay.showOnOffOption)
                  div(classes: 'flex-1', key: Key('toggle-wrapper-${relay.relayNumber}'), [
                    button(
                      key: Key('toggle-btn-${relay.relayNumber}'),
                      classes:
                          'w-full px-4 py-2 text-white text-sm font-medium rounded-lg transition bg-blue-500 hover:bg-blue-600',

                      id: 'relay-${relay.relayNumber}-toggle',
                      attributes: {'type': 'button', 'data-action': 'toggle'},
                      events: {'click': (event) {
                          event.stopPropagation();
                          event.preventDefault();
                          _showReasonDialogForAction(
                            (relay.redIsEnergized && relay.state == RelayState.energized) ||
                            (!relay.redIsEnergized && relay.state == RelayState.deEnergized) ? 'on' : 'off');
                      }},
                      [
                       .text((relay.redIsEnergized && relay.state == RelayState.energized) ||
                             (!relay.redIsEnergized && relay.state == RelayState.deEnergized)
                             ? (relay.turnOnButtonLabel ?? 'Turn Equipment On')
                             : (relay.turnOffButtonLabel ?? 'Turn Equipment Off'))
                      ],
                    ),
                  ]),
                if (relay.showCycleOption)
                  div(classes: '', key: Key('cycle-wrapper-${relay.relayNumber}'), [
                    button(
                      key: Key('cycle-btn-${relay.relayNumber}'),
                      classes:
                          'px-4 py-2 bg-blue-500 hover:bg-blue-600 text-white text-sm font-medium rounded-lg transition',
                      id: 'relay-${relay.relayNumber}-cycle',
                      attributes: {'type': 'button', 'data-action': 'cycle'},
                      events: {'click': (event) {
                          event.stopPropagation();
                          event.preventDefault();
                          _showReasonDialogForAction('cycle');
                      }},
                      [.text(relay.cycleButtonLabel ?? 'Cycle Relay')],
                    ),
                  ]),
              ]),

              // Rules list
              if (relay.rules != null && relay.rules!.isNotEmpty)
                div(classes: 'mt-4 pt-4 border-t border-gray-200', [
                  p(classes: 'text-xs font-semibold text-gray-600 mb-2',
                      [.text('Active Rules')]),
                  ul(classes: 'list-disc ml-5 text-xs text-gray-600 space-y-1', [
                    for (var rule in relay.rules!)
                      li([.text(_getRuleDescirption(rule))])
                  ])
                ])
            ]),
          ]),
    ]);
  }

  String _getRuleDescirption(RelayRule rule) {
    var action = switch (rule.action) {
      RelayAction.cycle => "Cycle ",
      RelayAction.deEnergize => "De-Energize ",
      RelayAction.energize => "Energize ",
    };

    var trigger = "";
    if (rule.trigger == RelayTrigger.ping) {
      trigger = "on failed ping to ${rule.pingAddress1}";
      if (rule.pingInequality == PingInequality.and) {
        trigger += " and ${rule.pingAddress2}.";
      }
      if (rule.pingInequality == PingInequality.or) {
        trigger += " or ${rule.pingAddress2}.";
      }

      trigger +=
          " Retry ${rule.pingFailuresBeforeAction} times, with pings sent every ${rule.pingFrequency} seconds.";
    } else if (rule.trigger == RelayTrigger.daily) {
      trigger +=
          "every ${_getDays(rule)} at ${DateFormat("hh:mm a").format(DateTime(0, 0, 0, rule.hour, rule.minute))}.";
    }

    return action + trigger;
  }

  String _getDays(RelayRule rule) {
    if (rule.days!.length == 7) return "day";

    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    var output = rule.days!.take(days.length - 1).map((d) => days[d]).join(", ");
    if (days.length > 1){
      output += " and ${days[rule.days!.last]}";
    }
    return output;
  }
}
