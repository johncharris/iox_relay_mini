/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import '../endpoints/auth_endpoint.dart' as _i2;
import '../endpoints/device_metric_endpoint.dart' as _i3;
import '../endpoints/device_settings_endpoint.dart' as _i4;
import '../endpoints/iox_net_endpoint.dart' as _i5;
import '../endpoints/ping_watch_endpoint.dart' as _i6;
import '../endpoints/port_forwarding_endpoint.dart' as _i7;
import '../endpoints/relay_events_endpoint.dart' as _i8;
import '../endpoints/relay_rules_endpoint.dart' as _i9;
import '../endpoints/relays_endpoint.dart' as _i10;
import '../endpoints/reset_endpoint.dart' as _i11;
import '../endpoints/time_endpoint.dart' as _i12;
import '../endpoints/voltage_history_endpoint.dart' as _i13;
import 'package:iox_relay_mini_server/src/generated/port_forward.dart' as _i14;
import 'package:iox_relay_mini_server/src/generated/relay_rule.dart' as _i15;
import 'package:iox_relay_mini_server/src/generated/relay.dart' as _i16;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'auth': _i2.AuthEndpoint()
        ..initialize(
          server,
          'auth',
          null,
        ),
      'deviceMetric': _i3.DeviceMetricEndpoint()
        ..initialize(
          server,
          'deviceMetric',
          null,
        ),
      'deviceSettings': _i4.DeviceSettingsEndpoint()
        ..initialize(
          server,
          'deviceSettings',
          null,
        ),
      'ioxNet': _i5.IoxNetEndpoint()
        ..initialize(
          server,
          'ioxNet',
          null,
        ),
      'pingWatch': _i6.PingWatchEndpoint()
        ..initialize(
          server,
          'pingWatch',
          null,
        ),
      'portForwarding': _i7.PortForwardingEndpoint()
        ..initialize(
          server,
          'portForwarding',
          null,
        ),
      'relayEvents': _i8.RelayEventsEndpoint()
        ..initialize(
          server,
          'relayEvents',
          null,
        ),
      'relayRules': _i9.RelayRulesEndpoint()
        ..initialize(
          server,
          'relayRules',
          null,
        ),
      'relays': _i10.RelaysEndpoint()
        ..initialize(
          server,
          'relays',
          null,
        ),
      'reset': _i11.ResetEndpoint()
        ..initialize(
          server,
          'reset',
          null,
        ),
      'time': _i12.TimeEndpoint()
        ..initialize(
          server,
          'time',
          null,
        ),
      'voltageHistory': _i13.VoltageHistoryEndpoint()
        ..initialize(
          server,
          'voltageHistory',
          null,
        ),
    };
    connectors['auth'] = _i1.EndpointConnector(
      name: 'auth',
      endpoint: endpoints['auth']!,
      methodConnectors: {
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'username': _i1.ParameterDescription(
              name: 'username',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i2.AuthEndpoint).login(
                session,
                params['username'],
                params['password'],
              ),
        ),
        'changePassword': _i1.MethodConnector(
          name: 'changePassword',
          params: {
            'currentPassword': _i1.ParameterDescription(
              name: 'currentPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i2.AuthEndpoint).changePassword(
                session,
                params['currentPassword'],
                params['newPassword'],
              ),
        ),
        'logout': _i1.MethodConnector(
          name: 'logout',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _i2.AuthEndpoint).logout(session),
        ),
        'validateSession': _i1.MethodConnector(
          name: 'validateSession',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i2.AuthEndpoint)
                  .validateSession(session),
        ),
      },
    );
    connectors['deviceMetric'] = _i1.EndpointConnector(
      name: 'deviceMetric',
      endpoint: endpoints['deviceMetric']!,
      methodConnectors: {
        'watchVoltage': _i1.MethodStreamConnector(
          name: 'watchVoltage',
          params: {},
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['deviceMetric'] as _i3.DeviceMetricEndpoint)
                  .watchVoltage(session),
        ),
      },
    );
    connectors['deviceSettings'] = _i1.EndpointConnector(
      name: 'deviceSettings',
      endpoint: endpoints['deviceSettings']!,
      methodConnectors: {
        'getSettings': _i1.MethodConnector(
          name: 'getSettings',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .getSettings(session),
        ),
        'getUptimeSeconds': _i1.MethodConnector(
          name: 'getUptimeSeconds',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .getUptimeSeconds(session),
        ),
        'setGeneralSettings': _i1.MethodConnector(
          name: 'setGeneralSettings',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'description': _i1.ParameterDescription(
              name: 'description',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'maintainerContactInfo': _i1.ParameterDescription(
              name: 'maintainerContactInfo',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'location': _i1.ParameterDescription(
              name: 'location',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .setGeneralSettings(
                        session,
                        name: params['name'],
                        description: params['description'],
                        maintainerContactInfo: params['maintainerContactInfo'],
                        location: params['location'],
                      ),
        ),
        'setSmtpSettings': _i1.MethodConnector(
          name: 'setSmtpSettings',
          params: {
            'smtpHost': _i1.ParameterDescription(
              name: 'smtpHost',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpPort': _i1.ParameterDescription(
              name: 'smtpPort',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'smtpUsername': _i1.ParameterDescription(
              name: 'smtpUsername',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpPassword': _i1.ParameterDescription(
              name: 'smtpPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpFromEmail': _i1.ParameterDescription(
              name: 'smtpFromEmail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpFromName': _i1.ParameterDescription(
              name: 'smtpFromName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpUseTls': _i1.ParameterDescription(
              name: 'smtpUseTls',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'smtpUseStartTls': _i1.ParameterDescription(
              name: 'smtpUseStartTls',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'relayNotificationEnabled': _i1.ParameterDescription(
              name: 'relayNotificationEnabled',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'relayNotificationEmail': _i1.ParameterDescription(
              name: 'relayNotificationEmail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceRestartNotificationEnabled': _i1.ParameterDescription(
              name: 'deviceRestartNotificationEnabled',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'deviceRestartNotificationEmail': _i1.ParameterDescription(
              name: 'deviceRestartNotificationEmail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'voltageNotificationEnabled': _i1.ParameterDescription(
              name: 'voltageNotificationEnabled',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'voltageNotificationEmail': _i1.ParameterDescription(
              name: 'voltageNotificationEmail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'voltageHighThreshold': _i1.ParameterDescription(
              name: 'voltageHighThreshold',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'voltageLowThreshold': _i1.ParameterDescription(
              name: 'voltageLowThreshold',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'relayNotificationPreventDuplicates': _i1.ParameterDescription(
              name: 'relayNotificationPreventDuplicates',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'relayNotificationCooldownMinutes': _i1.ParameterDescription(
              name: 'relayNotificationCooldownMinutes',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .setSmtpSettings(
                        session,
                        params['smtpHost'],
                        params['smtpPort'],
                        params['smtpUsername'],
                        params['smtpPassword'],
                        params['smtpFromEmail'],
                        params['smtpFromName'],
                        params['smtpUseTls'],
                        params['smtpUseStartTls'],
                        params['relayNotificationEnabled'],
                        params['relayNotificationEmail'],
                        params['deviceRestartNotificationEnabled'],
                        params['deviceRestartNotificationEmail'],
                        params['voltageNotificationEnabled'],
                        params['voltageNotificationEmail'],
                        params['voltageHighThreshold'],
                        params['voltageLowThreshold'],
                        params['relayNotificationPreventDuplicates'],
                        params['relayNotificationCooldownMinutes'],
                      ),
        ),
        'setIoxNetSettings': _i1.MethodConnector(
          name: 'setIoxNetSettings',
          params: {
            'ioxNetEnabled': _i1.ParameterDescription(
              name: 'ioxNetEnabled',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .setIoxNetSettings(
                        session,
                        params['ioxNetEnabled'],
                      ),
        ),
        'testSmtpConnection': _i1.MethodConnector(
          name: 'testSmtpConnection',
          params: {
            'smtpHost': _i1.ParameterDescription(
              name: 'smtpHost',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpPort': _i1.ParameterDescription(
              name: 'smtpPort',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'smtpUsername': _i1.ParameterDescription(
              name: 'smtpUsername',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpPassword': _i1.ParameterDescription(
              name: 'smtpPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpFromEmail': _i1.ParameterDescription(
              name: 'smtpFromEmail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpFromName': _i1.ParameterDescription(
              name: 'smtpFromName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'smtpUseTls': _i1.ParameterDescription(
              name: 'smtpUseTls',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'smtpUseStartTls': _i1.ParameterDescription(
              name: 'smtpUseStartTls',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'testRecipient': _i1.ParameterDescription(
              name: 'testRecipient',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .testSmtpConnection(
                        session,
                        params['smtpHost'],
                        params['smtpPort'],
                        params['smtpUsername'],
                        params['smtpPassword'],
                        params['smtpFromEmail'],
                        params['smtpFromName'],
                        params['smtpUseTls'],
                        params['smtpUseStartTls'],
                        params['testRecipient'],
                      ),
        ),
        'rebootDevice': _i1.MethodConnector(
          name: 'rebootDevice',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .rebootDevice(session),
        ),
        'getProductInfo': _i1.MethodConnector(
          name: 'getProductInfo',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['deviceSettings'] as _i4.DeviceSettingsEndpoint)
                      .getProductInfo(session),
        ),
      },
    );
    connectors['ioxNet'] = _i1.EndpointConnector(
      name: 'ioxNet',
      endpoint: endpoints['ioxNet']!,
      methodConnectors: {
        'getStatus': _i1.MethodConnector(
          name: 'getStatus',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ioxNet'] as _i5.IoxNetEndpoint).getStatus(
                session,
              ),
        ),
        'setHostname': _i1.MethodConnector(
          name: 'setHostname',
          params: {
            'hostname': _i1.ParameterDescription(
              name: 'hostname',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ioxNet'] as _i5.IoxNetEndpoint).setHostname(
                    session,
                    params['hostname'],
                  ),
        ),
        'startIoxNet': _i1.MethodConnector(
          name: 'startIoxNet',
          params: {
            'setupKey': _i1.ParameterDescription(
              name: 'setupKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ioxNet'] as _i5.IoxNetEndpoint).startIoxNet(
                    session,
                    params['setupKey'],
                  ),
        ),
        'stopIoxNet': _i1.MethodConnector(
          name: 'stopIoxNet',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ioxNet'] as _i5.IoxNetEndpoint).stopIoxNet(
                session,
              ),
        ),
        'disableIoxNet': _i1.MethodConnector(
          name: 'disableIoxNet',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ioxNet'] as _i5.IoxNetEndpoint)
                  .disableIoxNet(session),
        ),
        'enableIoxNet': _i1.MethodConnector(
          name: 'enableIoxNet',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ioxNet'] as _i5.IoxNetEndpoint)
                  .enableIoxNet(session),
        ),
      },
    );
    connectors['pingWatch'] = _i1.EndpointConnector(
      name: 'pingWatch',
      endpoint: endpoints['pingWatch']!,
      methodConnectors: {
        'getRecentPingMessages': _i1.MethodConnector(
          name: 'getRecentPingMessages',
          params: {
            'limit': _i1.ParameterDescription(
              name: 'limit',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['pingWatch'] as _i6.PingWatchEndpoint)
                  .getRecentPingMessages(
                    session,
                    limit: params['limit'],
                  ),
        ),
        'watchPingMessages': _i1.MethodStreamConnector(
          name: 'watchPingMessages',
          params: {},
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['pingWatch'] as _i6.PingWatchEndpoint)
                  .watchPingMessages(session),
        ),
      },
    );
    connectors['portForwarding'] = _i1.EndpointConnector(
      name: 'portForwarding',
      endpoint: endpoints['portForwarding']!,
      methodConnectors: {
        'getPortForwards': _i1.MethodConnector(
          name: 'getPortForwards',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .getPortForwards(session),
        ),
        'getPortForward': _i1.MethodConnector(
          name: 'getPortForward',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .getPortForward(
                        session,
                        params['id'],
                      ),
        ),
        'createPortForward': _i1.MethodConnector(
          name: 'createPortForward',
          params: {
            'portForward': _i1.ParameterDescription(
              name: 'portForward',
              type: _i1.getType<_i14.PortForward>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .createPortForward(
                        session,
                        params['portForward'],
                      ),
        ),
        'updatePortForward': _i1.MethodConnector(
          name: 'updatePortForward',
          params: {
            'portForward': _i1.ParameterDescription(
              name: 'portForward',
              type: _i1.getType<_i14.PortForward>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .updatePortForward(
                        session,
                        params['portForward'],
                      ),
        ),
        'deletePortForward': _i1.MethodConnector(
          name: 'deletePortForward',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .deletePortForward(
                        session,
                        params['id'],
                      ),
        ),
        'togglePortForward': _i1.MethodConnector(
          name: 'togglePortForward',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'enabled': _i1.ParameterDescription(
              name: 'enabled',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .togglePortForward(
                        session,
                        params['id'],
                        params['enabled'],
                      ),
        ),
        'applyAllPortForwards': _i1.MethodConnector(
          name: 'applyAllPortForwards',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .applyAllPortForwards(session),
        ),
        'getServiceStatus': _i1.MethodConnector(
          name: 'getServiceStatus',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .getServiceStatus(session),
        ),
        'testPortForward': _i1.MethodConnector(
          name: 'testPortForward',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .testPortForward(
                        session,
                        params['id'],
                      ),
        ),
        'getTrafficStats': _i1.MethodConnector(
          name: 'getTrafficStats',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['portForwarding'] as _i7.PortForwardingEndpoint)
                      .getTrafficStats(session),
        ),
      },
    );
    connectors['relayEvents'] = _i1.EndpointConnector(
      name: 'relayEvents',
      endpoint: endpoints['relayEvents']!,
      methodConnectors: {
        'getRelayEvents': _i1.MethodConnector(
          name: 'getRelayEvents',
          params: {
            'relayId': _i1.ParameterDescription(
              name: 'relayId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayEvents'] as _i8.RelayEventsEndpoint)
                  .getRelayEvents(
                    session,
                    params['relayId'],
                  ),
        ),
        'getAllRelayEvents': _i1.MethodConnector(
          name: 'getAllRelayEvents',
          params: {
            'relayIds': _i1.ParameterDescription(
              name: 'relayIds',
              type: _i1.getType<List<int>?>(),
              nullable: true,
            ),
            'startTime': _i1.ParameterDescription(
              name: 'startTime',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
            'endTime': _i1.ParameterDescription(
              name: 'endTime',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayEvents'] as _i8.RelayEventsEndpoint)
                  .getAllRelayEvents(
                    session,
                    relayIds: params['relayIds'],
                    startTime: params['startTime'],
                    endTime: params['endTime'],
                  ),
        ),
        'clearEvents': _i1.MethodConnector(
          name: 'clearEvents',
          params: {
            'relayId': _i1.ParameterDescription(
              name: 'relayId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayEvents'] as _i8.RelayEventsEndpoint)
                  .clearEvents(
                    session,
                    params['relayId'],
                  ),
        ),
        'clearAllEvents': _i1.MethodConnector(
          name: 'clearAllEvents',
          params: {
            'relayIds': _i1.ParameterDescription(
              name: 'relayIds',
              type: _i1.getType<List<int>?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayEvents'] as _i8.RelayEventsEndpoint)
                  .clearAllEvents(
                    session,
                    relayIds: params['relayIds'],
                  ),
        ),
      },
    );
    connectors['relayRules'] = _i1.EndpointConnector(
      name: 'relayRules',
      endpoint: endpoints['relayRules']!,
      methodConnectors: {
        'addRelayRule': _i1.MethodConnector(
          name: 'addRelayRule',
          params: {
            'relayRule': _i1.ParameterDescription(
              name: 'relayRule',
              type: _i1.getType<_i15.RelayRule>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayRules'] as _i9.RelayRulesEndpoint)
                  .addRelayRule(
                    session,
                    params['relayRule'],
                  ),
        ),
        'updateRelayRule': _i1.MethodConnector(
          name: 'updateRelayRule',
          params: {
            'relayRule': _i1.ParameterDescription(
              name: 'relayRule',
              type: _i1.getType<_i15.RelayRule>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayRules'] as _i9.RelayRulesEndpoint)
                  .updateRelayRule(
                    session,
                    params['relayRule'],
                  ),
        ),
        'deleteRelayRule': _i1.MethodConnector(
          name: 'deleteRelayRule',
          params: {
            'ruleId': _i1.ParameterDescription(
              name: 'ruleId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relayRules'] as _i9.RelayRulesEndpoint)
                  .deleteRelayRule(
                    session,
                    params['ruleId'],
                  ),
        ),
      },
    );
    connectors['relays'] = _i1.EndpointConnector(
      name: 'relays',
      endpoint: endpoints['relays']!,
      methodConnectors: {
        'getRelays': _i1.MethodConnector(
          name: 'getRelays',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relays'] as _i10.RelaysEndpoint).getRelays(
                session,
              ),
        ),
        'getRelayByNumber': _i1.MethodConnector(
          name: 'getRelayByNumber',
          params: {
            'relayNumber': _i1.ParameterDescription(
              name: 'relayNumber',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['relays'] as _i10.RelaysEndpoint).getRelayByNumber(
                    session,
                    params['relayNumber'],
                  ),
        ),
        'updateRelay': _i1.MethodConnector(
          name: 'updateRelay',
          params: {
            'relay': _i1.ParameterDescription(
              name: 'relay',
              type: _i1.getType<_i16.Relay>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['relays'] as _i10.RelaysEndpoint).updateRelay(
                    session,
                    params['relay'],
                  ),
        ),
        'setRelayEnergizedState': _i1.MethodConnector(
          name: 'setRelayEnergizedState',
          params: {
            'relayId': _i1.ParameterDescription(
              name: 'relayId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'energized': _i1.ParameterDescription(
              name: 'energized',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['relays'] as _i10.RelaysEndpoint)
                  .setRelayEnergizedState(
                    session,
                    params['relayId'],
                    params['energized'],
                    params['reason'],
                  ),
        ),
        'cycleRelay': _i1.MethodConnector(
          name: 'cycleRelay',
          params: {
            'relayId': _i1.ParameterDescription(
              name: 'relayId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['relays'] as _i10.RelaysEndpoint).cycleRelay(
                    session,
                    params['relayId'],
                    params['reason'],
                  ),
        ),
        'relayStream': _i1.MethodStreamConnector(
          name: 'relayStream',
          params: {},
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['relays'] as _i10.RelaysEndpoint).relayStream(
                session,
              ),
        ),
      },
    );
    connectors['reset'] = _i1.EndpointConnector(
      name: 'reset',
      endpoint: endpoints['reset']!,
      methodConnectors: {
        'reset': _i1.MethodConnector(
          name: 'reset',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reset'] as _i11.ResetEndpoint).reset(session),
        ),
      },
    );
    connectors['time'] = _i1.EndpointConnector(
      name: 'time',
      endpoint: endpoints['time']!,
      methodConnectors: {
        'getSystemTime': _i1.MethodConnector(
          name: 'getSystemTime',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['time'] as _i12.TimeEndpoint).getSystemTime(
                session,
              ),
        ),
        'setTimeZone': _i1.MethodConnector(
          name: 'setTimeZone',
          params: {
            'timezone': _i1.ParameterDescription(
              name: 'timezone',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['time'] as _i12.TimeEndpoint).setTimeZone(
                session,
                params['timezone'],
              ),
        ),
        'setHardwareClock': _i1.MethodConnector(
          name: 'setHardwareClock',
          params: {
            'dateTime': _i1.ParameterDescription(
              name: 'dateTime',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['time'] as _i12.TimeEndpoint).setHardwareClock(
                    session,
                    params['dateTime'],
                  ),
        ),
      },
    );
    connectors['voltageHistory'] = _i1.EndpointConnector(
      name: 'voltageHistory',
      endpoint: endpoints['voltageHistory']!,
      methodConnectors: {
        'getVoltageReadings': _i1.MethodConnector(
          name: 'getVoltageReadings',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['voltageHistory'] as _i13.VoltageHistoryEndpoint)
                      .getVoltageReadings(session),
        ),
        'exportVoltageReadingsCsv': _i1.MethodConnector(
          name: 'exportVoltageReadingsCsv',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['voltageHistory'] as _i13.VoltageHistoryEndpoint)
                      .exportVoltageReadingsCsv(session),
        ),
      },
    );
  }
}
