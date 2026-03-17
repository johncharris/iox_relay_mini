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
import 'package:serverpod/protocol.dart' as _i2;
import 'auth_response.dart' as _i3;
import 'iox_net_operation_result.dart' as _i4;
import 'iox_net_status.dart' as _i5;
import 'ping_inequality_enum.dart' as _i6;
import 'ping_message.dart' as _i7;
import 'port_forward.dart' as _i8;
import 'port_forward_protocol.dart' as _i9;
import 'port_forward_service_status_dto.dart' as _i10;
import 'port_forward_test_result_dto.dart' as _i11;
import 'port_forward_traffic_stats.dart' as _i12;
import 'product_info.dart' as _i13;
import 'relay.dart' as _i14;
import 'relay_action_enum.dart' as _i15;
import 'relay_event.dart' as _i16;
import 'relay_rule.dart' as _i17;
import 'relay_state_enum.dart' as _i18;
import 'relay_trigger_enum.dart' as _i19;
import 'relay_trigger_source.dart' as _i20;
import 'settings.dart' as _i21;
import 'smtp_test_result.dart' as _i22;
import 'time_info.dart' as _i23;
import 'time_operation_result.dart' as _i24;
import 'value_holder.dart' as _i25;
import 'voltage_reading.dart' as _i26;
import 'package:iox_relay_mini_server/src/generated/ping_message.dart' as _i27;
import 'package:iox_relay_mini_server/src/generated/port_forward.dart' as _i28;
import 'package:iox_relay_mini_server/src/generated/port_forward_traffic_stats.dart'
    as _i29;
import 'package:iox_relay_mini_server/src/generated/relay_event.dart' as _i30;
import 'package:iox_relay_mini_server/src/generated/relay.dart' as _i31;
import 'package:iox_relay_mini_server/src/generated/voltage_reading.dart'
    as _i32;
export 'auth_response.dart';
export 'iox_net_operation_result.dart';
export 'iox_net_status.dart';
export 'ping_inequality_enum.dart';
export 'ping_message.dart';
export 'port_forward.dart';
export 'port_forward_protocol.dart';
export 'port_forward_service_status_dto.dart';
export 'port_forward_test_result_dto.dart';
export 'port_forward_traffic_stats.dart';
export 'product_info.dart';
export 'relay.dart';
export 'relay_action_enum.dart';
export 'relay_event.dart';
export 'relay_rule.dart';
export 'relay_state_enum.dart';
export 'relay_trigger_enum.dart';
export 'relay_trigger_source.dart';
export 'settings.dart';
export 'smtp_test_result.dart';
export 'time_info.dart';
export 'time_operation_result.dart';
export 'value_holder.dart';
export 'voltage_reading.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    ..._i2.Protocol.targetTableDefinitions,
  ];

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i3.AuthResponse) {
      return _i3.AuthResponse.fromJson(data) as T;
    }
    if (t == _i4.IoxNetOperationResult) {
      return _i4.IoxNetOperationResult.fromJson(data) as T;
    }
    if (t == _i5.IoxNetStatus) {
      return _i5.IoxNetStatus.fromJson(data) as T;
    }
    if (t == _i6.PingInequality) {
      return _i6.PingInequality.fromJson(data) as T;
    }
    if (t == _i7.PingMessage) {
      return _i7.PingMessage.fromJson(data) as T;
    }
    if (t == _i8.PortForward) {
      return _i8.PortForward.fromJson(data) as T;
    }
    if (t == _i9.PortForwardProtocol) {
      return _i9.PortForwardProtocol.fromJson(data) as T;
    }
    if (t == _i10.PortForwardServiceStatusDto) {
      return _i10.PortForwardServiceStatusDto.fromJson(data) as T;
    }
    if (t == _i11.PortForwardTestResultDto) {
      return _i11.PortForwardTestResultDto.fromJson(data) as T;
    }
    if (t == _i12.PortForwardTrafficStats) {
      return _i12.PortForwardTrafficStats.fromJson(data) as T;
    }
    if (t == _i13.ProductInfo) {
      return _i13.ProductInfo.fromJson(data) as T;
    }
    if (t == _i14.Relay) {
      return _i14.Relay.fromJson(data) as T;
    }
    if (t == _i15.RelayAction) {
      return _i15.RelayAction.fromJson(data) as T;
    }
    if (t == _i16.RelayEvent) {
      return _i16.RelayEvent.fromJson(data) as T;
    }
    if (t == _i17.RelayRule) {
      return _i17.RelayRule.fromJson(data) as T;
    }
    if (t == _i18.RelayState) {
      return _i18.RelayState.fromJson(data) as T;
    }
    if (t == _i19.RelayTrigger) {
      return _i19.RelayTrigger.fromJson(data) as T;
    }
    if (t == _i20.RelayTriggerSource) {
      return _i20.RelayTriggerSource.fromJson(data) as T;
    }
    if (t == _i21.Settings) {
      return _i21.Settings.fromJson(data) as T;
    }
    if (t == _i22.SmtpTestResult) {
      return _i22.SmtpTestResult.fromJson(data) as T;
    }
    if (t == _i23.TimeInfo) {
      return _i23.TimeInfo.fromJson(data) as T;
    }
    if (t == _i24.TimeOperationResult) {
      return _i24.TimeOperationResult.fromJson(data) as T;
    }
    if (t == _i25.ValueHolder) {
      return _i25.ValueHolder.fromJson(data) as T;
    }
    if (t == _i26.VoltageReading) {
      return _i26.VoltageReading.fromJson(data) as T;
    }
    if (t == _i1.getType<_i3.AuthResponse?>()) {
      return (data != null ? _i3.AuthResponse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.IoxNetOperationResult?>()) {
      return (data != null ? _i4.IoxNetOperationResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i5.IoxNetStatus?>()) {
      return (data != null ? _i5.IoxNetStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.PingInequality?>()) {
      return (data != null ? _i6.PingInequality.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.PingMessage?>()) {
      return (data != null ? _i7.PingMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.PortForward?>()) {
      return (data != null ? _i8.PortForward.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.PortForwardProtocol?>()) {
      return (data != null ? _i9.PortForwardProtocol.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i10.PortForwardServiceStatusDto?>()) {
      return (data != null
              ? _i10.PortForwardServiceStatusDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i11.PortForwardTestResultDto?>()) {
      return (data != null
              ? _i11.PortForwardTestResultDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i12.PortForwardTrafficStats?>()) {
      return (data != null ? _i12.PortForwardTrafficStats.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.ProductInfo?>()) {
      return (data != null ? _i13.ProductInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.Relay?>()) {
      return (data != null ? _i14.Relay.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.RelayAction?>()) {
      return (data != null ? _i15.RelayAction.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.RelayEvent?>()) {
      return (data != null ? _i16.RelayEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.RelayRule?>()) {
      return (data != null ? _i17.RelayRule.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.RelayState?>()) {
      return (data != null ? _i18.RelayState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.RelayTrigger?>()) {
      return (data != null ? _i19.RelayTrigger.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.RelayTriggerSource?>()) {
      return (data != null ? _i20.RelayTriggerSource.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i21.Settings?>()) {
      return (data != null ? _i21.Settings.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.SmtpTestResult?>()) {
      return (data != null ? _i22.SmtpTestResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.TimeInfo?>()) {
      return (data != null ? _i23.TimeInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.TimeOperationResult?>()) {
      return (data != null ? _i24.TimeOperationResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.ValueHolder?>()) {
      return (data != null ? _i25.ValueHolder.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.VoltageReading?>()) {
      return (data != null ? _i26.VoltageReading.fromJson(data) : null) as T;
    }
    if (t == List<_i17.RelayRule>) {
      return (data as List).map((e) => deserialize<_i17.RelayRule>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i17.RelayRule>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i17.RelayRule>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Set<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toSet() as T;
    }
    if (t == _i1.getType<Set<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toSet()
              : null)
          as T;
    }
    if (t == List<_i27.PingMessage>) {
      return (data as List)
              .map((e) => deserialize<_i27.PingMessage>(e))
              .toList()
          as T;
    }
    if (t == List<_i28.PortForward>) {
      return (data as List)
              .map((e) => deserialize<_i28.PortForward>(e))
              .toList()
          as T;
    }
    if (t == List<_i29.PortForwardTrafficStats>) {
      return (data as List)
              .map((e) => deserialize<_i29.PortForwardTrafficStats>(e))
              .toList()
          as T;
    }
    if (t == List<_i30.RelayEvent>) {
      return (data as List).map((e) => deserialize<_i30.RelayEvent>(e)).toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == _i1.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i31.Relay>) {
      return (data as List).map((e) => deserialize<_i31.Relay>(e)).toList()
          as T;
    }
    if (t == List<_i32.VoltageReading>) {
      return (data as List)
              .map((e) => deserialize<_i32.VoltageReading>(e))
              .toList()
          as T;
    }
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i3.AuthResponse => 'AuthResponse',
      _i4.IoxNetOperationResult => 'IoxNetOperationResult',
      _i5.IoxNetStatus => 'IoxNetStatus',
      _i6.PingInequality => 'PingInequality',
      _i7.PingMessage => 'PingMessage',
      _i8.PortForward => 'PortForward',
      _i9.PortForwardProtocol => 'PortForwardProtocol',
      _i10.PortForwardServiceStatusDto => 'PortForwardServiceStatusDto',
      _i11.PortForwardTestResultDto => 'PortForwardTestResultDto',
      _i12.PortForwardTrafficStats => 'PortForwardTrafficStats',
      _i13.ProductInfo => 'ProductInfo',
      _i14.Relay => 'Relay',
      _i15.RelayAction => 'RelayAction',
      _i16.RelayEvent => 'RelayEvent',
      _i17.RelayRule => 'RelayRule',
      _i18.RelayState => 'RelayState',
      _i19.RelayTrigger => 'RelayTrigger',
      _i20.RelayTriggerSource => 'RelayTriggerSource',
      _i21.Settings => 'Settings',
      _i22.SmtpTestResult => 'SmtpTestResult',
      _i23.TimeInfo => 'TimeInfo',
      _i24.TimeOperationResult => 'TimeOperationResult',
      _i25.ValueHolder => 'ValueHolder',
      _i26.VoltageReading => 'VoltageReading',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'iox_relay_mini.',
        '',
      );
    }

    switch (data) {
      case _i3.AuthResponse():
        return 'AuthResponse';
      case _i4.IoxNetOperationResult():
        return 'IoxNetOperationResult';
      case _i5.IoxNetStatus():
        return 'IoxNetStatus';
      case _i6.PingInequality():
        return 'PingInequality';
      case _i7.PingMessage():
        return 'PingMessage';
      case _i8.PortForward():
        return 'PortForward';
      case _i9.PortForwardProtocol():
        return 'PortForwardProtocol';
      case _i10.PortForwardServiceStatusDto():
        return 'PortForwardServiceStatusDto';
      case _i11.PortForwardTestResultDto():
        return 'PortForwardTestResultDto';
      case _i12.PortForwardTrafficStats():
        return 'PortForwardTrafficStats';
      case _i13.ProductInfo():
        return 'ProductInfo';
      case _i14.Relay():
        return 'Relay';
      case _i15.RelayAction():
        return 'RelayAction';
      case _i16.RelayEvent():
        return 'RelayEvent';
      case _i17.RelayRule():
        return 'RelayRule';
      case _i18.RelayState():
        return 'RelayState';
      case _i19.RelayTrigger():
        return 'RelayTrigger';
      case _i20.RelayTriggerSource():
        return 'RelayTriggerSource';
      case _i21.Settings():
        return 'Settings';
      case _i22.SmtpTestResult():
        return 'SmtpTestResult';
      case _i23.TimeInfo():
        return 'TimeInfo';
      case _i24.TimeOperationResult():
        return 'TimeOperationResult';
      case _i25.ValueHolder():
        return 'ValueHolder';
      case _i26.VoltageReading():
        return 'VoltageReading';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AuthResponse') {
      return deserialize<_i3.AuthResponse>(data['data']);
    }
    if (dataClassName == 'IoxNetOperationResult') {
      return deserialize<_i4.IoxNetOperationResult>(data['data']);
    }
    if (dataClassName == 'IoxNetStatus') {
      return deserialize<_i5.IoxNetStatus>(data['data']);
    }
    if (dataClassName == 'PingInequality') {
      return deserialize<_i6.PingInequality>(data['data']);
    }
    if (dataClassName == 'PingMessage') {
      return deserialize<_i7.PingMessage>(data['data']);
    }
    if (dataClassName == 'PortForward') {
      return deserialize<_i8.PortForward>(data['data']);
    }
    if (dataClassName == 'PortForwardProtocol') {
      return deserialize<_i9.PortForwardProtocol>(data['data']);
    }
    if (dataClassName == 'PortForwardServiceStatusDto') {
      return deserialize<_i10.PortForwardServiceStatusDto>(data['data']);
    }
    if (dataClassName == 'PortForwardTestResultDto') {
      return deserialize<_i11.PortForwardTestResultDto>(data['data']);
    }
    if (dataClassName == 'PortForwardTrafficStats') {
      return deserialize<_i12.PortForwardTrafficStats>(data['data']);
    }
    if (dataClassName == 'ProductInfo') {
      return deserialize<_i13.ProductInfo>(data['data']);
    }
    if (dataClassName == 'Relay') {
      return deserialize<_i14.Relay>(data['data']);
    }
    if (dataClassName == 'RelayAction') {
      return deserialize<_i15.RelayAction>(data['data']);
    }
    if (dataClassName == 'RelayEvent') {
      return deserialize<_i16.RelayEvent>(data['data']);
    }
    if (dataClassName == 'RelayRule') {
      return deserialize<_i17.RelayRule>(data['data']);
    }
    if (dataClassName == 'RelayState') {
      return deserialize<_i18.RelayState>(data['data']);
    }
    if (dataClassName == 'RelayTrigger') {
      return deserialize<_i19.RelayTrigger>(data['data']);
    }
    if (dataClassName == 'RelayTriggerSource') {
      return deserialize<_i20.RelayTriggerSource>(data['data']);
    }
    if (dataClassName == 'Settings') {
      return deserialize<_i21.Settings>(data['data']);
    }
    if (dataClassName == 'SmtpTestResult') {
      return deserialize<_i22.SmtpTestResult>(data['data']);
    }
    if (dataClassName == 'TimeInfo') {
      return deserialize<_i23.TimeInfo>(data['data']);
    }
    if (dataClassName == 'TimeOperationResult') {
      return deserialize<_i24.TimeOperationResult>(data['data']);
    }
    if (dataClassName == 'ValueHolder') {
      return deserialize<_i25.ValueHolder>(data['data']);
    }
    if (dataClassName == 'VoltageReading') {
      return deserialize<_i26.VoltageReading>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'iox_relay_mini';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i2.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
