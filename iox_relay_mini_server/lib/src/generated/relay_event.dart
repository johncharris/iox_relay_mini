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
import 'relay_rule.dart' as _i2;
import 'relay_state_enum.dart' as _i3;
import 'relay_trigger_source.dart' as _i4;
import 'package:iox_relay_mini_server/src/generated/protocol.dart' as _i5;

abstract class RelayEvent
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RelayEvent._({
    this.id,
    this.rule,
    required this.timestamp,
    required this.state,
    required this.triggerSource,
    required this.relayId,
    this.reason,
  });

  factory RelayEvent({
    int? id,
    _i2.RelayRule? rule,
    required DateTime timestamp,
    required _i3.RelayState state,
    required _i4.RelayTriggerSource triggerSource,
    required int relayId,
    String? reason,
  }) = _RelayEventImpl;

  factory RelayEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return RelayEvent(
      id: jsonSerialization['id'] as int?,
      rule: jsonSerialization['rule'] == null
          ? null
          : _i5.Protocol().deserialize<_i2.RelayRule>(
              jsonSerialization['rule'],
            ),
      timestamp: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      state: _i3.RelayState.fromJson((jsonSerialization['state'] as String)),
      triggerSource: _i4.RelayTriggerSource.fromJson(
        (jsonSerialization['triggerSource'] as String),
      ),
      relayId: jsonSerialization['relayId'] as int,
      reason: jsonSerialization['reason'] as String?,
    );
  }

  int? id;

  _i2.RelayRule? rule;

  DateTime timestamp;

  _i3.RelayState state;

  _i4.RelayTriggerSource triggerSource;

  int relayId;

  String? reason;

  /// Returns a shallow copy of this [RelayEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RelayEvent copyWith({
    int? id,
    _i2.RelayRule? rule,
    DateTime? timestamp,
    _i3.RelayState? state,
    _i4.RelayTriggerSource? triggerSource,
    int? relayId,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RelayEvent',
      if (id != null) 'id': id,
      if (rule != null) 'rule': rule?.toJson(),
      'timestamp': timestamp.toJson(),
      'state': state.toJson(),
      'triggerSource': triggerSource.toJson(),
      'relayId': relayId,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RelayEvent',
      if (id != null) 'id': id,
      if (rule != null) 'rule': rule?.toJsonForProtocol(),
      'timestamp': timestamp.toJson(),
      'state': state.toJson(),
      'triggerSource': triggerSource.toJson(),
      'relayId': relayId,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RelayEventImpl extends RelayEvent {
  _RelayEventImpl({
    int? id,
    _i2.RelayRule? rule,
    required DateTime timestamp,
    required _i3.RelayState state,
    required _i4.RelayTriggerSource triggerSource,
    required int relayId,
    String? reason,
  }) : super._(
         id: id,
         rule: rule,
         timestamp: timestamp,
         state: state,
         triggerSource: triggerSource,
         relayId: relayId,
         reason: reason,
       );

  /// Returns a shallow copy of this [RelayEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RelayEvent copyWith({
    Object? id = _Undefined,
    Object? rule = _Undefined,
    DateTime? timestamp,
    _i3.RelayState? state,
    _i4.RelayTriggerSource? triggerSource,
    int? relayId,
    Object? reason = _Undefined,
  }) {
    return RelayEvent(
      id: id is int? ? id : this.id,
      rule: rule is _i2.RelayRule? ? rule : this.rule?.copyWith(),
      timestamp: timestamp ?? this.timestamp,
      state: state ?? this.state,
      triggerSource: triggerSource ?? this.triggerSource,
      relayId: relayId ?? this.relayId,
      reason: reason is String? ? reason : this.reason,
    );
  }
}
