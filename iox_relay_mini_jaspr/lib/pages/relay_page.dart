import 'package:intl/intl.dart';
import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/components/back_button.dart';
import 'package:iox_relay_mini_jaspr/components/day_picker.dart';
import 'package:iox_relay_mini_jaspr/components/delete_dialog.dart';
import 'package:iox_relay_mini_jaspr/components/toast.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:iox_relay_mini_jaspr/utils/event_helpers.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class RelayPage extends StatefulComponent {
  const RelayPage({required this.relayNumber, super.key});
  final int relayNumber;
  @override
  State<RelayPage> createState() => _RelayPageState();
}

class _RelayPageState extends State<RelayPage> with EventHelpers {
  Relay? relay;
  bool _isLoading = true;

  bool _isDeleteVisible = false;
  bool _showToast = false;
  String _toastMessage = '';
  RelayRule? _ruleToDelete;
  late RelayState defualtRelayState;
  late bool redIsEnergized;

  @override
  void initState() {
    super.initState();
    _loadRelay();
  }

  Future<void> _loadRelay() async {
    final loadedRelay = await podClient.relays.getRelayByNumber(component.relayNumber);
    loadedRelay!.rules = loadedRelay.rules ?? [];
    if (mounted) {
      setState(() {
        relay = loadedRelay;
        defualtRelayState = loadedRelay.defaultRelayState;
        redIsEnergized = loadedRelay.redIsEnergized;
        _isLoading = false;
      });
    }
  }

  @override
  Component build(BuildContext context) {
    if (_isLoading || relay == null) {
      return div([.text('Loading...')]);
    }
    return div(classes: 'space-y-6', [
      div(classes: "flex items-center space-x-4", [
        BackButton(),
        h2(classes: 'text-2xl font-bold text-gray-800', [.text(relay!.name)]),
        if (relay!.rules != null && relay!.rules!.isNotEmpty)
          span(classes: 'px-3 py-1 bg-purple-100 text-purple-800 text-sm font-medium rounded-full', [
            .text('${relay!.rules!.length} ${relay!.rules!.length == 1 ? "Rule" : "Rules"} Configured'),
          ]),
      ]),

      // Basic Settings Card
      div(classes: 'bg-white rounded-lg shadow-md p-6', [
        h3(classes: 'text-lg font-semibold text-gray-800 mb-4', [.text('Basic Settings')]),
        div(classes: 'space-y-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', htmlFor: "relayNameField", [.text("Relay Name")]),
            input<String>(id: "relayNameField", classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: relay!.name, onInput: (value) => setState(() => relay!.name = value), attributes: {'placeholder': 'Enter relay name'}),
          ]),
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', htmlFor: 'defaultState', [.text('Equipment Connected Is')]),
            select(id: 'defaultState', classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', onInput: (values) {
              final value = values.isNotEmpty ? values.first : '';
              if (value.isNotEmpty) {
                setState(() {
                  defualtRelayState = RelayState.values[int.parse(value)];
                  if (defualtRelayState == RelayState.deEnergized) {
                    redIsEnergized = true;
                    relay!.onText = 'On';
                    relay!.offText = 'Off';
                  } else {
                    redIsEnergized = false;
                    relay!.onText = 'Off';
                    relay!.offText = 'On';
                  }
                });
              }
            }, [
              option(selected: defualtRelayState == RelayState.deEnergized, value: RelayState.deEnergized.index.toString(), [.text("Normally Closed")]),
              option(selected: defualtRelayState == RelayState.energized, value: RelayState.energized.index.toString(), [.text("Normally Open")]),
            ]),
          ]),
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', htmlFor: 'redIsOn', [.text('Active State Color')]),
            select(id: 'redIsOn', classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', onInput: (values) {
              final value = values.isNotEmpty ? values.first : '';
              if (value.isNotEmpty) setState(() => redIsEnergized = value == "red");
            }, [
              option(selected: !redIsEnergized, value: "green", [.text("Green")]),
              option(selected: redIsEnergized, value: "red", [.text("Red")]),
            ]),
          ]),
          div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
            div([
              label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Active Text')]),
              input<String>(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', type: InputType.text, value: relay!.onText, attributes: {'placeholder': 'e.g., On, Start, Open'}, onInput: (value) => setState(() => relay!.onText = value)),
            ]),
            div([
              label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Inactive Text')]),
              input<String>(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', type: InputType.text, value: relay!.offText, attributes: {'placeholder': 'e.g., Off, Stop, Close'}, onInput: (value) => setState(() => relay!.offText = value)),
            ]),
          ]),
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Cycle Duration (seconds)')]),
            input<num?>(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', type: InputType.number, value: relay!.cycleDurationSec.toString(), onChange: (value) { if (value != null) relay!.cycleDurationSec = value.toInt(); }),
          ]),
        ]),
      ]),

      // Display Options Card
      div(classes: 'bg-white rounded-lg shadow-md p-6', [
        h3(classes: 'text-lg font-semibold text-gray-800 mb-4', [.text('Display Options')]),
        div(classes: 'space-y-3', [
          label(classes: 'flex items-center space-x-3', [
            input<bool?>(id: 'showOnHomeScreen', type: InputType.checkbox, classes: 'w-4 h-4 text-blue-600 border-gray-300 rounded focus:ring-blue-500', checked: relay!.showOnHomeScreen, onChange: (value) => setState(() => relay!.showOnHomeScreen = value ?? false)),
            span(classes: 'text-sm font-medium text-gray-700', [.text('Show Relay on Dashboard')]),
          ]),
          label(classes: 'flex items-center space-x-3', [
            input<bool?>(id: 'showCycle', type: InputType.checkbox, classes: 'w-4 h-4 text-blue-600 border-gray-300 rounded focus:ring-blue-500', checked: relay!.showCycleOption, onChange: (value) => setState(() => relay!.showCycleOption = value ?? false)),
            span(classes: 'text-sm font-medium text-gray-700', [.text('Show Cycle Button')]),
          ]),
          if (relay!.showCycleOption)
            div(classes: 'ml-7', [
              label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Cycle Button Label')]),
              input<String>(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', type: InputType.text, value: relay!.cycleButtonLabel ?? 'Cycle Relay', attributes: {'placeholder': 'e.g., Cycle Relay, Restart'}, onInput: (value) => setState(() => relay!.cycleButtonLabel = value)),
            ]),
          label(classes: 'flex items-center space-x-3', [
            input<bool?>(id: "showOnOffOption", type: InputType.checkbox, classes: 'w-4 h-4 text-blue-600 border-gray-300 rounded focus:ring-blue-500', checked: relay!.showOnOffOption, onChange: (value) => setState(() => relay!.showOnOffOption = value ?? false)),
            span(classes: 'text-sm font-medium text-gray-700', [.text('Show On/Off Buttons')]),
          ]),
          if (relay!.showOnOffOption)
            div(classes: 'ml-7 grid grid-cols-1 md:grid-cols-2 gap-4', [
              div([
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Turn On Button Label')]),
                input<String>(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', type: InputType.text, value: relay!.turnOnButtonLabel ?? 'Turn Equipment On', onInput: (value) => setState(() => relay!.turnOnButtonLabel = value)),
              ]),
              div([
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Turn Off Button Label')]),
                input<String>(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', type: InputType.text, value: relay!.turnOffButtonLabel ?? 'Turn Equipment Off', onInput: (value) => setState(() => relay!.turnOffButtonLabel = value)),
              ]),
            ]),
        ]),
      ]),

      // Save Button
      div(classes: 'flex justify-end', [
        button(classes: 'px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition', onClick: () => _saveRelay(), [.text("Save Settings")]),
      ]),

      // Rules Section
      div(classes: 'bg-white rounded-lg shadow-md p-6', [
        div(classes: 'flex items-center justify-between mb-6', [
          h3(classes: 'text-lg font-semibold text-gray-800', [.text('Automation Rules')]),
          button(classes: 'px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-lg transition', onClick: () => _addNewRule(), [.text('Add Rule')]),
        ]),
        div(classes: 'space-y-4', [
          for (var rule in relay!.rules ?? []) buildRuleCard(rule),
        ]),
      ]),
      if (_showToast) Toast(message: _toastMessage, onClose: () => setState(() => _showToast = false)),
      if (_isDeleteVisible)
        DeleteDialog(
          rule: _ruleToDelete!,
          onDelete: () async {
            podClient.relayRules.deleteRelayRule(_ruleToDelete!.id!);
            setState(() {
              relay!.rules = List.from(relay!.rules!);
              relay!.rules!.remove(_ruleToDelete);
              _isDeleteVisible = false;
              _ruleToDelete = null;
            });
          },
          onCancel: () => setState(() { _isDeleteVisible = false; _ruleToDelete = null; }),
        ),
    ]);
  }

  Component buildRuleCard(RelayRule rule) {
    return div(classes: 'bg-gray-50 border border-gray-200 rounded-lg p-4', [
      div(classes: 'space-y-4', [
        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', htmlFor: "relayAction", [.text("Action")]),
            select(id: "relayAction", classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', onInput: (values) {
              final value = values.isNotEmpty ? values.first : '';
              if (value.isNotEmpty) setState(() => rule.action = RelayAction.fromJson(value));
            }, [
              option(value: RelayAction.cycle.toJson().toString(), selected: rule.action.toJson() == RelayAction.cycle.toJson(), [.text('Cycle Relay')]),
              option(value: RelayAction.energize.toJson().toString(), selected: rule.action.toJson() == RelayAction.energize.toJson(), [.text('Energize')]),
              option(value: RelayAction.deEnergize.toJson().toString(), selected: rule.action.toJson() == RelayAction.deEnergize.toJson(), [.text('De-Energize')]),
            ]),
          ]),
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', htmlFor: "relayTrigger", [.text("Trigger")]),
            select(classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', onInput: (values) {
              final value = values.isNotEmpty ? values.first : '';
              if (value.isNotEmpty) setState(() => rule.trigger = RelayTrigger.fromJson(value));
            }, [
              option(value: RelayTrigger.ping.toJson().toString(), selected: rule.trigger.toJson() == RelayTrigger.ping.toJson(), [.text('If Ping Fails On Ping Address')]),
              option(value: RelayTrigger.daily.toJson().toString(), selected: rule.trigger.toJson() == RelayTrigger.daily.toJson(), [.text('On Daily Schedule')]),
            ]),
          ]),
        ]),
        if (rule.trigger == RelayTrigger.daily) ..._getDailyView(rule),
        if (rule.trigger == RelayTrigger.ping) ..._getPingView(rule),
        div(classes: 'flex justify-end space-x-2 pt-4 border-t border-gray-200', [
          button(classes: 'px-4 py-2 bg-red-600 hover:bg-red-700 text-white text-sm font-medium rounded-lg transition', events: {'click': (_) => setState(() { _ruleToDelete = rule; _isDeleteVisible = true; })}, [.text('Delete')]),
          button(classes: 'px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-lg transition', events: {'click': (_) => _save(rule)}, [.text('Save Rule')]),
        ]),
      ]),
    ]);
  }

  void _save(RelayRule rule) async {
    if (rule.id == null) {
      var index = relay!.rules!.indexOf(rule);
      rule = (await podClient.relayRules.addRelayRule(rule));
      setState(() { relay!.rules![index] = rule; });
    } else {
      await podClient.relayRules.updateRelayRule(rule);
    }
    if (!mounted) return;
    setState(() { _showToast = true; _toastMessage = "Rule ${rule.action} ${rule.trigger} saved"; });
  }

  Future<void> _saveRelay() async {
    relay!.defaultRelayState = defualtRelayState;
    relay!.redIsEnergized = redIsEnergized;
    await podClient.relays.updateRelay(relay!);
    setState(() { _showToast = true; _toastMessage = "Saved ${relay!.name}"; });
  }

  void _addNewRule() {
    setState(() {
      relay!.rules!.add(RelayRule(relayId: relay!.id!, action: RelayAction.cycle, trigger: RelayTrigger.ping, pingInequality: PingInequality.single, pingFrequency: 30, pingFailuresBeforeAction: 10, pingWaitAfterActionSeconds: 0, retryCount: 0));
    });
  }

  List<Component> _getDailyView(RelayRule rule) {
    rule.days ??= {};
    return [
      div(classes: 'space-y-4', [
        div([
          label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Days')]),
          DayPicker(selectedDays: rule.days!, onSelectionChanged: (days) => setState(() => rule.days = days)),
        ]),
        div([
          label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Time')]),
          input<String>(type: InputType.time, classes: 'px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: DateFormat("HH:mm").format(DateTime(0, 0, 0, rule.hour, rule.minute)).toString(), onChange: (value) {
            if (value.isNotEmpty) {
              setState(() {
                rule.hour = int.parse(value.substring(0, 2));
                rule.minute = int.parse(value.substring(3, 5));
              });
            }
          }),
        ]),
      ]),
    ];
  }

  List<Component> _getPingView(RelayRule rule) {
    return [
      div(classes: 'space-y-4', [
        div([
          label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Ping Addresses')]),
          div(classes: 'space-y-2', [
            input<String>(type: InputType.text, classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: rule.pingAddress1, attributes: {'placeholder': 'IP or hostname'}, onInput: (value) => rule.pingAddress1 = value),
            div(classes: 'flex items-center gap-2', [
              select(classes: 'px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', onInput: (values) {
                final value = values.isNotEmpty ? values.first : '';
                if (value.isNotEmpty) {
                  setState(() {
                    rule.pingInequality = PingInequality.fromJson(value);
                    if (rule.pingInequality == PingInequality.single) rule.pingAddress2 = '';
                  });
                }
              }, [
                option(value: PingInequality.single.toJson().toString(), selected: rule.pingInequality == PingInequality.single, [.text('Single')]),
                option(value: PingInequality.and.toJson().toString(), selected: rule.pingInequality == PingInequality.and, [.text('Either Address')]),
                option(value: PingInequality.or.toJson().toString(), selected: rule.pingInequality == PingInequality.or, [.text('Both Addresses')]),
              ]),
            ]),
            if (rule.pingInequality != PingInequality.single)
              input<String>(type: InputType.text, classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: rule.pingAddress2, attributes: {'placeholder': 'Second address'}, onInput: (value) => rule.pingAddress2 = value),
          ]),
        ]),
        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Retry Times')]),
            input<num?>(type: InputType.number, classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: rule.pingFailuresBeforeAction.toString(), onChange: (value) { if (value != null) setState(() => rule.pingFailuresBeforeAction = value.toInt()); }),
          ]),
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Ping Frequency (seconds)')]),
            input<num?>(type: InputType.number, classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: rule.pingFrequency.toString(), onChange: (value) { if (value != null) setState(() => rule.pingFrequency = value.toInt()); }),
          ]),
        ]),
        div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Wait After Action (seconds)')]),
            input<num?>(type: InputType.number, classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: rule.pingWaitAfterActionSeconds.toString(), onChange: (value) { if (value != null) setState(() => rule.pingWaitAfterActionSeconds = value.toInt()); }),
          ]),
          div([
            label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Stop After (failures)')]),
            input<num?>(type: InputType.number, classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500', value: rule.retryCount.toString(), onChange: (value) { if (value != null) setState(() => rule.retryCount = value.toInt()); }),
          ]),
        ]),
      ]),
    ];
  }
}
