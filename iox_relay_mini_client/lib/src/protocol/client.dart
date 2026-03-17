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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'dart:async' as _i2;
import 'package:iox_relay_mini_client/src/protocol/auth_response.dart' as _i3;
import 'package:iox_relay_mini_client/src/protocol/settings.dart' as _i4;
import 'package:iox_relay_mini_client/src/protocol/smtp_test_result.dart'
    as _i5;
import 'package:iox_relay_mini_client/src/protocol/product_info.dart' as _i6;
import 'package:iox_relay_mini_client/src/protocol/iox_net_status.dart' as _i7;
import 'package:iox_relay_mini_client/src/protocol/iox_net_operation_result.dart'
    as _i8;
import 'package:iox_relay_mini_client/src/protocol/ping_message.dart' as _i9;
import 'package:iox_relay_mini_client/src/protocol/port_forward.dart' as _i10;
import 'package:iox_relay_mini_client/src/protocol/port_forward_service_status_dto.dart'
    as _i11;
import 'package:iox_relay_mini_client/src/protocol/port_forward_test_result_dto.dart'
    as _i12;
import 'package:iox_relay_mini_client/src/protocol/port_forward_traffic_stats.dart'
    as _i13;
import 'package:iox_relay_mini_client/src/protocol/relay_event.dart' as _i14;
import 'package:iox_relay_mini_client/src/protocol/relay_rule.dart' as _i15;
import 'package:iox_relay_mini_client/src/protocol/relay.dart' as _i16;
import 'package:iox_relay_mini_client/src/protocol/time_info.dart' as _i17;
import 'package:iox_relay_mini_client/src/protocol/time_operation_result.dart'
    as _i18;
import 'package:iox_relay_mini_client/src/protocol/voltage_reading.dart'
    as _i19;
import 'protocol.dart' as _i20;

/// Authentication endpoint for login, logout, password management, and
/// session validation.
///
/// This endpoint does NOT require login globally so that [login] can be
/// called without a token. Methods that need authentication check the
/// token manually via [_authenticatedUserId].
/// {@category Endpoint}
class EndpointAuth extends _i1.EndpointRef {
  EndpointAuth(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'auth';

  /// Authenticate with [username] and [password].
  ///
  /// Returns an [AuthResponse] containing a bearer token on success.
  _i2.Future<_i3.AuthResponse> login(
    String username,
    String password,
  ) => caller.callServerEndpoint<_i3.AuthResponse>(
    'auth',
    'login',
    {
      'username': username,
      'password': password,
    },
  );

  /// Change the password for the currently-authenticated user.
  ///
  /// The caller must supply their [currentPassword] for verification.
  _i2.Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) => caller.callServerEndpoint<bool>(
    'auth',
    'changePassword',
    {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    },
  );

  /// Delete the session identified by the current bearer token.
  _i2.Future<bool> logout() => caller.callServerEndpoint<bool>(
    'auth',
    'logout',
    {},
  );

  /// Returns `true` when the bearer token attached to [session] is valid
  /// and has not expired.
  _i2.Future<bool> validateSession() => caller.callServerEndpoint<bool>(
    'auth',
    'validateSession',
    {},
  );
}

/// Real-time device metric streams.
///
/// Voltage readings are pushed by the hardware monitoring service via
/// Serverpod's internal message bus.
/// {@category Endpoint}
class EndpointDeviceMetric extends _i1.EndpointRef {
  EndpointDeviceMetric(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'deviceMetric';

  /// WebSocket stream that yields supply voltage readings as they are
  /// measured by the hardware service.
  _i2.Stream<double> watchVoltage() =>
      caller.callStreamingServerEndpoint<_i2.Stream<double>, double>(
        'deviceMetric',
        'watchVoltage',
        {},
        {},
      );
}

/// Device-level settings: general info, SMTP / notifications, IOX Net,
/// reboot, and product information.
///
/// Simplified from the full IOX Relay – MQTT, Sparkplug, HMI, Modbus, and
/// data-publishing settings have been removed.
/// {@category Endpoint}
class EndpointDeviceSettings extends _i1.EndpointRef {
  EndpointDeviceSettings(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'deviceSettings';

  /// Return the single settings row.
  _i2.Future<_i4.Settings> getSettings() =>
      caller.callServerEndpoint<_i4.Settings>(
        'deviceSettings',
        'getSettings',
        {},
      );

  /// Seconds since the device was last started, or `null` if unknown.
  _i2.Future<int?> getUptimeSeconds() => caller.callServerEndpoint<int?>(
    'deviceSettings',
    'getUptimeSeconds',
    {},
  );

  _i2.Future<void> setGeneralSettings({
    required String name,
    required String description,
    required String maintainerContactInfo,
    required String location,
  }) => caller.callServerEndpoint<void>(
    'deviceSettings',
    'setGeneralSettings',
    {
      'name': name,
      'description': description,
      'maintainerContactInfo': maintainerContactInfo,
      'location': location,
    },
  );

  _i2.Future<void> setSmtpSettings(
    String smtpHost,
    int smtpPort,
    String smtpUsername,
    String smtpPassword,
    String smtpFromEmail,
    String smtpFromName,
    bool smtpUseTls,
    bool smtpUseStartTls,
    bool relayNotificationEnabled,
    String relayNotificationEmail,
    bool deviceRestartNotificationEnabled,
    String deviceRestartNotificationEmail,
    bool voltageNotificationEnabled,
    String voltageNotificationEmail,
    double voltageHighThreshold,
    double voltageLowThreshold,
    bool relayNotificationPreventDuplicates,
    int relayNotificationCooldownMinutes,
  ) => caller.callServerEndpoint<void>(
    'deviceSettings',
    'setSmtpSettings',
    {
      'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'smtpUsername': smtpUsername,
      'smtpPassword': smtpPassword,
      'smtpFromEmail': smtpFromEmail,
      'smtpFromName': smtpFromName,
      'smtpUseTls': smtpUseTls,
      'smtpUseStartTls': smtpUseStartTls,
      'relayNotificationEnabled': relayNotificationEnabled,
      'relayNotificationEmail': relayNotificationEmail,
      'deviceRestartNotificationEnabled': deviceRestartNotificationEnabled,
      'deviceRestartNotificationEmail': deviceRestartNotificationEmail,
      'voltageNotificationEnabled': voltageNotificationEnabled,
      'voltageNotificationEmail': voltageNotificationEmail,
      'voltageHighThreshold': voltageHighThreshold,
      'voltageLowThreshold': voltageLowThreshold,
      'relayNotificationPreventDuplicates': relayNotificationPreventDuplicates,
      'relayNotificationCooldownMinutes': relayNotificationCooldownMinutes,
    },
  );

  _i2.Future<void> setIoxNetSettings(bool ioxNetEnabled) =>
      caller.callServerEndpoint<void>(
        'deviceSettings',
        'setIoxNetSettings',
        {'ioxNetEnabled': ioxNetEnabled},
      );

  /// Send a test email using the supplied SMTP credentials.
  _i2.Future<_i5.SmtpTestResult> testSmtpConnection(
    String smtpHost,
    int smtpPort,
    String smtpUsername,
    String smtpPassword,
    String smtpFromEmail,
    String smtpFromName,
    bool smtpUseTls,
    bool smtpUseStartTls,
    String testRecipient,
  ) => caller.callServerEndpoint<_i5.SmtpTestResult>(
    'deviceSettings',
    'testSmtpConnection',
    {
      'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'smtpUsername': smtpUsername,
      'smtpPassword': smtpPassword,
      'smtpFromEmail': smtpFromEmail,
      'smtpFromName': smtpFromName,
      'smtpUseTls': smtpUseTls,
      'smtpUseStartTls': smtpUseStartTls,
      'testRecipient': testRecipient,
    },
  );

  /// Schedule a device reboot after a 5-second delay (so the HTTP response
  /// has time to arrive at the client).
  _i2.Future<bool> rebootDevice() => caller.callServerEndpoint<bool>(
    'deviceSettings',
    'rebootDevice',
    {},
  );

  /// Return the product name and version.
  _i2.Future<_i6.ProductInfo> getProductInfo() =>
      caller.callServerEndpoint<_i6.ProductInfo>(
        'deviceSettings',
        'getProductInfo',
        {},
      );
}

/// Manage the IOX Net (Tailscale-based VPN) overlay network.
///
/// All operations delegate to [IoxNetService] which interacts with the
/// underlying systemd service and CLI tooling.
/// {@category Endpoint}
class EndpointIoxNet extends _i1.EndpointRef {
  EndpointIoxNet(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'ioxNet';

  /// Get the current status of IOX Net including hostname and running state.
  _i2.Future<_i7.IoxNetStatus> getStatus() =>
      caller.callServerEndpoint<_i7.IoxNetStatus>(
        'ioxNet',
        'getStatus',
        {},
      );

  /// Set the system hostname.
  _i2.Future<bool> setHostname(String hostname) =>
      caller.callServerEndpoint<bool>(
        'ioxNet',
        'setHostname',
        {'hostname': hostname},
      );

  /// Start IOX Net with a setup key.
  _i2.Future<_i8.IoxNetOperationResult> startIoxNet(String setupKey) =>
      caller.callServerEndpoint<_i8.IoxNetOperationResult>(
        'ioxNet',
        'startIoxNet',
        {'setupKey': setupKey},
      );

  /// Stop IOX Net.
  _i2.Future<_i8.IoxNetOperationResult> stopIoxNet() =>
      caller.callServerEndpoint<_i8.IoxNetOperationResult>(
        'ioxNet',
        'stopIoxNet',
        {},
      );

  /// Permanently disable IOX Net (stop, disable on boot, mask the unit).
  _i2.Future<_i8.IoxNetOperationResult> disableIoxNet() =>
      caller.callServerEndpoint<_i8.IoxNetOperationResult>(
        'ioxNet',
        'disableIoxNet',
        {},
      );

  /// Re-enable IOX Net (unmask and enable) after a previous
  /// [disableIoxNet] call.
  _i2.Future<_i8.IoxNetOperationResult> enableIoxNet() =>
      caller.callServerEndpoint<_i8.IoxNetOperationResult>(
        'ioxNet',
        'enableIoxNet',
        {},
      );
}

/// Real-time and historical ping monitoring.
///
/// Ping results are produced by [RelaySchedulerService] for rules that use
/// the `ping` trigger and are distributed via Serverpod's message bus.
/// {@category Endpoint}
class EndpointPingWatch extends _i1.EndpointRef {
  EndpointPingWatch(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'pingWatch';

  /// WebSocket stream that yields [PingMessage]s as pings are executed.
  _i2.Stream<_i9.PingMessage> watchPingMessages() =>
      caller.callStreamingServerEndpoint<
        _i2.Stream<_i9.PingMessage>,
        _i9.PingMessage
      >(
        'pingWatch',
        'watchPingMessages',
        {},
        {},
      );

  /// Return up to [limit] most-recent ping messages kept in the
  /// in-memory ring buffer.
  _i2.Future<List<_i9.PingMessage>> getRecentPingMessages({int? limit}) =>
      caller.callServerEndpoint<List<_i9.PingMessage>>(
        'pingWatch',
        'getRecentPingMessages',
        {'limit': limit},
      );
}

/// CRUD and operational management of nftables-based port forwarding rules.
///
/// Database persistence uses Drift/SQLite; firewall operations are handled
/// by [PortForwardingService].
/// {@category Endpoint}
class EndpointPortForwarding extends _i1.EndpointRef {
  EndpointPortForwarding(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'portForwarding';

  /// Return all port-forwarding rules ordered by name.
  _i2.Future<List<_i10.PortForward>> getPortForwards() =>
      caller.callServerEndpoint<List<_i10.PortForward>>(
        'portForwarding',
        'getPortForwards',
        {},
      );

  /// Return a single port-forwarding rule by [id], or `null`.
  _i2.Future<_i10.PortForward?> getPortForward(int id) =>
      caller.callServerEndpoint<_i10.PortForward?>(
        'portForwarding',
        'getPortForward',
        {'id': id},
      );

  _i2.Future<_i10.PortForward> createPortForward(
    _i10.PortForward portForward,
  ) => caller.callServerEndpoint<_i10.PortForward>(
    'portForwarding',
    'createPortForward',
    {'portForward': portForward},
  );

  _i2.Future<_i10.PortForward> updatePortForward(
    _i10.PortForward portForward,
  ) => caller.callServerEndpoint<_i10.PortForward>(
    'portForwarding',
    'updatePortForward',
    {'portForward': portForward},
  );

  _i2.Future<void> deletePortForward(int id) => caller.callServerEndpoint<void>(
    'portForwarding',
    'deletePortForward',
    {'id': id},
  );

  _i2.Future<_i10.PortForward> togglePortForward(
    int id,
    bool enabled,
  ) => caller.callServerEndpoint<_i10.PortForward>(
    'portForwarding',
    'togglePortForward',
    {
      'id': id,
      'enabled': enabled,
    },
  );

  /// Re-apply all enabled port-forwarding rules to nftables.
  _i2.Future<void> applyAllPortForwards() => caller.callServerEndpoint<void>(
    'portForwarding',
    'applyAllPortForwards',
    {},
  );

  _i2.Future<_i11.PortForwardServiceStatusDto> getServiceStatus() =>
      caller.callServerEndpoint<_i11.PortForwardServiceStatusDto>(
        'portForwarding',
        'getServiceStatus',
        {},
      );

  _i2.Future<_i12.PortForwardTestResultDto> testPortForward(int id) =>
      caller.callServerEndpoint<_i12.PortForwardTestResultDto>(
        'portForwarding',
        'testPortForward',
        {'id': id},
      );

  /// Return packet / byte counts from nftables counters for all rules.
  _i2.Future<List<_i13.PortForwardTrafficStats>> getTrafficStats() =>
      caller.callServerEndpoint<List<_i13.PortForwardTrafficStats>>(
        'portForwarding',
        'getTrafficStats',
        {},
      );
}

/// Query and manage relay event history stored in SQLite via Drift.
///
/// Replaces the original TimescaleDB-backed implementation with simple
/// Drift queries while keeping the same public API surface.
/// {@category Endpoint}
class EndpointRelayEvents extends _i1.EndpointRef {
  EndpointRelayEvents(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'relayEvents';

  /// Return the most recent 200 events for a given [relayId], newest first.
  _i2.Future<List<_i14.RelayEvent>> getRelayEvents(int relayId) =>
      caller.callServerEndpoint<List<_i14.RelayEvent>>(
        'relayEvents',
        'getRelayEvents',
        {'relayId': relayId},
      );

  /// Return events across all (or specific) relays with optional date
  /// filtering. At most 500 rows are returned, newest first.
  _i2.Future<List<_i14.RelayEvent>> getAllRelayEvents({
    List<int>? relayIds,
    DateTime? startTime,
    DateTime? endTime,
  }) => caller.callServerEndpoint<List<_i14.RelayEvent>>(
    'relayEvents',
    'getAllRelayEvents',
    {
      'relayIds': relayIds,
      'startTime': startTime,
      'endTime': endTime,
    },
  );

  /// Delete all events for a single [relayId].
  _i2.Future<void> clearEvents(int relayId) => caller.callServerEndpoint<void>(
    'relayEvents',
    'clearEvents',
    {'relayId': relayId},
  );

  /// Delete events for the given [relayIds], or all events when
  /// [relayIds] is `null` / empty.
  _i2.Future<void> clearAllEvents({List<int>? relayIds}) =>
      caller.callServerEndpoint<void>(
        'relayEvents',
        'clearAllEvents',
        {'relayIds': relayIds},
      );
}

/// CRUD operations for relay automation rules.
/// {@category Endpoint}
class EndpointRelayRules extends _i1.EndpointRef {
  EndpointRelayRules(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'relayRules';

  /// Insert a new relay rule after validation.
  _i2.Future<_i15.RelayRule> addRelayRule(_i15.RelayRule relayRule) =>
      caller.callServerEndpoint<_i15.RelayRule>(
        'relayRules',
        'addRelayRule',
        {'relayRule': relayRule},
      );

  /// Update an existing relay rule.
  _i2.Future<_i15.RelayRule> updateRelayRule(_i15.RelayRule relayRule) =>
      caller.callServerEndpoint<_i15.RelayRule>(
        'relayRules',
        'updateRelayRule',
        {'relayRule': relayRule},
      );

  /// Delete a relay rule by [ruleId].
  _i2.Future<void> deleteRelayRule(int ruleId) =>
      caller.callServerEndpoint<void>(
        'relayRules',
        'deleteRelayRule',
        {'ruleId': ruleId},
      );
}

/// CRUD and control operations for relays.
/// {@category Endpoint}
class EndpointRelays extends _i1.EndpointRef {
  EndpointRelays(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'relays';

  /// Return every relay with its associated rules.
  _i2.Future<List<_i16.Relay>> getRelays() =>
      caller.callServerEndpoint<List<_i16.Relay>>(
        'relays',
        'getRelays',
        {},
      );

  /// Look up a single relay by its logical [relayNumber].
  _i2.Future<_i16.Relay?> getRelayByNumber(int relayNumber) =>
      caller.callServerEndpoint<_i16.Relay?>(
        'relays',
        'getRelayByNumber',
        {'relayNumber': relayNumber},
      );

  /// Update display / configuration properties of [relay].
  ///
  /// Only the mutable columns are written; the GPIO pin and relay number
  /// are left unchanged.
  _i2.Future<_i16.Relay> updateRelay(_i16.Relay relay) =>
      caller.callServerEndpoint<_i16.Relay>(
        'relays',
        'updateRelay',
        {'relay': relay},
      );

  /// Set a relay to energized or de-energized via its database [relayId].
  _i2.Future<void> setRelayEnergizedState(
    int relayId,
    bool energized, [
    String? reason,
  ]) => caller.callServerEndpoint<void>(
    'relays',
    'setRelayEnergizedState',
    {
      'relayId': relayId,
      'energized': energized,
      'reason': reason,
    },
  );

  /// Cycle a relay (energize, wait [cycleDurationSec], de-energize).
  ///
  /// The call returns immediately; the cycle runs in the background.
  _i2.Future<void> cycleRelay(
    int relayId, [
    String? reason,
  ]) => caller.callServerEndpoint<void>(
    'relays',
    'cycleRelay',
    {
      'relayId': relayId,
      'reason': reason,
    },
  );

  /// WebSocket stream that yields the full relay list whenever any relay
  /// changes state.
  _i2.Stream<_i16.Relay> relayStream() =>
      caller.callStreamingServerEndpoint<_i2.Stream<_i16.Relay>, _i16.Relay>(
        'relays',
        'relayStream',
        {},
        {},
      );
}

/// {@category Endpoint}
class EndpointReset extends _i1.EndpointRef {
  EndpointReset(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'reset';

  /// Performs a factory reset: clears all data, re-seeds defaults, and exits.
  /// The server process will be restarted by systemd.
  _i2.Future<bool> reset() => caller.callServerEndpoint<bool>(
    'reset',
    'reset',
    {},
  );
}

/// {@category Endpoint}
class EndpointTime extends _i1.EndpointRef {
  EndpointTime(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'time';

  _i2.Future<_i17.TimeInfo> getSystemTime() =>
      caller.callServerEndpoint<_i17.TimeInfo>(
        'time',
        'getSystemTime',
        {},
      );

  _i2.Future<_i18.TimeOperationResult> setTimeZone(String timezone) =>
      caller.callServerEndpoint<_i18.TimeOperationResult>(
        'time',
        'setTimeZone',
        {'timezone': timezone},
      );

  _i2.Future<_i18.TimeOperationResult> setHardwareClock(DateTime dateTime) =>
      caller.callServerEndpoint<_i18.TimeOperationResult>(
        'time',
        'setHardwareClock',
        {'dateTime': dateTime},
      );
}

/// Provides voltage reading history and CSV export.
/// {@category Endpoint}
class EndpointVoltageHistory extends _i1.EndpointRef {
  EndpointVoltageHistory(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'voltageHistory';

  /// Return all voltage readings ordered ascending (oldest first) for charting.
  _i2.Future<List<_i19.VoltageReading>> getVoltageReadings() =>
      caller.callServerEndpoint<List<_i19.VoltageReading>>(
        'voltageHistory',
        'getVoltageReadings',
        {},
      );

  /// Return all voltage readings as a CSV string for download.
  _i2.Future<String> exportVoltageReadingsCsv() =>
      caller.callServerEndpoint<String>(
        'voltageHistory',
        'exportVoltageReadingsCsv',
        {},
      );
}

class Client extends _i1.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i1.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i1.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i20.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    auth = EndpointAuth(this);
    deviceMetric = EndpointDeviceMetric(this);
    deviceSettings = EndpointDeviceSettings(this);
    ioxNet = EndpointIoxNet(this);
    pingWatch = EndpointPingWatch(this);
    portForwarding = EndpointPortForwarding(this);
    relayEvents = EndpointRelayEvents(this);
    relayRules = EndpointRelayRules(this);
    relays = EndpointRelays(this);
    reset = EndpointReset(this);
    time = EndpointTime(this);
    voltageHistory = EndpointVoltageHistory(this);
  }

  late final EndpointAuth auth;

  late final EndpointDeviceMetric deviceMetric;

  late final EndpointDeviceSettings deviceSettings;

  late final EndpointIoxNet ioxNet;

  late final EndpointPingWatch pingWatch;

  late final EndpointPortForwarding portForwarding;

  late final EndpointRelayEvents relayEvents;

  late final EndpointRelayRules relayRules;

  late final EndpointRelays relays;

  late final EndpointReset reset;

  late final EndpointTime time;

  late final EndpointVoltageHistory voltageHistory;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {
    'auth': auth,
    'deviceMetric': deviceMetric,
    'deviceSettings': deviceSettings,
    'ioxNet': ioxNet,
    'pingWatch': pingWatch,
    'portForwarding': portForwarding,
    'relayEvents': relayEvents,
    'relayRules': relayRules,
    'relays': relays,
    'reset': reset,
    'time': time,
    'voltageHistory': voltageHistory,
  };

  @override
  Map<String, _i1.ModuleEndpointCaller> get moduleLookup => {};
}
