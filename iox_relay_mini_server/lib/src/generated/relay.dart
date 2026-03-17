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
import 'relay_state_enum.dart' as _i2;
import 'relay_rule.dart' as _i3;
import 'package:iox_relay_mini_server/src/generated/protocol.dart' as _i4;

abstract class Relay
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  Relay._({
    this.id,
    required this.relayNumber,
    required this.name,
    _i2.RelayState? state,
    required this.gpioPin,
    bool? showCycleOption,
    bool? showOnOffOption,
    bool? showOnHomeScreen,
    int? cycleDurationSec,
    bool? redIsEnergized,
    String? onText,
    String? offText,
    _i2.RelayState? defaultRelayState,
    String? cycleButtonLabel,
    String? turnOnButtonLabel,
    String? turnOffButtonLabel,
    this.rules,
  }) : state = state ?? _i2.RelayState.deEnergized,
       showCycleOption = showCycleOption ?? true,
       showOnOffOption = showOnOffOption ?? false,
       showOnHomeScreen = showOnHomeScreen ?? true,
       cycleDurationSec = cycleDurationSec ?? 30,
       redIsEnergized = redIsEnergized ?? true,
       onText = onText ?? 'On',
       offText = offText ?? 'Off',
       defaultRelayState = defaultRelayState ?? _i2.RelayState.deEnergized,
       cycleButtonLabel = cycleButtonLabel ?? 'Cycle Relay',
       turnOnButtonLabel = turnOnButtonLabel ?? 'Turn Equipment On',
       turnOffButtonLabel = turnOffButtonLabel ?? 'Turn Equipment Off';

  factory Relay({
    int? id,
    required int relayNumber,
    required String name,
    _i2.RelayState? state,
    required int gpioPin,
    bool? showCycleOption,
    bool? showOnOffOption,
    bool? showOnHomeScreen,
    int? cycleDurationSec,
    bool? redIsEnergized,
    String? onText,
    String? offText,
    _i2.RelayState? defaultRelayState,
    String? cycleButtonLabel,
    String? turnOnButtonLabel,
    String? turnOffButtonLabel,
    List<_i3.RelayRule>? rules,
  }) = _RelayImpl;

  factory Relay.fromJson(Map<String, dynamic> jsonSerialization) {
    return Relay(
      id: jsonSerialization['id'] as int?,
      relayNumber: jsonSerialization['relayNumber'] as int,
      name: jsonSerialization['name'] as String,
      state: jsonSerialization['state'] == null
          ? null
          : _i2.RelayState.fromJson((jsonSerialization['state'] as String)),
      gpioPin: jsonSerialization['gpioPin'] as int,
      showCycleOption: jsonSerialization['showCycleOption'] as bool?,
      showOnOffOption: jsonSerialization['showOnOffOption'] as bool?,
      showOnHomeScreen: jsonSerialization['showOnHomeScreen'] as bool?,
      cycleDurationSec: jsonSerialization['cycleDurationSec'] as int?,
      redIsEnergized: jsonSerialization['redIsEnergized'] as bool?,
      onText: jsonSerialization['onText'] as String?,
      offText: jsonSerialization['offText'] as String?,
      defaultRelayState: jsonSerialization['defaultRelayState'] == null
          ? null
          : _i2.RelayState.fromJson(
              (jsonSerialization['defaultRelayState'] as String),
            ),
      cycleButtonLabel: jsonSerialization['cycleButtonLabel'] as String?,
      turnOnButtonLabel: jsonSerialization['turnOnButtonLabel'] as String?,
      turnOffButtonLabel: jsonSerialization['turnOffButtonLabel'] as String?,
      rules: jsonSerialization['rules'] == null
          ? null
          : _i4.Protocol().deserialize<List<_i3.RelayRule>>(
              jsonSerialization['rules'],
            ),
    );
  }

  int? id;

  int relayNumber;

  String name;

  _i2.RelayState state;

  int gpioPin;

  bool showCycleOption;

  bool showOnOffOption;

  bool showOnHomeScreen;

  int cycleDurationSec;

  bool redIsEnergized;

  String onText;

  String offText;

  _i2.RelayState defaultRelayState;

  String? cycleButtonLabel;

  String? turnOnButtonLabel;

  String? turnOffButtonLabel;

  List<_i3.RelayRule>? rules;

  /// Returns a shallow copy of this [Relay]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Relay copyWith({
    int? id,
    int? relayNumber,
    String? name,
    _i2.RelayState? state,
    int? gpioPin,
    bool? showCycleOption,
    bool? showOnOffOption,
    bool? showOnHomeScreen,
    int? cycleDurationSec,
    bool? redIsEnergized,
    String? onText,
    String? offText,
    _i2.RelayState? defaultRelayState,
    String? cycleButtonLabel,
    String? turnOnButtonLabel,
    String? turnOffButtonLabel,
    List<_i3.RelayRule>? rules,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Relay',
      if (id != null) 'id': id,
      'relayNumber': relayNumber,
      'name': name,
      'state': state.toJson(),
      'gpioPin': gpioPin,
      'showCycleOption': showCycleOption,
      'showOnOffOption': showOnOffOption,
      'showOnHomeScreen': showOnHomeScreen,
      'cycleDurationSec': cycleDurationSec,
      'redIsEnergized': redIsEnergized,
      'onText': onText,
      'offText': offText,
      'defaultRelayState': defaultRelayState.toJson(),
      if (cycleButtonLabel != null) 'cycleButtonLabel': cycleButtonLabel,
      if (turnOnButtonLabel != null) 'turnOnButtonLabel': turnOnButtonLabel,
      if (turnOffButtonLabel != null) 'turnOffButtonLabel': turnOffButtonLabel,
      if (rules != null) 'rules': rules?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Relay',
      if (id != null) 'id': id,
      'relayNumber': relayNumber,
      'name': name,
      'state': state.toJson(),
      'gpioPin': gpioPin,
      'showCycleOption': showCycleOption,
      'showOnOffOption': showOnOffOption,
      'showOnHomeScreen': showOnHomeScreen,
      'cycleDurationSec': cycleDurationSec,
      'redIsEnergized': redIsEnergized,
      'onText': onText,
      'offText': offText,
      'defaultRelayState': defaultRelayState.toJson(),
      if (cycleButtonLabel != null) 'cycleButtonLabel': cycleButtonLabel,
      if (turnOnButtonLabel != null) 'turnOnButtonLabel': turnOnButtonLabel,
      if (turnOffButtonLabel != null) 'turnOffButtonLabel': turnOffButtonLabel,
      if (rules != null)
        'rules': rules?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RelayImpl extends Relay {
  _RelayImpl({
    int? id,
    required int relayNumber,
    required String name,
    _i2.RelayState? state,
    required int gpioPin,
    bool? showCycleOption,
    bool? showOnOffOption,
    bool? showOnHomeScreen,
    int? cycleDurationSec,
    bool? redIsEnergized,
    String? onText,
    String? offText,
    _i2.RelayState? defaultRelayState,
    String? cycleButtonLabel,
    String? turnOnButtonLabel,
    String? turnOffButtonLabel,
    List<_i3.RelayRule>? rules,
  }) : super._(
         id: id,
         relayNumber: relayNumber,
         name: name,
         state: state,
         gpioPin: gpioPin,
         showCycleOption: showCycleOption,
         showOnOffOption: showOnOffOption,
         showOnHomeScreen: showOnHomeScreen,
         cycleDurationSec: cycleDurationSec,
         redIsEnergized: redIsEnergized,
         onText: onText,
         offText: offText,
         defaultRelayState: defaultRelayState,
         cycleButtonLabel: cycleButtonLabel,
         turnOnButtonLabel: turnOnButtonLabel,
         turnOffButtonLabel: turnOffButtonLabel,
         rules: rules,
       );

  /// Returns a shallow copy of this [Relay]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Relay copyWith({
    Object? id = _Undefined,
    int? relayNumber,
    String? name,
    _i2.RelayState? state,
    int? gpioPin,
    bool? showCycleOption,
    bool? showOnOffOption,
    bool? showOnHomeScreen,
    int? cycleDurationSec,
    bool? redIsEnergized,
    String? onText,
    String? offText,
    _i2.RelayState? defaultRelayState,
    Object? cycleButtonLabel = _Undefined,
    Object? turnOnButtonLabel = _Undefined,
    Object? turnOffButtonLabel = _Undefined,
    Object? rules = _Undefined,
  }) {
    return Relay(
      id: id is int? ? id : this.id,
      relayNumber: relayNumber ?? this.relayNumber,
      name: name ?? this.name,
      state: state ?? this.state,
      gpioPin: gpioPin ?? this.gpioPin,
      showCycleOption: showCycleOption ?? this.showCycleOption,
      showOnOffOption: showOnOffOption ?? this.showOnOffOption,
      showOnHomeScreen: showOnHomeScreen ?? this.showOnHomeScreen,
      cycleDurationSec: cycleDurationSec ?? this.cycleDurationSec,
      redIsEnergized: redIsEnergized ?? this.redIsEnergized,
      onText: onText ?? this.onText,
      offText: offText ?? this.offText,
      defaultRelayState: defaultRelayState ?? this.defaultRelayState,
      cycleButtonLabel: cycleButtonLabel is String?
          ? cycleButtonLabel
          : this.cycleButtonLabel,
      turnOnButtonLabel: turnOnButtonLabel is String?
          ? turnOnButtonLabel
          : this.turnOnButtonLabel,
      turnOffButtonLabel: turnOffButtonLabel is String?
          ? turnOffButtonLabel
          : this.turnOffButtonLabel,
      rules: rules is List<_i3.RelayRule>?
          ? rules
          : this.rules?.map((e0) => e0.copyWith()).toList(),
    );
  }
}
