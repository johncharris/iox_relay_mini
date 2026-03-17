import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:iox_relay_mini_jaspr/serverpod_client.dart';
import 'package:iox_relay_mini_jaspr/utils/event_helpers.dart';

class PortForwardingView extends StatefulComponent {
  final String? initialTargetHost;
  final int? initialPort;
  final int? editForwardId;

  const PortForwardingView({
    this.initialTargetHost,
    this.initialPort,
    this.editForwardId,
    super.key,
  });

  @override
  State createState() => _PortForwardingViewState();
}

class _PortForwardingViewState extends State<PortForwardingView> with EventHelpers {
  List<PortForward> _portForwards = [];
  PortForwardServiceStatusDto? _serviceStatus;
  bool _isLoading = true;
  String _errorMessage = '';
  bool _showAddForward = false;

  String _name = '';
  String _externalPortStart = '';
  String _externalPortEnd = '';
  String _internalPortStart = '';
  String _internalPortEnd = '';
  String _targetHost = '';
  PortForwardProtocol _protocol = PortForwardProtocol.tcp;
  String _description = '';
  bool _isPortRange = false;
  int _formKey = 0; // Used to force input re-rendering when values change programmatically
  int? _editingForwardId; // ID of forward being edited

  @override
  void initState() {
    super.initState();
    _loadData();

    // Pre-fill form if initial values provided
    if (component.initialTargetHost != null) {
      _targetHost = component.initialTargetHost!;
    }
    if (component.initialPort != null) {
      _externalPortStart = component.initialPort.toString();
      _internalPortStart = component.initialPort.toString();
      _name = 'Forward ${component.initialPort}';
      _showAddForward = true; // Auto-open the form
    }
    if (component.editForwardId != null) {
      _editingForwardId = component.editForwardId;
      // Load the forward for editing after data is loaded
    }
  }

  void _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final futures = await Future.wait([
        podClient.portForwarding.getPortForwards(),
        podClient.portForwarding.getServiceStatus(),
      ]);

      setState(() {
        _portForwards = futures[0] as List<PortForward>;
        _serviceStatus = futures[1] as PortForwardServiceStatusDto;
        _isLoading = false;
      });

      // If editing, load the forward's data into the form
      if (_editingForwardId != null) {
        final forward = _portForwards.firstWhere(
          (f) => f.id == _editingForwardId,
          orElse: () => throw Exception('Forward not found'),
        );
        _loadForwardForEditing(forward);
      }
    } catch (e, s) {
      setState(() {
        _errorMessage = 'Failed to load port forwards: $e\n$s';
        _isLoading = false;
      });
    }
  }

  void _loadForwardForEditing(PortForward forward) {
    setState(() {
      _name = forward.name;
      _targetHost = forward.targetHost;
      _externalPortStart = forward.externalPortStart.toString();
      _externalPortEnd = forward.externalPortEnd?.toString() ?? '';
      _internalPortStart = forward.internalPortStart.toString();
      _internalPortEnd = forward.internalPortEnd?.toString() ?? '';
      _protocol = forward.protocol;
      _description = forward.description ?? '';
      _isPortRange = forward.externalPortEnd != null;
      _showAddForward = true;
      _formKey++; // Force re-render
    });
  }

  void _editPortForward(PortForward forward) {
    setState(() {
      _editingForwardId = forward.id;
    });
    _loadForwardForEditing(forward);
  }

  void _addPortForward() async {
    print('Create Rule button pressed');
    print('Current values:');
    print('  - Name: "$_name"');
    print('  - External Port Start: "$_externalPortStart"');
    print('  - External Port End: "$_externalPortEnd"');
    print('  - Internal Port Start: "$_internalPortStart"');
    print('  - Internal Port End: "$_internalPortEnd"');
    print('  - Target Host: "$_targetHost"');
    print('  - Protocol: $_protocol');
    print('  - Is Port Range: $_isPortRange');
    print('  - Description: "$_description"');

    if (_name.trim().isEmpty) {
      print('Validation failed: Name is empty');
      return;
    }

    if (_externalPortStart.trim().isEmpty) {
      print('Validation failed: External port start is empty');
      return;
    }

    if (_internalPortStart.trim().isEmpty) {
      print('Validation failed: Internal port start is empty');
      return;
    }

    if (_targetHost.trim().isEmpty) {
      print('Validation failed: Target host is empty');
      return;
    }

    // Validate port ranges if specified
    if (_isPortRange) {
      if (_externalPortEnd.trim().isEmpty || _internalPortEnd.trim().isEmpty) {
        setState(() {
          _errorMessage = 'End ports are required when creating a port range';
        });
        return;
      }

      final extStart = int.parse(_externalPortStart.trim());
      final extEnd = int.parse(_externalPortEnd.trim());
      final intStart = int.parse(_internalPortStart.trim());
      final intEnd = int.parse(_internalPortEnd.trim());

      if (extEnd <= extStart || intEnd <= intStart) {
        setState(() {
          _errorMessage = 'End ports must be greater than start ports';
        });
        return;
      }

      if ((extEnd - extStart) != (intEnd - intStart)) {
        setState(() {
          _errorMessage = 'External and internal port ranges must be the same size';
        });
        return;
      }
    }

    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      var portForward = PortForward(
        name: _name.trim(),
        externalPortStart: int.parse(_externalPortStart.trim()),
        externalPortEnd: _isPortRange && _externalPortEnd.trim().isNotEmpty
            ? int.parse(_externalPortEnd.trim()) : null,
        internalPortStart: int.parse(_internalPortStart.trim()),
        internalPortEnd: _isPortRange && _internalPortEnd.trim().isNotEmpty
            ? int.parse(_internalPortEnd.trim()) : null,
        targetHost: _targetHost.trim(),
        protocol: _protocol,
        description: _description.trim().isEmpty ? null : _description.trim(),
      );

      if (_editingForwardId != null) {
        // Update existing forward
        portForward.id = _editingForwardId;
        await podClient.portForwarding.updatePortForward(portForward);
        print('Server accepted port forward update');
      } else {
        // Create new forward
        await podClient.portForwarding.createPortForward(portForward);
        print('Server accepted port forward');
      }

      _clearForm();
      setState(() {
        _showAddForward = false;
        _editingForwardId = null;
      });

      _loadData();
    } catch (e, stack) {
      print('Error creating port forward: $e');
      print('Stack trace: $stack');
      setState(() {
        _errorMessage = 'Failed to create port forward: $e';
        _isLoading = false;
      });
    }
  }

  void _clearForm() {
    setState(() {
      _name = '';
      _externalPortStart = '';
      _externalPortEnd = '';
      _internalPortStart = '';
      _internalPortEnd = '';
      _targetHost = '';
      _protocol = PortForwardProtocol.tcp;
      _description = '';
      _isPortRange = false;
      _formKey++; // Force input re-rendering
    });
  }

  void _deletePortForward(int portForwardId) async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      await podClient.portForwarding.deletePortForward(portForwardId);
      _loadData();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to delete port forward: $e';
        _isLoading = false;
      });
    }
  }

  void _togglePortForward(int portForwardId, bool enabled) async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      await podClient.portForwarding.togglePortForward(portForwardId, enabled);
      _loadData();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to toggle port forward: $e';
        _isLoading = false;
      });
    }
  }

  String _formatPortRange(int start, int? end) {
    return end != null ? '$start-$end' : '$start';
  }

  String _getProtocolBadgeClass(PortForwardProtocol protocol) {
    switch (protocol) {
      case PortForwardProtocol.tcp:
        return 'inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-blue-100 text-blue-800';
      case PortForwardProtocol.udp:
        return 'inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-green-100 text-green-800';
      case PortForwardProtocol.both:
        return 'inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-purple-100 text-purple-800';
    }
  }

  String _getProtocolDisplayName(PortForwardProtocol protocol) {
    switch (protocol) {
      case PortForwardProtocol.tcp:
        return 'TCP';
      case PortForwardProtocol.udp:
        return 'UDP';
      case PortForwardProtocol.both:
        return 'TCP/UDP';
    }
  }

  void _usePreset(String name, int external, int internal, String host, PortForwardProtocol proto) {
    setState(() {
      _name = name;
      _externalPortStart = external.toString();
      _externalPortEnd = '';
      _internalPortStart = internal.toString();
      _internalPortEnd = '';
      _targetHost = host;
      _protocol = proto;
      _isPortRange = false;
      _formKey++; // Force input re-rendering
    });
  }

  @override
  Component build(BuildContext context) {
    final children = <Component>[];
    if (_isLoading) {
      children.add(div(classes: 'flex justify-center items-center p-8', [
        div(classes: 'animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600', []),
      ]));
      return .fragment(children);
    }

    children.add(div(classes: 'bg-white shadow-md rounded-lg p-6', [
      div(classes: 'flex justify-between items-center mb-6', [
        h2(classes: 'text-2xl font-bold text-gray-900', [.text('Port Forwarding Rules')]),
        div(classes: 'flex items-center space-x-4', [
          button(
            classes: 'px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700',
            events: {
              'click': (event) {
                setState(() {
                  _showAddForward = !_showAddForward;
                  if (!_showAddForward) _clearForm();
                });
              }
            },
            [.text(_showAddForward ? 'Cancel' : 'Add Rule')],
          ),
        ]),
      ]),

      if (_errorMessage.isNotEmpty)
        div(classes: 'bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-4', [
          pre([.text(_errorMessage)]),
        ]),

      if (_showAddForward) ...[
        div(classes: 'bg-gray-50 border border-gray-200 rounded-lg p-4 mb-6', [
          h3(classes: 'text-lg font-medium text-gray-900 mb-4', [.text('Add Port Forward Rule')]),

          div(classes: 'mb-4', [
            h4(classes: 'text-sm font-medium text-gray-700 mb-2', [.text('Quick Presets')]),
            div(classes: 'flex flex-wrap gap-2', [
              button(
                classes: 'px-3 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300',
                events: {
                  'click': (event) => _usePreset('Web Server (HTTP)', 80, 80, '192.168.1.100', PortForwardProtocol.tcp)
                },
                [.text('Web Server (HTTP)')],
              ),
              button(
                classes: 'px-3 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300',
                events: {
                  'click': (event) => _usePreset('Web Server (HTTPS)', 443, 443, '192.168.1.100', PortForwardProtocol.tcp)
                },
                [.text('Web Server (HTTPS)')],
              ),
              button(
                classes: 'px-3 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300',
                events: {
                  'click': (event) => _usePreset('SSH Server', 22, 22, '192.168.1.100', PortForwardProtocol.tcp)
                },
                [.text('SSH Server')],
              ),
              button(
                classes: 'px-3 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300',
                events: {
                  'click': (event) => _usePreset('PostgreSQL', 5432, 5432, '192.168.1.100', PortForwardProtocol.tcp)
                },
                [.text('PostgreSQL')],
              ),
              button(
                classes: 'px-3 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300',
                events: {
                  'click': (event) => _usePreset('MySQL', 3306, 3306, '192.168.1.100', PortForwardProtocol.tcp)
                },
                [.text('MySQL')],
              ),
            ]),
          ]),

          div(classes: 'space-y-4', [
            // Name and Protocol row
            div(classes: 'grid grid-cols-1 md:grid-cols-3 gap-4', [
              div(classes: 'md:col-span-2', [
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Rule Name')]),
                input<String>(
                  key: ValueKey('name-$_formKey'),
                  classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                  type: InputType.text,
                  value: _name,
                  onInput: (value) => setState(() => _name = value),
                ),
              ]),
              div([
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Protocol')]),
                select(
                  key: ValueKey('protocol-$_formKey'),
                  classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                  value: _protocol.name,
                  onChange: (List<String> values) {
                    final value = values.isNotEmpty ? values.first : 'tcp';
                    setState(() {
                      _protocol = PortForwardProtocol.values.firstWhere(
                        (p) => p.name == value,
                        orElse: () => PortForwardProtocol.tcp,
                      );
                    });
                  },
                  [
                    option(value: 'tcp', [.text('TCP')]),
                    option(value: 'udp', [.text('UDP')]),
                    option(value: 'both', [.text('Both')]),
                  ],
                ),
              ]),
            ]),

            // Port Range Toggle
            div([
              label(classes: 'flex items-center', [
                input<bool?>(
                  type: InputType.checkbox,
                  classes: 'mr-2',
                  checked: _isPortRange,
                  onChange: (value) {
                    setState(() {
                      _isPortRange = value ?? false;
                      if (!_isPortRange) {
                        _externalPortEnd = '';
                        _internalPortEnd = '';
                      }
                    });
                  },
                ),
                span(classes: 'text-sm font-medium text-gray-700', [.text('Use port range')]),
              ]),
            ]),

            // Port Configuration
            if (_isPortRange) ...[
              div([
                h4(classes: 'text-sm font-medium text-gray-700 mb-2', [.text('Port Ranges')]),
                div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
                  // External ports
                  div([
                    label(classes: 'block text-sm text-gray-600 mb-2', [.text('External Ports')]),
                    div(classes: 'grid grid-cols-2 gap-2', [
                      input<num?>(
                        key: ValueKey('ext-start-$_formKey'),
                        classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                        type: InputType.number,
                        value: _externalPortStart,
                        attributes: {'placeholder': 'Start'},
                        onChange: (value) => setState(() => _externalPortStart = value?.toString() ?? ''),
                      ),
                      input<num?>(
                        key: ValueKey('ext-end-$_formKey'),
                        classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                        type: InputType.number,
                        value: _externalPortEnd,
                        attributes: {'placeholder': 'End'},
                        onChange: (value) => setState(() => _externalPortEnd = value?.toString() ?? ''),
                      ),
                    ]),
                  ]),
                  // Internal ports
                  div([
                    label(classes: 'block text-sm text-gray-600 mb-2', [.text('Internal Ports')]),
                    div(classes: 'grid grid-cols-2 gap-2', [
                      input<num?>(
                        key: ValueKey('int-start-$_formKey'),
                        classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                        type: InputType.number,
                        value: _internalPortStart,
                        attributes: {'placeholder': 'Start'},
                        onChange: (value) => setState(() => _internalPortStart = value?.toString() ?? ''),
                      ),
                      input<num?>(
                        key: ValueKey('int-end-$_formKey'),
                        classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                        type: InputType.number,
                        value: _internalPortEnd,
                        attributes: {'placeholder': 'End'},
                        onChange: (value) => setState(() => _internalPortEnd = value?.toString() ?? ''),
                      ),
                    ]),
                  ]),
                ]),
              ]),
            ] else ...[
              div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
                div([
                  label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('External Port')]),
                  input<num?>(
                    key: ValueKey('ext-port-$_formKey'),
                    classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                    type: InputType.number,
                    value: _externalPortStart,
                    onChange: (value) => setState(() => _externalPortStart = value?.toString() ?? ''),
                  ),
                ]),
                div([
                  label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Internal Port')]),
                  input<num?>(
                    key: ValueKey('int-port-$_formKey'),
                    classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                    type: InputType.number,
                    value: _internalPortStart,
                    onChange: (value) => setState(() => _internalPortStart = value?.toString() ?? ''),
                  ),
                ]),
              ]),
            ],

            // Target Host and Description
            div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-4', [
              div([
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Target Host')]),
                input<String>(
                  key: ValueKey('target-$_formKey'),
                  classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                  type: InputType.text,
                  value: _targetHost,
                  attributes: {'placeholder': '192.168.1.100'},
                  onInput: (value) => setState(() => _targetHost = value),
                ),
              ]),
              div([
                label(classes: 'block text-sm font-medium text-gray-700 mb-2', [.text('Description (Optional)')]),
                input<String>(
                  key: ValueKey('desc-$_formKey'),
                  classes: 'w-full px-3 py-2 border border-gray-300 rounded-md',
                  type: InputType.text,
                  value: _description,
                  attributes: {'placeholder': 'Optional description'},
                  onInput: (value) => setState(() => _description = value),
                ),
              ]),
            ]),
          ]),

          div(classes: 'flex justify-end space-x-3 mt-4', [
            button(
              classes: 'px-4 py-2 text-gray-600 bg-gray-200 rounded-md hover:bg-gray-300',
              events: {
                'click': (event) => _clearForm()
              },
              [.text('Clear')],
            ),
            button(
              classes: 'px-4 py-2 bg-green-600 text-white rounded-md hover:bg-green-700',
              events: {
                'click': (event) => _addPortForward()
              },
              [.text(_editingForwardId != null ? 'Update Rule' : 'Create Rule')],
            ),
          ]),
        ]),
      ],

      if (_portForwards.isEmpty && !_showAddForward)
        div(classes: 'text-center py-8 text-gray-500', [
         .text('No port forwarding rules configured.'),
        ])
      else ...[
        div(classes: 'overflow-x-auto', [
          table(classes: 'w-full table-auto', [
            thead([
              tr(classes: 'bg-gray-50', [
                th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase', [.text('Name')]),
                th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase', [.text('Ports')]),
                th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase', [.text('Protocol')]),
                th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase', [.text('Target')]),
                th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase', [.text('Status')]),
                th(classes: 'px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase', [.text('Actions')]),
              ]),
            ]),
            tbody([
              for (var forward in _portForwards)
                tr(classes: 'border-t border-gray-200', [
                  td(classes: 'px-4 py-4 whitespace-nowrap', [
                    div(classes: 'font-medium text-gray-900', [.text(forward.name)]),
                    if (forward.description?.isNotEmpty == true)
                      div(classes: 'text-sm text-gray-500', [.text(forward.description!)]),
                  ]),
                  td(classes: 'px-4 py-4 whitespace-nowrap', [
                    div(classes: 'text-sm text-gray-900 font-mono', [
                     .text('${_formatPortRange(forward.externalPortStart, forward.externalPortEnd)} → ${_formatPortRange(forward.internalPortStart, forward.internalPortEnd)}'),
                    ]),
                  ]),
                  td(classes: 'px-4 py-4 whitespace-nowrap', [
                    span(classes: _getProtocolBadgeClass(forward.protocol), [
                     .text(_getProtocolDisplayName(forward.protocol)),
                    ]),
                  ]),
                  td(classes: 'px-4 py-4 whitespace-nowrap', [
                    div(classes: 'text-sm text-gray-900 font-mono', [.text(forward.targetHost)]),
                  ]),
                  td(classes: 'px-4 py-4 whitespace-nowrap', [
                    span(classes: forward.isEnabled
                        ? 'inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-green-100 text-green-800'
                        : 'inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-gray-100 text-gray-800', [
                     .text(forward.isEnabled ? 'Enabled' : 'Disabled'),
                    ]),
                  ]),
                  td(classes: 'px-4 py-4 whitespace-nowrap text-sm font-medium space-x-2', [
                    button(
                      classes: forward.isEnabled
                          ? 'text-yellow-600 hover:text-yellow-900'
                          : 'text-green-600 hover:text-green-900',
                      events: {
                        'click': (event) => _togglePortForward(forward.id!, !forward.isEnabled)
                      },
                      [.text(forward.isEnabled ? 'Disable' : 'Enable')],
                    ),
                    button(
                      classes: 'text-blue-600 hover:text-blue-900 ml-2',
                      events: {
                        'click': (event) => _editPortForward(forward)
                      },
                      [.text('Edit')],
                    ),
                    button(
                      classes: 'text-red-600 hover:text-red-900 ml-2',
                      events: {
                        'click': (event) => _deletePortForward(forward.id!)
                      },
                      [.text('Delete')],
                    ),
                  ]),
                ]),
            ]),
          ]),
        ]),
      ],
    ]));
    return .fragment(children);
  }
}
