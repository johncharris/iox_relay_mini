import 'dart:convert';

import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:iox_relay_mini_jaspr/timezones.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:intl/intl.dart';

class DateTimeSettingsView extends StatefulComponent {
  const DateTimeSettingsView({super.key});

  @override
  State createState() => _DateTimeSettingsViewState();
}

class _DateTimeSettingsViewState extends State {
  late Duration offset;
  late TimeInfo timeInfo;
  Timezone? _selectedTimeZone;

  final Stream<int> secondsStream =
      Stream<int>.periodic(const Duration(seconds: 1), (count) => count)
          .asBroadcastStream();

  Future<TimeInfo> _getTimeFuture() async {
    timeInfo = await podClient.time.getSystemTime();
    print(jsonEncode(timeInfo.toJson()));
    offset = DateTime.now().difference(timeInfo.dateTime);
    _selectedTimeZone =
        timezonesMap[timeInfo.timeZone] ?? timezonesMap["Etc/GMT"];
    return timeInfo;
  }

  Future<TimeInfo>? _timeFuture;
  final DateFormat _df = DateFormat.yMd().add_jms();

  @override
  void initState() {
    super.initState();
    _timeFuture = _getTimeFuture();
  }

  @override
  Component build(BuildContext context) {
    return FutureBuilder<TimeInfo>(
      future: _timeFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return div([]);
        }

        return div(classes: 'space-y-6', [
          // Header
          div(classes: 'border-b border-gray-200 pb-4', [
            h3(classes: 'text-lg font-semibold text-gray-800', [
             .text('Date & Time Settings')
            ]),
            p(classes: 'text-sm text-gray-600 mt-1', [
             .text('Configure system time synchronization and time zone settings.')
            ]),
          ]),

          // Info box
          div(classes: 'bg-blue-50 border border-blue-200 rounded-md p-4', [
            p(classes: 'text-sm text-blue-700', [
             .text('Accurate time is essential for event logging, scheduled tasks, and time-based automation rules.')
            ]),
          ]),

          // Current Time Section
          div(classes: 'space-y-4', [
            h4(classes: 'text-md font-semibold text-gray-700', [
             .text('Current Device Time')
            ]),

            div(classes: 'bg-gray-50 border border-gray-300 rounded-md p-4', [
              StreamBuilder<int>(
                stream: secondsStream,
                builder: (context, snapshot) {
                  return div(classes: 'text-2xl font-mono text-gray-900', [
                   .text(_df.format(DateTime.now().add(offset)))
                  ]);
                },
              ),
            ]),

            div(classes: 'bg-yellow-50 border border-yellow-200 rounded-md p-3', [
              p(classes: 'text-sm text-yellow-700', [
               .text('If your device time is incorrect, use the button below to sync with your browser\'s system time.')
              ]),
            ]),

            button(
              classes: 'px-4 py-2 bg-green-600 text-white rounded-md hover:bg-green-700 transition',
              onClick: () => _setToSystemTime(),
              [.text('Sync to Browser Time')],
            ),
          ]),

          // Time Zone Section
          div(classes: 'space-y-4', [
            h4(classes: 'text-md font-semibold text-gray-700', [
             .text('Time Zone Configuration')
            ]),

            label(
              classes: 'block text-sm font-medium text-gray-700 mb-2',
              [.text('Time Zone')],
            ),

            select(
              classes: 'w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500',
              onChange: (value) => setState(
                  () => _selectedTimeZone = timezonesMap[value.first]),
              timezones
                  .map(
                    (tz) => option(
                      value: tz.value,
                      selected: _selectedTimeZone == tz,
                      [.text(tz.name)],
                    ),
                  )
                  .toList(),
            ),

            p(classes: 'text-xs text-gray-500', [
             .text('Select the time zone for your device location. This affects how times are displayed and when scheduled tasks run.')
            ]),

            div(classes: 'flex justify-end pt-4', [
              button(
                classes: 'px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition',
                onClick: () => _setTimeZone(),
                [.text('Save Time Zone')],
              ),
            ]),
          ]),
        ]);
      },
    );
  }

  Future<void> _setToSystemTime() async {
    await podClient.time.setHardwareClock(DateTime.now());
    setState(() {
      _timeFuture = _getTimeFuture();
    });
  }

  Future<void> _setTimeZone() async {
    await podClient.time.setTimeZone(_selectedTimeZone!.value);
    setState(() {
      _timeFuture = _getTimeFuture();
    });
  }
}
