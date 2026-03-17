import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:web/web.dart' as html;

@JS('Chart')
extension type ChartJS._(JSObject _) implements JSObject {
  external factory ChartJS(JSObject ctx, JSObject config);
  external void destroy();
}

class VoltageTrendPage extends StatefulComponent {
  const VoltageTrendPage({super.key});

  @override
  State<VoltageTrendPage> createState() => _VoltageTrendPageState();
}

class _VoltageTrendPageState extends State<VoltageTrendPage> {
  List<VoltageReading>? _readings;
  bool _isLoading = true;
  String? _error;
  ChartJS? _chart;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final readings = await podClient.voltageHistory.getVoltageReadings();
      setState(() {
        _readings = readings;
        _isLoading = false;
      });
      Future.microtask(() => _renderChart());
    } catch (e) {
      setState(() {
        _error = 'Failed to load voltage readings: $e';
        _isLoading = false;
      });
    }
  }

  void _renderChart() {
    final readings = _readings;
    if (readings == null || readings.isEmpty) return;

    // Destroy previous chart instance
    _chart?.destroy();

    final canvas = html.document.getElementById('voltageChart');
    if (canvas == null) return;

    final ctx =
        (canvas as html.HTMLCanvasElement).getContext('2d')! as JSObject;

    final labels = readings
        .map((r) => r.timestamp.toIso8601String().toJS)
        .toList()
        .toJS;
    final data =
        readings.map((r) => r.voltage.toJS).toList().toJS;

    final config = {
      'type': 'line'.toJS,
      'data': {
        'labels': labels,
        'datasets': [
          {
            'label': 'Bus Voltage (V)'.toJS,
            'data': data,
            'borderColor': 'rgb(59, 130, 246)'.toJS,
            'backgroundColor': 'rgba(59, 130, 246, 0.1)'.toJS,
            'fill': true.toJS,
            'pointRadius': 0.toJS,
            'borderWidth': 2.toJS,
            'tension': 0.1.toJS,
          }.jsify(),
        ].toJS,
      }.jsify(),
      'options': {
        'responsive': true.toJS,
        'maintainAspectRatio': false.toJS,
        'scales': {
          'x': {
            'type': 'category'.toJS,
            'ticks': {
              'maxTicksLimit': 12.toJS,
              'maxRotation': 45.toJS,
              'callback': null,
            }.jsify(),
          }.jsify(),
          'y': {
            'beginAtZero': false.toJS,
            'title': {
              'display': true.toJS,
              'text': 'Voltage (V)'.toJS,
            }.jsify(),
          }.jsify(),
        }.jsify(),
        'plugins': {
          'legend': {
            'display': true.toJS,
            'position': 'top'.toJS,
          }.jsify(),
          'tooltip': {
            'mode': 'index'.toJS,
            'intersect': false.toJS,
          }.jsify(),
        }.jsify(),
      }.jsify(),
    }.jsify() as JSObject;

    // Replace the x-axis tick callback with a JS function that formats labels
    final xTicks = ((config['options'] as JSObject)['scales'] as JSObject)['x']
        as JSObject;
    final ticksObj = xTicks['ticks'] as JSObject;
    ticksObj['callback'] = ((JSAny value, JSAny index, JSAny ticks) {
      final idx = (index as JSNumber).toDartInt;
      if (idx < readings.length) {
        final ts = readings[idx].timestamp;
        return '${ts.month}/${ts.day} ${ts.hour.toString().padLeft(2, '0')}:${ts.minute.toString().padLeft(2, '0')}'
            .toJS;
      }
      return value;
    }).toJS;

    _chart = ChartJS(ctx, config);
  }

  Future<void> _exportCsv() async {
    try {
      final csv = await podClient.voltageHistory.exportVoltageReadingsCsv();
      final blob = html.Blob([csv.toJS].toJS, html.BlobPropertyBag(type: 'text/csv'));
      final url = html.URL.createObjectURL(blob);
      final anchor = html.document.createElement('a') as html.HTMLAnchorElement;
      anchor.href = url;
      anchor.download = 'voltage_readings.csv';
      anchor.click();
      html.URL.revokeObjectURL(url);
    } catch (e) {
      setState(() => _error = 'Failed to export CSV: $e');
    }
  }

  String _formatTimestamp(DateTime ts) {
    return '${ts.year}-${ts.month.toString().padLeft(2, '0')}-${ts.day.toString().padLeft(2, '0')} '
        '${ts.hour.toString().padLeft(2, '0')}:${ts.minute.toString().padLeft(2, '0')}';
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'p-6', [
      // Header with buttons
      div(classes: 'mb-6', [
        div(classes: 'flex justify-between items-center mb-4', [
          div([
            h2(classes: 'text-2xl font-bold text-gray-800', [
              .text('Voltage Trend'),
            ]),
            p(classes: 'text-sm text-gray-600', [
              .text('Bus voltage recorded every 15 minutes (90-day retention)'),
            ]),
          ]),
          div(classes: 'flex gap-2', [
            button(
              classes:
                  'px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700 flex items-center gap-2',
              onClick: _loadData,
              [
                RawText(
                    '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/></svg>'),
                .text('Refresh'),
              ],
            ),
            button(
              classes:
                  'px-4 py-2 bg-green-600 text-white rounded hover:bg-green-700 flex items-center gap-2',
              onClick: _exportCsv,
              [
                RawText(
                    '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"/></svg>'),
                .text('Export CSV'),
              ],
            ),
          ]),
        ]),
      ]),

      // Error message
      if (_error != null)
        div(
            classes:
                'bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-4',
            [.text(_error!)]),

      // Loading state
      if (_isLoading)
        div(classes: 'flex justify-center items-center h-64', [
          div(
              classes:
                  'animate-spin rounded-full h-16 w-16 border-b-2 border-blue-600',
              []),
        ])
      else if (_readings == null || _readings!.isEmpty)
        div(
            classes:
                'bg-white rounded-lg shadow-md p-8 text-center text-gray-500',
            [
              RawText(
                  '<svg class="w-16 h-16 mx-auto mb-4 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/></svg>'),
              p(classes: 'text-lg', [.text('No voltage data yet')]),
              p(classes: 'text-sm', [
                .text(
                    'Readings are recorded every 15 minutes. Check back soon.')
              ]),
            ])
      else ...[
        // Chart container
        div(classes: 'bg-white rounded-lg shadow-md p-4 mb-6', [
          RawText('<div style="height:400px;position:relative"><canvas id="voltageChart"></canvas></div>'),
        ]),

        // Summary stats
        div(classes: 'grid grid-cols-1 md:grid-cols-4 gap-4 mb-6', [
          _statCard(
              'Total Readings', '${_readings!.length}', 'text-blue-600'),
          _statCard(
              'Latest Voltage',
              '${_readings!.last.voltage.toStringAsFixed(2)} V',
              'text-green-600'),
          _statCard(
              'Min Voltage',
              '${_readings!.map((r) => r.voltage).reduce((a, b) => a < b ? a : b).toStringAsFixed(2)} V',
              'text-yellow-600'),
          _statCard(
              'Max Voltage',
              '${_readings!.map((r) => r.voltage).reduce((a, b) => a > b ? a : b).toStringAsFixed(2)} V',
              'text-red-600'),
        ]),

        // Recent readings table
        div(classes: 'bg-white rounded-lg shadow-md overflow-hidden', [
          div(
              classes:
                  'px-4 py-3 bg-gray-50 border-b text-sm font-medium text-gray-700',
              [.text('Recent Readings (last 20)')]),
          div(classes: 'overflow-x-auto', [
            table(classes: 'min-w-full divide-y divide-gray-200', [
              thead(classes: 'bg-gray-50', [
                tr([
                  th(
                      classes:
                          'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider',
                      [.text('Timestamp')]),
                  th(
                      classes:
                          'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider',
                      [.text('Voltage')]),
                ]),
              ]),
              tbody(classes: 'bg-white divide-y divide-gray-200', [
                for (final reading in _readings!.reversed.take(20))
                  tr(classes: 'hover:bg-gray-50', [
                    td(
                        classes:
                            'px-4 py-3 whitespace-nowrap text-sm text-gray-600 font-mono',
                        [.text(_formatTimestamp(reading.timestamp))]),
                    td(
                        classes:
                            'px-4 py-3 whitespace-nowrap text-sm font-medium',
                        [
                          .text(
                              '${reading.voltage.toStringAsFixed(2)} V')
                        ]),
                  ]),
              ]),
            ]),
          ]),
        ]),
      ],
    ]);
  }

  Component _statCard(String label, String value, String valueColor) {
    return div(classes: 'bg-white rounded-lg shadow-md p-4', [
      p(classes: 'text-sm text-gray-500 mb-1', [.text(label)]),
      p(classes: 'text-2xl font-bold $valueColor', [.text(value)]),
    ]);
  }
}
