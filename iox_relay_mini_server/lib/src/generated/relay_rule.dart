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
import 'relay_action_enum.dart' as _i2;
import 'relay_trigger_enum.dart' as _i3;
import 'ping_inequality_enum.dart' as _i4;
import 'package:iox_relay_mini_server/src/generated/protocol.dart' as _i5;

abstract class RelayRule
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RelayRule._({
    this.id,
    this.relayId,
    _i2.RelayAction? action,
    _i3.RelayTrigger? trigger,
    int? hour,
    int? minute,
    int? weekDay,
    bool? disabled,
    this.days,
    _i4.PingInequality? pingInequality,
    String? pingAddress1,
    String? pingAddress2,
    int? pingFrequency,
    int? pingFailuresBeforeAction,
    required this.pingWaitAfterActionSeconds,
    required this.retryCount,
  }) : action = action ?? _i2.RelayAction.energize,
       trigger = trigger ?? _i3.RelayTrigger.daily,
       hour = hour ?? 0,
       minute = minute ?? 0,
       weekDay = weekDay ?? 0,
       disabled = disabled ?? false,
       pingInequality = pingInequality ?? _i4.PingInequality.single,
       pingAddress1 = pingAddress1 ?? '',
       pingAddress2 = pingAddress2 ?? '',
       pingFrequency = pingFrequency ?? 30,
       pingFailuresBeforeAction = pingFailuresBeforeAction ?? 10;

  factory RelayRule({
    int? id,
    int? relayId,
    _i2.RelayAction? action,
    _i3.RelayTrigger? trigger,
    int? hour,
    int? minute,
    int? weekDay,
    bool? disabled,
    Set<int>? days,
    _i4.PingInequality? pingInequality,
    String? pingAddress1,
    String? pingAddress2,
    int? pingFrequency,
    int? pingFailuresBeforeAction,
    required int pingWaitAfterActionSeconds,
    required int retryCount,
  }) = _RelayRuleImpl;

  factory RelayRule.fromJson(Map<String, dynamic> jsonSerialization) {
    return RelayRule(
      id: jsonSerialization['id'] as int?,
      relayId: jsonSerialization['relayId'] as int?,
      action: jsonSerialization['action'] == null
          ? null
          : _i2.RelayAction.fromJson((jsonSerialization['action'] as String)),
      trigger: jsonSerialization['trigger'] == null
          ? null
          : _i3.RelayTrigger.fromJson((jsonSerialization['trigger'] as String)),
      hour: jsonSerialization['hour'] as int?,
      minute: jsonSerialization['minute'] as int?,
      weekDay: jsonSerialization['weekDay'] as int?,
      disabled: jsonSerialization['disabled'] as bool?,
      days: jsonSerialization['days'] == null
          ? null
          : _i5.Protocol().deserialize<Set<int>>(jsonSerialization['days']),
      pingInequality: jsonSerialization['pingInequality'] == null
          ? null
          : _i4.PingInequality.fromJson(
              (jsonSerialization['pingInequality'] as String),
            ),
      pingAddress1: jsonSerialization['pingAddress1'] as String?,
      pingAddress2: jsonSerialization['pingAddress2'] as String?,
      pingFrequency: jsonSerialization['pingFrequency'] as int?,
      pingFailuresBeforeAction:
          jsonSerialization['pingFailuresBeforeAction'] as int?,
      pingWaitAfterActionSeconds:
          jsonSerialization['pingWaitAfterActionSeconds'] as int,
      retryCount: jsonSerialization['retryCount'] as int,
    );
  }

  int? id;

  int? relayId;

  _i2.RelayAction action;

  _i3.RelayTrigger trigger;

  int hour;

  int minute;

  int weekDay;

  bool disabled;

  Set<int>? days;

  _i4.PingInequality pingInequality;

  String pingAddress1;

  String pingAddress2;

  int pingFrequency;

  int pingFailuresBeforeAction;

  int pingWaitAfterActionSeconds;

  int retryCount;

  /// Returns a shallow copy of this [RelayRule]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RelayRule copyWith({
    int? id,
    int? relayId,
    _i2.RelayAction? action,
    _i3.RelayTrigger? trigger,
    int? hour,
    int? minute,
    int? weekDay,
    bool? disabled,
    Set<int>? days,
    _i4.PingInequality? pingInequality,
    String? pingAddress1,
    String? pingAddress2,
    int? pingFrequency,
    int? pingFailuresBeforeAction,
    int? pingWaitAfterActionSeconds,
    int? retryCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RelayRule',
      if (id != null) 'id': id,
      if (relayId != null) 'relayId': relayId,
      'action': action.toJson(),
      'trigger': trigger.toJson(),
      'hour': hour,
      'minute': minute,
      'weekDay': weekDay,
      'disabled': disabled,
      if (days != null) 'days': days?.toJson(),
      'pingInequality': pingInequality.toJson(),
      'pingAddress1': pingAddress1,
      'pingAddress2': pingAddress2,
      'pingFrequency': pingFrequency,
      'pingFailuresBeforeAction': pingFailuresBeforeAction,
      'pingWaitAfterActionSeconds': pingWaitAfterActionSeconds,
      'retryCount': retryCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RelayRule',
      if (id != null) 'id': id,
      if (relayId != null) 'relayId': relayId,
      'action': action.toJson(),
      'trigger': trigger.toJson(),
      'hour': hour,
      'minute': minute,
      'weekDay': weekDay,
      'disabled': disabled,
      if (days != null) 'days': days?.toJson(),
      'pingInequality': pingInequality.toJson(),
      'pingAddress1': pingAddress1,
      'pingAddress2': pingAddress2,
      'pingFrequency': pingFrequency,
      'pingFailuresBeforeAction': pingFailuresBeforeAction,
      'pingWaitAfterActionSeconds': pingWaitAfterActionSeconds,
      'retryCount': retryCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RelayRuleImpl extends RelayRule {
  _RelayRuleImpl({
    int? id,
    int? relayId,
    _i2.RelayAction? action,
    _i3.RelayTrigger? trigger,
    int? hour,
    int? minute,
    int? weekDay,
    bool? disabled,
    Set<int>? days,
    _i4.PingInequality? pingInequality,
    String? pingAddress1,
    String? pingAddress2,
    int? pingFrequency,
    int? pingFailuresBeforeAction,
    required int pingWaitAfterActionSeconds,
    required int retryCount,
  }) : super._(
         id: id,
         relayId: relayId,
         action: action,
         trigger: trigger,
         hour: hour,
         minute: minute,
         weekDay: weekDay,
         disabled: disabled,
         days: days,
         pingInequality: pingInequality,
         pingAddress1: pingAddress1,
         pingAddress2: pingAddress2,
         pingFrequency: pingFrequency,
         pingFailuresBeforeAction: pingFailuresBeforeAction,
         pingWaitAfterActionSeconds: pingWaitAfterActionSeconds,
         retryCount: retryCount,
       );

  /// Returns a shallow copy of this [RelayRule]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RelayRule copyWith({
    Object? id = _Undefined,
    Object? relayId = _Undefined,
    _i2.RelayAction? action,
    _i3.RelayTrigger? trigger,
    int? hour,
    int? minute,
    int? weekDay,
    bool? disabled,
    Object? days = _Undefined,
    _i4.PingInequality? pingInequality,
    String? pingAddress1,
    String? pingAddress2,
    int? pingFrequency,
    int? pingFailuresBeforeAction,
    int? pingWaitAfterActionSeconds,
    int? retryCount,
  }) {
    return RelayRule(
      id: id is int? ? id : this.id,
      relayId: relayId is int? ? relayId : this.relayId,
      action: action ?? this.action,
      trigger: trigger ?? this.trigger,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekDay: weekDay ?? this.weekDay,
      disabled: disabled ?? this.disabled,
      days: days is Set<int>? ? days : this.days?.map((e0) => e0).toSet(),
      pingInequality: pingInequality ?? this.pingInequality,
      pingAddress1: pingAddress1 ?? this.pingAddress1,
      pingAddress2: pingAddress2 ?? this.pingAddress2,
      pingFrequency: pingFrequency ?? this.pingFrequency,
      pingFailuresBeforeAction:
          pingFailuresBeforeAction ?? this.pingFailuresBeforeAction,
      pingWaitAfterActionSeconds:
          pingWaitAfterActionSeconds ?? this.pingWaitAfterActionSeconds,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}
