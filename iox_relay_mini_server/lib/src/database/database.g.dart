// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $RelaysTable extends Relays with TableInfo<$RelaysTable, Relay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _relayNumberMeta = const VerificationMeta(
    'relayNumber',
  );
  @override
  late final GeneratedColumn<int> relayNumber = GeneratedColumn<int>(
    'relay_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<int> state = GeneratedColumn<int>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _gpioPinMeta = const VerificationMeta(
    'gpioPin',
  );
  @override
  late final GeneratedColumn<int> gpioPin = GeneratedColumn<int>(
    'gpio_pin',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _showCycleOptionMeta = const VerificationMeta(
    'showCycleOption',
  );
  @override
  late final GeneratedColumn<bool> showCycleOption = GeneratedColumn<bool>(
    'show_cycle_option',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_cycle_option" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showOnOffOptionMeta = const VerificationMeta(
    'showOnOffOption',
  );
  @override
  late final GeneratedColumn<bool> showOnOffOption = GeneratedColumn<bool>(
    'show_on_off_option',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_on_off_option" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _showOnHomeScreenMeta = const VerificationMeta(
    'showOnHomeScreen',
  );
  @override
  late final GeneratedColumn<bool> showOnHomeScreen = GeneratedColumn<bool>(
    'show_on_home_screen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_on_home_screen" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _cycleDurationSecMeta = const VerificationMeta(
    'cycleDurationSec',
  );
  @override
  late final GeneratedColumn<int> cycleDurationSec = GeneratedColumn<int>(
    'cycle_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _redIsEnergizedMeta = const VerificationMeta(
    'redIsEnergized',
  );
  @override
  late final GeneratedColumn<bool> redIsEnergized = GeneratedColumn<bool>(
    'red_is_energized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("red_is_energized" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _onTextMeta = const VerificationMeta('onText');
  @override
  late final GeneratedColumn<String> onText = GeneratedColumn<String>(
    'on_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('On'),
  );
  static const VerificationMeta _offTextMeta = const VerificationMeta(
    'offText',
  );
  @override
  late final GeneratedColumn<String> offText = GeneratedColumn<String>(
    'off_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Off'),
  );
  static const VerificationMeta _defaultRelayStateMeta = const VerificationMeta(
    'defaultRelayState',
  );
  @override
  late final GeneratedColumn<int> defaultRelayState = GeneratedColumn<int>(
    'default_relay_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cycleButtonLabelMeta = const VerificationMeta(
    'cycleButtonLabel',
  );
  @override
  late final GeneratedColumn<String> cycleButtonLabel = GeneratedColumn<String>(
    'cycle_button_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _turnOnButtonLabelMeta = const VerificationMeta(
    'turnOnButtonLabel',
  );
  @override
  late final GeneratedColumn<String> turnOnButtonLabel =
      GeneratedColumn<String>(
        'turn_on_button_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _turnOffButtonLabelMeta =
      const VerificationMeta('turnOffButtonLabel');
  @override
  late final GeneratedColumn<String> turnOffButtonLabel =
      GeneratedColumn<String>(
        'turn_off_button_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relayNumber,
    name,
    state,
    gpioPin,
    showCycleOption,
    showOnOffOption,
    showOnHomeScreen,
    cycleDurationSec,
    redIsEnergized,
    onText,
    offText,
    defaultRelayState,
    cycleButtonLabel,
    turnOnButtonLabel,
    turnOffButtonLabel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relays';
  @override
  VerificationContext validateIntegrity(
    Insertable<Relay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('relay_number')) {
      context.handle(
        _relayNumberMeta,
        relayNumber.isAcceptableOrUnknown(
          data['relay_number']!,
          _relayNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relayNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('gpio_pin')) {
      context.handle(
        _gpioPinMeta,
        gpioPin.isAcceptableOrUnknown(data['gpio_pin']!, _gpioPinMeta),
      );
    } else if (isInserting) {
      context.missing(_gpioPinMeta);
    }
    if (data.containsKey('show_cycle_option')) {
      context.handle(
        _showCycleOptionMeta,
        showCycleOption.isAcceptableOrUnknown(
          data['show_cycle_option']!,
          _showCycleOptionMeta,
        ),
      );
    }
    if (data.containsKey('show_on_off_option')) {
      context.handle(
        _showOnOffOptionMeta,
        showOnOffOption.isAcceptableOrUnknown(
          data['show_on_off_option']!,
          _showOnOffOptionMeta,
        ),
      );
    }
    if (data.containsKey('show_on_home_screen')) {
      context.handle(
        _showOnHomeScreenMeta,
        showOnHomeScreen.isAcceptableOrUnknown(
          data['show_on_home_screen']!,
          _showOnHomeScreenMeta,
        ),
      );
    }
    if (data.containsKey('cycle_duration_sec')) {
      context.handle(
        _cycleDurationSecMeta,
        cycleDurationSec.isAcceptableOrUnknown(
          data['cycle_duration_sec']!,
          _cycleDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('red_is_energized')) {
      context.handle(
        _redIsEnergizedMeta,
        redIsEnergized.isAcceptableOrUnknown(
          data['red_is_energized']!,
          _redIsEnergizedMeta,
        ),
      );
    }
    if (data.containsKey('on_text')) {
      context.handle(
        _onTextMeta,
        onText.isAcceptableOrUnknown(data['on_text']!, _onTextMeta),
      );
    }
    if (data.containsKey('off_text')) {
      context.handle(
        _offTextMeta,
        offText.isAcceptableOrUnknown(data['off_text']!, _offTextMeta),
      );
    }
    if (data.containsKey('default_relay_state')) {
      context.handle(
        _defaultRelayStateMeta,
        defaultRelayState.isAcceptableOrUnknown(
          data['default_relay_state']!,
          _defaultRelayStateMeta,
        ),
      );
    }
    if (data.containsKey('cycle_button_label')) {
      context.handle(
        _cycleButtonLabelMeta,
        cycleButtonLabel.isAcceptableOrUnknown(
          data['cycle_button_label']!,
          _cycleButtonLabelMeta,
        ),
      );
    }
    if (data.containsKey('turn_on_button_label')) {
      context.handle(
        _turnOnButtonLabelMeta,
        turnOnButtonLabel.isAcceptableOrUnknown(
          data['turn_on_button_label']!,
          _turnOnButtonLabelMeta,
        ),
      );
    }
    if (data.containsKey('turn_off_button_label')) {
      context.handle(
        _turnOffButtonLabelMeta,
        turnOffButtonLabel.isAcceptableOrUnknown(
          data['turn_off_button_label']!,
          _turnOffButtonLabelMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Relay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Relay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      relayNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relay_number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state'],
      )!,
      gpioPin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gpio_pin'],
      )!,
      showCycleOption: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_cycle_option'],
      )!,
      showOnOffOption: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_on_off_option'],
      )!,
      showOnHomeScreen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_on_home_screen'],
      )!,
      cycleDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_duration_sec'],
      )!,
      redIsEnergized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}red_is_energized'],
      )!,
      onText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}on_text'],
      )!,
      offText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}off_text'],
      )!,
      defaultRelayState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_relay_state'],
      )!,
      cycleButtonLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_button_label'],
      ),
      turnOnButtonLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}turn_on_button_label'],
      ),
      turnOffButtonLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}turn_off_button_label'],
      ),
    );
  }

  @override
  $RelaysTable createAlias(String alias) {
    return $RelaysTable(attachedDatabase, alias);
  }
}

class Relay extends DataClass implements Insertable<Relay> {
  final int id;
  final int relayNumber;
  final String name;
  final int state;
  final int gpioPin;
  final bool showCycleOption;
  final bool showOnOffOption;
  final bool showOnHomeScreen;
  final int cycleDurationSec;
  final bool redIsEnergized;
  final String onText;
  final String offText;
  final int defaultRelayState;
  final String? cycleButtonLabel;
  final String? turnOnButtonLabel;
  final String? turnOffButtonLabel;
  const Relay({
    required this.id,
    required this.relayNumber,
    required this.name,
    required this.state,
    required this.gpioPin,
    required this.showCycleOption,
    required this.showOnOffOption,
    required this.showOnHomeScreen,
    required this.cycleDurationSec,
    required this.redIsEnergized,
    required this.onText,
    required this.offText,
    required this.defaultRelayState,
    this.cycleButtonLabel,
    this.turnOnButtonLabel,
    this.turnOffButtonLabel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['relay_number'] = Variable<int>(relayNumber);
    map['name'] = Variable<String>(name);
    map['state'] = Variable<int>(state);
    map['gpio_pin'] = Variable<int>(gpioPin);
    map['show_cycle_option'] = Variable<bool>(showCycleOption);
    map['show_on_off_option'] = Variable<bool>(showOnOffOption);
    map['show_on_home_screen'] = Variable<bool>(showOnHomeScreen);
    map['cycle_duration_sec'] = Variable<int>(cycleDurationSec);
    map['red_is_energized'] = Variable<bool>(redIsEnergized);
    map['on_text'] = Variable<String>(onText);
    map['off_text'] = Variable<String>(offText);
    map['default_relay_state'] = Variable<int>(defaultRelayState);
    if (!nullToAbsent || cycleButtonLabel != null) {
      map['cycle_button_label'] = Variable<String>(cycleButtonLabel);
    }
    if (!nullToAbsent || turnOnButtonLabel != null) {
      map['turn_on_button_label'] = Variable<String>(turnOnButtonLabel);
    }
    if (!nullToAbsent || turnOffButtonLabel != null) {
      map['turn_off_button_label'] = Variable<String>(turnOffButtonLabel);
    }
    return map;
  }

  RelaysCompanion toCompanion(bool nullToAbsent) {
    return RelaysCompanion(
      id: Value(id),
      relayNumber: Value(relayNumber),
      name: Value(name),
      state: Value(state),
      gpioPin: Value(gpioPin),
      showCycleOption: Value(showCycleOption),
      showOnOffOption: Value(showOnOffOption),
      showOnHomeScreen: Value(showOnHomeScreen),
      cycleDurationSec: Value(cycleDurationSec),
      redIsEnergized: Value(redIsEnergized),
      onText: Value(onText),
      offText: Value(offText),
      defaultRelayState: Value(defaultRelayState),
      cycleButtonLabel: cycleButtonLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleButtonLabel),
      turnOnButtonLabel: turnOnButtonLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(turnOnButtonLabel),
      turnOffButtonLabel: turnOffButtonLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(turnOffButtonLabel),
    );
  }

  factory Relay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Relay(
      id: serializer.fromJson<int>(json['id']),
      relayNumber: serializer.fromJson<int>(json['relayNumber']),
      name: serializer.fromJson<String>(json['name']),
      state: serializer.fromJson<int>(json['state']),
      gpioPin: serializer.fromJson<int>(json['gpioPin']),
      showCycleOption: serializer.fromJson<bool>(json['showCycleOption']),
      showOnOffOption: serializer.fromJson<bool>(json['showOnOffOption']),
      showOnHomeScreen: serializer.fromJson<bool>(json['showOnHomeScreen']),
      cycleDurationSec: serializer.fromJson<int>(json['cycleDurationSec']),
      redIsEnergized: serializer.fromJson<bool>(json['redIsEnergized']),
      onText: serializer.fromJson<String>(json['onText']),
      offText: serializer.fromJson<String>(json['offText']),
      defaultRelayState: serializer.fromJson<int>(json['defaultRelayState']),
      cycleButtonLabel: serializer.fromJson<String?>(json['cycleButtonLabel']),
      turnOnButtonLabel: serializer.fromJson<String?>(
        json['turnOnButtonLabel'],
      ),
      turnOffButtonLabel: serializer.fromJson<String?>(
        json['turnOffButtonLabel'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'relayNumber': serializer.toJson<int>(relayNumber),
      'name': serializer.toJson<String>(name),
      'state': serializer.toJson<int>(state),
      'gpioPin': serializer.toJson<int>(gpioPin),
      'showCycleOption': serializer.toJson<bool>(showCycleOption),
      'showOnOffOption': serializer.toJson<bool>(showOnOffOption),
      'showOnHomeScreen': serializer.toJson<bool>(showOnHomeScreen),
      'cycleDurationSec': serializer.toJson<int>(cycleDurationSec),
      'redIsEnergized': serializer.toJson<bool>(redIsEnergized),
      'onText': serializer.toJson<String>(onText),
      'offText': serializer.toJson<String>(offText),
      'defaultRelayState': serializer.toJson<int>(defaultRelayState),
      'cycleButtonLabel': serializer.toJson<String?>(cycleButtonLabel),
      'turnOnButtonLabel': serializer.toJson<String?>(turnOnButtonLabel),
      'turnOffButtonLabel': serializer.toJson<String?>(turnOffButtonLabel),
    };
  }

  Relay copyWith({
    int? id,
    int? relayNumber,
    String? name,
    int? state,
    int? gpioPin,
    bool? showCycleOption,
    bool? showOnOffOption,
    bool? showOnHomeScreen,
    int? cycleDurationSec,
    bool? redIsEnergized,
    String? onText,
    String? offText,
    int? defaultRelayState,
    Value<String?> cycleButtonLabel = const Value.absent(),
    Value<String?> turnOnButtonLabel = const Value.absent(),
    Value<String?> turnOffButtonLabel = const Value.absent(),
  }) => Relay(
    id: id ?? this.id,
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
    cycleButtonLabel: cycleButtonLabel.present
        ? cycleButtonLabel.value
        : this.cycleButtonLabel,
    turnOnButtonLabel: turnOnButtonLabel.present
        ? turnOnButtonLabel.value
        : this.turnOnButtonLabel,
    turnOffButtonLabel: turnOffButtonLabel.present
        ? turnOffButtonLabel.value
        : this.turnOffButtonLabel,
  );
  Relay copyWithCompanion(RelaysCompanion data) {
    return Relay(
      id: data.id.present ? data.id.value : this.id,
      relayNumber: data.relayNumber.present
          ? data.relayNumber.value
          : this.relayNumber,
      name: data.name.present ? data.name.value : this.name,
      state: data.state.present ? data.state.value : this.state,
      gpioPin: data.gpioPin.present ? data.gpioPin.value : this.gpioPin,
      showCycleOption: data.showCycleOption.present
          ? data.showCycleOption.value
          : this.showCycleOption,
      showOnOffOption: data.showOnOffOption.present
          ? data.showOnOffOption.value
          : this.showOnOffOption,
      showOnHomeScreen: data.showOnHomeScreen.present
          ? data.showOnHomeScreen.value
          : this.showOnHomeScreen,
      cycleDurationSec: data.cycleDurationSec.present
          ? data.cycleDurationSec.value
          : this.cycleDurationSec,
      redIsEnergized: data.redIsEnergized.present
          ? data.redIsEnergized.value
          : this.redIsEnergized,
      onText: data.onText.present ? data.onText.value : this.onText,
      offText: data.offText.present ? data.offText.value : this.offText,
      defaultRelayState: data.defaultRelayState.present
          ? data.defaultRelayState.value
          : this.defaultRelayState,
      cycleButtonLabel: data.cycleButtonLabel.present
          ? data.cycleButtonLabel.value
          : this.cycleButtonLabel,
      turnOnButtonLabel: data.turnOnButtonLabel.present
          ? data.turnOnButtonLabel.value
          : this.turnOnButtonLabel,
      turnOffButtonLabel: data.turnOffButtonLabel.present
          ? data.turnOffButtonLabel.value
          : this.turnOffButtonLabel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Relay(')
          ..write('id: $id, ')
          ..write('relayNumber: $relayNumber, ')
          ..write('name: $name, ')
          ..write('state: $state, ')
          ..write('gpioPin: $gpioPin, ')
          ..write('showCycleOption: $showCycleOption, ')
          ..write('showOnOffOption: $showOnOffOption, ')
          ..write('showOnHomeScreen: $showOnHomeScreen, ')
          ..write('cycleDurationSec: $cycleDurationSec, ')
          ..write('redIsEnergized: $redIsEnergized, ')
          ..write('onText: $onText, ')
          ..write('offText: $offText, ')
          ..write('defaultRelayState: $defaultRelayState, ')
          ..write('cycleButtonLabel: $cycleButtonLabel, ')
          ..write('turnOnButtonLabel: $turnOnButtonLabel, ')
          ..write('turnOffButtonLabel: $turnOffButtonLabel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    relayNumber,
    name,
    state,
    gpioPin,
    showCycleOption,
    showOnOffOption,
    showOnHomeScreen,
    cycleDurationSec,
    redIsEnergized,
    onText,
    offText,
    defaultRelayState,
    cycleButtonLabel,
    turnOnButtonLabel,
    turnOffButtonLabel,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Relay &&
          other.id == this.id &&
          other.relayNumber == this.relayNumber &&
          other.name == this.name &&
          other.state == this.state &&
          other.gpioPin == this.gpioPin &&
          other.showCycleOption == this.showCycleOption &&
          other.showOnOffOption == this.showOnOffOption &&
          other.showOnHomeScreen == this.showOnHomeScreen &&
          other.cycleDurationSec == this.cycleDurationSec &&
          other.redIsEnergized == this.redIsEnergized &&
          other.onText == this.onText &&
          other.offText == this.offText &&
          other.defaultRelayState == this.defaultRelayState &&
          other.cycleButtonLabel == this.cycleButtonLabel &&
          other.turnOnButtonLabel == this.turnOnButtonLabel &&
          other.turnOffButtonLabel == this.turnOffButtonLabel);
}

class RelaysCompanion extends UpdateCompanion<Relay> {
  final Value<int> id;
  final Value<int> relayNumber;
  final Value<String> name;
  final Value<int> state;
  final Value<int> gpioPin;
  final Value<bool> showCycleOption;
  final Value<bool> showOnOffOption;
  final Value<bool> showOnHomeScreen;
  final Value<int> cycleDurationSec;
  final Value<bool> redIsEnergized;
  final Value<String> onText;
  final Value<String> offText;
  final Value<int> defaultRelayState;
  final Value<String?> cycleButtonLabel;
  final Value<String?> turnOnButtonLabel;
  final Value<String?> turnOffButtonLabel;
  const RelaysCompanion({
    this.id = const Value.absent(),
    this.relayNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.state = const Value.absent(),
    this.gpioPin = const Value.absent(),
    this.showCycleOption = const Value.absent(),
    this.showOnOffOption = const Value.absent(),
    this.showOnHomeScreen = const Value.absent(),
    this.cycleDurationSec = const Value.absent(),
    this.redIsEnergized = const Value.absent(),
    this.onText = const Value.absent(),
    this.offText = const Value.absent(),
    this.defaultRelayState = const Value.absent(),
    this.cycleButtonLabel = const Value.absent(),
    this.turnOnButtonLabel = const Value.absent(),
    this.turnOffButtonLabel = const Value.absent(),
  });
  RelaysCompanion.insert({
    this.id = const Value.absent(),
    required int relayNumber,
    required String name,
    this.state = const Value.absent(),
    required int gpioPin,
    this.showCycleOption = const Value.absent(),
    this.showOnOffOption = const Value.absent(),
    this.showOnHomeScreen = const Value.absent(),
    this.cycleDurationSec = const Value.absent(),
    this.redIsEnergized = const Value.absent(),
    this.onText = const Value.absent(),
    this.offText = const Value.absent(),
    this.defaultRelayState = const Value.absent(),
    this.cycleButtonLabel = const Value.absent(),
    this.turnOnButtonLabel = const Value.absent(),
    this.turnOffButtonLabel = const Value.absent(),
  }) : relayNumber = Value(relayNumber),
       name = Value(name),
       gpioPin = Value(gpioPin);
  static Insertable<Relay> custom({
    Expression<int>? id,
    Expression<int>? relayNumber,
    Expression<String>? name,
    Expression<int>? state,
    Expression<int>? gpioPin,
    Expression<bool>? showCycleOption,
    Expression<bool>? showOnOffOption,
    Expression<bool>? showOnHomeScreen,
    Expression<int>? cycleDurationSec,
    Expression<bool>? redIsEnergized,
    Expression<String>? onText,
    Expression<String>? offText,
    Expression<int>? defaultRelayState,
    Expression<String>? cycleButtonLabel,
    Expression<String>? turnOnButtonLabel,
    Expression<String>? turnOffButtonLabel,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relayNumber != null) 'relay_number': relayNumber,
      if (name != null) 'name': name,
      if (state != null) 'state': state,
      if (gpioPin != null) 'gpio_pin': gpioPin,
      if (showCycleOption != null) 'show_cycle_option': showCycleOption,
      if (showOnOffOption != null) 'show_on_off_option': showOnOffOption,
      if (showOnHomeScreen != null) 'show_on_home_screen': showOnHomeScreen,
      if (cycleDurationSec != null) 'cycle_duration_sec': cycleDurationSec,
      if (redIsEnergized != null) 'red_is_energized': redIsEnergized,
      if (onText != null) 'on_text': onText,
      if (offText != null) 'off_text': offText,
      if (defaultRelayState != null) 'default_relay_state': defaultRelayState,
      if (cycleButtonLabel != null) 'cycle_button_label': cycleButtonLabel,
      if (turnOnButtonLabel != null) 'turn_on_button_label': turnOnButtonLabel,
      if (turnOffButtonLabel != null)
        'turn_off_button_label': turnOffButtonLabel,
    });
  }

  RelaysCompanion copyWith({
    Value<int>? id,
    Value<int>? relayNumber,
    Value<String>? name,
    Value<int>? state,
    Value<int>? gpioPin,
    Value<bool>? showCycleOption,
    Value<bool>? showOnOffOption,
    Value<bool>? showOnHomeScreen,
    Value<int>? cycleDurationSec,
    Value<bool>? redIsEnergized,
    Value<String>? onText,
    Value<String>? offText,
    Value<int>? defaultRelayState,
    Value<String?>? cycleButtonLabel,
    Value<String?>? turnOnButtonLabel,
    Value<String?>? turnOffButtonLabel,
  }) {
    return RelaysCompanion(
      id: id ?? this.id,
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
      cycleButtonLabel: cycleButtonLabel ?? this.cycleButtonLabel,
      turnOnButtonLabel: turnOnButtonLabel ?? this.turnOnButtonLabel,
      turnOffButtonLabel: turnOffButtonLabel ?? this.turnOffButtonLabel,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (relayNumber.present) {
      map['relay_number'] = Variable<int>(relayNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(state.value);
    }
    if (gpioPin.present) {
      map['gpio_pin'] = Variable<int>(gpioPin.value);
    }
    if (showCycleOption.present) {
      map['show_cycle_option'] = Variable<bool>(showCycleOption.value);
    }
    if (showOnOffOption.present) {
      map['show_on_off_option'] = Variable<bool>(showOnOffOption.value);
    }
    if (showOnHomeScreen.present) {
      map['show_on_home_screen'] = Variable<bool>(showOnHomeScreen.value);
    }
    if (cycleDurationSec.present) {
      map['cycle_duration_sec'] = Variable<int>(cycleDurationSec.value);
    }
    if (redIsEnergized.present) {
      map['red_is_energized'] = Variable<bool>(redIsEnergized.value);
    }
    if (onText.present) {
      map['on_text'] = Variable<String>(onText.value);
    }
    if (offText.present) {
      map['off_text'] = Variable<String>(offText.value);
    }
    if (defaultRelayState.present) {
      map['default_relay_state'] = Variable<int>(defaultRelayState.value);
    }
    if (cycleButtonLabel.present) {
      map['cycle_button_label'] = Variable<String>(cycleButtonLabel.value);
    }
    if (turnOnButtonLabel.present) {
      map['turn_on_button_label'] = Variable<String>(turnOnButtonLabel.value);
    }
    if (turnOffButtonLabel.present) {
      map['turn_off_button_label'] = Variable<String>(turnOffButtonLabel.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelaysCompanion(')
          ..write('id: $id, ')
          ..write('relayNumber: $relayNumber, ')
          ..write('name: $name, ')
          ..write('state: $state, ')
          ..write('gpioPin: $gpioPin, ')
          ..write('showCycleOption: $showCycleOption, ')
          ..write('showOnOffOption: $showOnOffOption, ')
          ..write('showOnHomeScreen: $showOnHomeScreen, ')
          ..write('cycleDurationSec: $cycleDurationSec, ')
          ..write('redIsEnergized: $redIsEnergized, ')
          ..write('onText: $onText, ')
          ..write('offText: $offText, ')
          ..write('defaultRelayState: $defaultRelayState, ')
          ..write('cycleButtonLabel: $cycleButtonLabel, ')
          ..write('turnOnButtonLabel: $turnOnButtonLabel, ')
          ..write('turnOffButtonLabel: $turnOffButtonLabel')
          ..write(')'))
        .toString();
  }
}

class $RelayRulesTable extends RelayRules
    with TableInfo<$RelayRulesTable, RelayRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelayRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _relayIdMeta = const VerificationMeta(
    'relayId',
  );
  @override
  late final GeneratedColumn<int> relayId = GeneratedColumn<int>(
    'relay_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES relays (id)',
    ),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<int> action = GeneratedColumn<int>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<int> trigger = GeneratedColumn<int>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weekDayMeta = const VerificationMeta(
    'weekDay',
  );
  @override
  late final GeneratedColumn<int> weekDay = GeneratedColumn<int>(
    'week_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _disabledMeta = const VerificationMeta(
    'disabled',
  );
  @override
  late final GeneratedColumn<bool> disabled = GeneratedColumn<bool>(
    'disabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("disabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<String> days = GeneratedColumn<String>(
    'days',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pingInequalityMeta = const VerificationMeta(
    'pingInequality',
  );
  @override
  late final GeneratedColumn<int> pingInequality = GeneratedColumn<int>(
    'ping_inequality',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pingAddress1Meta = const VerificationMeta(
    'pingAddress1',
  );
  @override
  late final GeneratedColumn<String> pingAddress1 = GeneratedColumn<String>(
    'ping_address1',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pingAddress2Meta = const VerificationMeta(
    'pingAddress2',
  );
  @override
  late final GeneratedColumn<String> pingAddress2 = GeneratedColumn<String>(
    'ping_address2',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pingFrequencyMeta = const VerificationMeta(
    'pingFrequency',
  );
  @override
  late final GeneratedColumn<int> pingFrequency = GeneratedColumn<int>(
    'ping_frequency',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _pingFailuresBeforeActionMeta =
      const VerificationMeta('pingFailuresBeforeAction');
  @override
  late final GeneratedColumn<int> pingFailuresBeforeAction =
      GeneratedColumn<int>(
        'ping_failures_before_action',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(10),
      );
  static const VerificationMeta _pingWaitAfterActionSecondsMeta =
      const VerificationMeta('pingWaitAfterActionSeconds');
  @override
  late final GeneratedColumn<int> pingWaitAfterActionSeconds =
      GeneratedColumn<int>(
        'ping_wait_after_action_seconds',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(60),
      );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relayId,
    action,
    trigger,
    hour,
    minute,
    weekDay,
    disabled,
    days,
    pingInequality,
    pingAddress1,
    pingAddress2,
    pingFrequency,
    pingFailuresBeforeAction,
    pingWaitAfterActionSeconds,
    retryCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relay_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelayRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('relay_id')) {
      context.handle(
        _relayIdMeta,
        relayId.isAcceptableOrUnknown(data['relay_id']!, _relayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_relayIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    if (data.containsKey('week_day')) {
      context.handle(
        _weekDayMeta,
        weekDay.isAcceptableOrUnknown(data['week_day']!, _weekDayMeta),
      );
    }
    if (data.containsKey('disabled')) {
      context.handle(
        _disabledMeta,
        disabled.isAcceptableOrUnknown(data['disabled']!, _disabledMeta),
      );
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    }
    if (data.containsKey('ping_inequality')) {
      context.handle(
        _pingInequalityMeta,
        pingInequality.isAcceptableOrUnknown(
          data['ping_inequality']!,
          _pingInequalityMeta,
        ),
      );
    }
    if (data.containsKey('ping_address1')) {
      context.handle(
        _pingAddress1Meta,
        pingAddress1.isAcceptableOrUnknown(
          data['ping_address1']!,
          _pingAddress1Meta,
        ),
      );
    }
    if (data.containsKey('ping_address2')) {
      context.handle(
        _pingAddress2Meta,
        pingAddress2.isAcceptableOrUnknown(
          data['ping_address2']!,
          _pingAddress2Meta,
        ),
      );
    }
    if (data.containsKey('ping_frequency')) {
      context.handle(
        _pingFrequencyMeta,
        pingFrequency.isAcceptableOrUnknown(
          data['ping_frequency']!,
          _pingFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('ping_failures_before_action')) {
      context.handle(
        _pingFailuresBeforeActionMeta,
        pingFailuresBeforeAction.isAcceptableOrUnknown(
          data['ping_failures_before_action']!,
          _pingFailuresBeforeActionMeta,
        ),
      );
    }
    if (data.containsKey('ping_wait_after_action_seconds')) {
      context.handle(
        _pingWaitAfterActionSecondsMeta,
        pingWaitAfterActionSeconds.isAcceptableOrUnknown(
          data['ping_wait_after_action_seconds']!,
          _pingWaitAfterActionSecondsMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RelayRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelayRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      relayId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relay_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}action'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trigger'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      weekDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_day'],
      )!,
      disabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}disabled'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}days'],
      ),
      pingInequality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ping_inequality'],
      )!,
      pingAddress1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ping_address1'],
      )!,
      pingAddress2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ping_address2'],
      )!,
      pingFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ping_frequency'],
      )!,
      pingFailuresBeforeAction: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ping_failures_before_action'],
      )!,
      pingWaitAfterActionSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ping_wait_after_action_seconds'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
    );
  }

  @override
  $RelayRulesTable createAlias(String alias) {
    return $RelayRulesTable(attachedDatabase, alias);
  }
}

class RelayRule extends DataClass implements Insertable<RelayRule> {
  final int id;
  final int relayId;
  final int action;
  final int trigger;
  final int hour;
  final int minute;
  final int weekDay;
  final bool disabled;
  final String? days;
  final int pingInequality;
  final String pingAddress1;
  final String pingAddress2;
  final int pingFrequency;
  final int pingFailuresBeforeAction;
  final int pingWaitAfterActionSeconds;
  final int retryCount;
  const RelayRule({
    required this.id,
    required this.relayId,
    required this.action,
    required this.trigger,
    required this.hour,
    required this.minute,
    required this.weekDay,
    required this.disabled,
    this.days,
    required this.pingInequality,
    required this.pingAddress1,
    required this.pingAddress2,
    required this.pingFrequency,
    required this.pingFailuresBeforeAction,
    required this.pingWaitAfterActionSeconds,
    required this.retryCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['relay_id'] = Variable<int>(relayId);
    map['action'] = Variable<int>(action);
    map['trigger'] = Variable<int>(trigger);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['week_day'] = Variable<int>(weekDay);
    map['disabled'] = Variable<bool>(disabled);
    if (!nullToAbsent || days != null) {
      map['days'] = Variable<String>(days);
    }
    map['ping_inequality'] = Variable<int>(pingInequality);
    map['ping_address1'] = Variable<String>(pingAddress1);
    map['ping_address2'] = Variable<String>(pingAddress2);
    map['ping_frequency'] = Variable<int>(pingFrequency);
    map['ping_failures_before_action'] = Variable<int>(
      pingFailuresBeforeAction,
    );
    map['ping_wait_after_action_seconds'] = Variable<int>(
      pingWaitAfterActionSeconds,
    );
    map['retry_count'] = Variable<int>(retryCount);
    return map;
  }

  RelayRulesCompanion toCompanion(bool nullToAbsent) {
    return RelayRulesCompanion(
      id: Value(id),
      relayId: Value(relayId),
      action: Value(action),
      trigger: Value(trigger),
      hour: Value(hour),
      minute: Value(minute),
      weekDay: Value(weekDay),
      disabled: Value(disabled),
      days: days == null && nullToAbsent ? const Value.absent() : Value(days),
      pingInequality: Value(pingInequality),
      pingAddress1: Value(pingAddress1),
      pingAddress2: Value(pingAddress2),
      pingFrequency: Value(pingFrequency),
      pingFailuresBeforeAction: Value(pingFailuresBeforeAction),
      pingWaitAfterActionSeconds: Value(pingWaitAfterActionSeconds),
      retryCount: Value(retryCount),
    );
  }

  factory RelayRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelayRule(
      id: serializer.fromJson<int>(json['id']),
      relayId: serializer.fromJson<int>(json['relayId']),
      action: serializer.fromJson<int>(json['action']),
      trigger: serializer.fromJson<int>(json['trigger']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      weekDay: serializer.fromJson<int>(json['weekDay']),
      disabled: serializer.fromJson<bool>(json['disabled']),
      days: serializer.fromJson<String?>(json['days']),
      pingInequality: serializer.fromJson<int>(json['pingInequality']),
      pingAddress1: serializer.fromJson<String>(json['pingAddress1']),
      pingAddress2: serializer.fromJson<String>(json['pingAddress2']),
      pingFrequency: serializer.fromJson<int>(json['pingFrequency']),
      pingFailuresBeforeAction: serializer.fromJson<int>(
        json['pingFailuresBeforeAction'],
      ),
      pingWaitAfterActionSeconds: serializer.fromJson<int>(
        json['pingWaitAfterActionSeconds'],
      ),
      retryCount: serializer.fromJson<int>(json['retryCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'relayId': serializer.toJson<int>(relayId),
      'action': serializer.toJson<int>(action),
      'trigger': serializer.toJson<int>(trigger),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'weekDay': serializer.toJson<int>(weekDay),
      'disabled': serializer.toJson<bool>(disabled),
      'days': serializer.toJson<String?>(days),
      'pingInequality': serializer.toJson<int>(pingInequality),
      'pingAddress1': serializer.toJson<String>(pingAddress1),
      'pingAddress2': serializer.toJson<String>(pingAddress2),
      'pingFrequency': serializer.toJson<int>(pingFrequency),
      'pingFailuresBeforeAction': serializer.toJson<int>(
        pingFailuresBeforeAction,
      ),
      'pingWaitAfterActionSeconds': serializer.toJson<int>(
        pingWaitAfterActionSeconds,
      ),
      'retryCount': serializer.toJson<int>(retryCount),
    };
  }

  RelayRule copyWith({
    int? id,
    int? relayId,
    int? action,
    int? trigger,
    int? hour,
    int? minute,
    int? weekDay,
    bool? disabled,
    Value<String?> days = const Value.absent(),
    int? pingInequality,
    String? pingAddress1,
    String? pingAddress2,
    int? pingFrequency,
    int? pingFailuresBeforeAction,
    int? pingWaitAfterActionSeconds,
    int? retryCount,
  }) => RelayRule(
    id: id ?? this.id,
    relayId: relayId ?? this.relayId,
    action: action ?? this.action,
    trigger: trigger ?? this.trigger,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    weekDay: weekDay ?? this.weekDay,
    disabled: disabled ?? this.disabled,
    days: days.present ? days.value : this.days,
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
  RelayRule copyWithCompanion(RelayRulesCompanion data) {
    return RelayRule(
      id: data.id.present ? data.id.value : this.id,
      relayId: data.relayId.present ? data.relayId.value : this.relayId,
      action: data.action.present ? data.action.value : this.action,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      weekDay: data.weekDay.present ? data.weekDay.value : this.weekDay,
      disabled: data.disabled.present ? data.disabled.value : this.disabled,
      days: data.days.present ? data.days.value : this.days,
      pingInequality: data.pingInequality.present
          ? data.pingInequality.value
          : this.pingInequality,
      pingAddress1: data.pingAddress1.present
          ? data.pingAddress1.value
          : this.pingAddress1,
      pingAddress2: data.pingAddress2.present
          ? data.pingAddress2.value
          : this.pingAddress2,
      pingFrequency: data.pingFrequency.present
          ? data.pingFrequency.value
          : this.pingFrequency,
      pingFailuresBeforeAction: data.pingFailuresBeforeAction.present
          ? data.pingFailuresBeforeAction.value
          : this.pingFailuresBeforeAction,
      pingWaitAfterActionSeconds: data.pingWaitAfterActionSeconds.present
          ? data.pingWaitAfterActionSeconds.value
          : this.pingWaitAfterActionSeconds,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelayRule(')
          ..write('id: $id, ')
          ..write('relayId: $relayId, ')
          ..write('action: $action, ')
          ..write('trigger: $trigger, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekDay: $weekDay, ')
          ..write('disabled: $disabled, ')
          ..write('days: $days, ')
          ..write('pingInequality: $pingInequality, ')
          ..write('pingAddress1: $pingAddress1, ')
          ..write('pingAddress2: $pingAddress2, ')
          ..write('pingFrequency: $pingFrequency, ')
          ..write('pingFailuresBeforeAction: $pingFailuresBeforeAction, ')
          ..write('pingWaitAfterActionSeconds: $pingWaitAfterActionSeconds, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    relayId,
    action,
    trigger,
    hour,
    minute,
    weekDay,
    disabled,
    days,
    pingInequality,
    pingAddress1,
    pingAddress2,
    pingFrequency,
    pingFailuresBeforeAction,
    pingWaitAfterActionSeconds,
    retryCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelayRule &&
          other.id == this.id &&
          other.relayId == this.relayId &&
          other.action == this.action &&
          other.trigger == this.trigger &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.weekDay == this.weekDay &&
          other.disabled == this.disabled &&
          other.days == this.days &&
          other.pingInequality == this.pingInequality &&
          other.pingAddress1 == this.pingAddress1 &&
          other.pingAddress2 == this.pingAddress2 &&
          other.pingFrequency == this.pingFrequency &&
          other.pingFailuresBeforeAction == this.pingFailuresBeforeAction &&
          other.pingWaitAfterActionSeconds == this.pingWaitAfterActionSeconds &&
          other.retryCount == this.retryCount);
}

class RelayRulesCompanion extends UpdateCompanion<RelayRule> {
  final Value<int> id;
  final Value<int> relayId;
  final Value<int> action;
  final Value<int> trigger;
  final Value<int> hour;
  final Value<int> minute;
  final Value<int> weekDay;
  final Value<bool> disabled;
  final Value<String?> days;
  final Value<int> pingInequality;
  final Value<String> pingAddress1;
  final Value<String> pingAddress2;
  final Value<int> pingFrequency;
  final Value<int> pingFailuresBeforeAction;
  final Value<int> pingWaitAfterActionSeconds;
  final Value<int> retryCount;
  const RelayRulesCompanion({
    this.id = const Value.absent(),
    this.relayId = const Value.absent(),
    this.action = const Value.absent(),
    this.trigger = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.weekDay = const Value.absent(),
    this.disabled = const Value.absent(),
    this.days = const Value.absent(),
    this.pingInequality = const Value.absent(),
    this.pingAddress1 = const Value.absent(),
    this.pingAddress2 = const Value.absent(),
    this.pingFrequency = const Value.absent(),
    this.pingFailuresBeforeAction = const Value.absent(),
    this.pingWaitAfterActionSeconds = const Value.absent(),
    this.retryCount = const Value.absent(),
  });
  RelayRulesCompanion.insert({
    this.id = const Value.absent(),
    required int relayId,
    this.action = const Value.absent(),
    this.trigger = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.weekDay = const Value.absent(),
    this.disabled = const Value.absent(),
    this.days = const Value.absent(),
    this.pingInequality = const Value.absent(),
    this.pingAddress1 = const Value.absent(),
    this.pingAddress2 = const Value.absent(),
    this.pingFrequency = const Value.absent(),
    this.pingFailuresBeforeAction = const Value.absent(),
    this.pingWaitAfterActionSeconds = const Value.absent(),
    this.retryCount = const Value.absent(),
  }) : relayId = Value(relayId);
  static Insertable<RelayRule> custom({
    Expression<int>? id,
    Expression<int>? relayId,
    Expression<int>? action,
    Expression<int>? trigger,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<int>? weekDay,
    Expression<bool>? disabled,
    Expression<String>? days,
    Expression<int>? pingInequality,
    Expression<String>? pingAddress1,
    Expression<String>? pingAddress2,
    Expression<int>? pingFrequency,
    Expression<int>? pingFailuresBeforeAction,
    Expression<int>? pingWaitAfterActionSeconds,
    Expression<int>? retryCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relayId != null) 'relay_id': relayId,
      if (action != null) 'action': action,
      if (trigger != null) 'trigger': trigger,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (weekDay != null) 'week_day': weekDay,
      if (disabled != null) 'disabled': disabled,
      if (days != null) 'days': days,
      if (pingInequality != null) 'ping_inequality': pingInequality,
      if (pingAddress1 != null) 'ping_address1': pingAddress1,
      if (pingAddress2 != null) 'ping_address2': pingAddress2,
      if (pingFrequency != null) 'ping_frequency': pingFrequency,
      if (pingFailuresBeforeAction != null)
        'ping_failures_before_action': pingFailuresBeforeAction,
      if (pingWaitAfterActionSeconds != null)
        'ping_wait_after_action_seconds': pingWaitAfterActionSeconds,
      if (retryCount != null) 'retry_count': retryCount,
    });
  }

  RelayRulesCompanion copyWith({
    Value<int>? id,
    Value<int>? relayId,
    Value<int>? action,
    Value<int>? trigger,
    Value<int>? hour,
    Value<int>? minute,
    Value<int>? weekDay,
    Value<bool>? disabled,
    Value<String?>? days,
    Value<int>? pingInequality,
    Value<String>? pingAddress1,
    Value<String>? pingAddress2,
    Value<int>? pingFrequency,
    Value<int>? pingFailuresBeforeAction,
    Value<int>? pingWaitAfterActionSeconds,
    Value<int>? retryCount,
  }) {
    return RelayRulesCompanion(
      id: id ?? this.id,
      relayId: relayId ?? this.relayId,
      action: action ?? this.action,
      trigger: trigger ?? this.trigger,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekDay: weekDay ?? this.weekDay,
      disabled: disabled ?? this.disabled,
      days: days ?? this.days,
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

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (relayId.present) {
      map['relay_id'] = Variable<int>(relayId.value);
    }
    if (action.present) {
      map['action'] = Variable<int>(action.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<int>(trigger.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (weekDay.present) {
      map['week_day'] = Variable<int>(weekDay.value);
    }
    if (disabled.present) {
      map['disabled'] = Variable<bool>(disabled.value);
    }
    if (days.present) {
      map['days'] = Variable<String>(days.value);
    }
    if (pingInequality.present) {
      map['ping_inequality'] = Variable<int>(pingInequality.value);
    }
    if (pingAddress1.present) {
      map['ping_address1'] = Variable<String>(pingAddress1.value);
    }
    if (pingAddress2.present) {
      map['ping_address2'] = Variable<String>(pingAddress2.value);
    }
    if (pingFrequency.present) {
      map['ping_frequency'] = Variable<int>(pingFrequency.value);
    }
    if (pingFailuresBeforeAction.present) {
      map['ping_failures_before_action'] = Variable<int>(
        pingFailuresBeforeAction.value,
      );
    }
    if (pingWaitAfterActionSeconds.present) {
      map['ping_wait_after_action_seconds'] = Variable<int>(
        pingWaitAfterActionSeconds.value,
      );
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelayRulesCompanion(')
          ..write('id: $id, ')
          ..write('relayId: $relayId, ')
          ..write('action: $action, ')
          ..write('trigger: $trigger, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekDay: $weekDay, ')
          ..write('disabled: $disabled, ')
          ..write('days: $days, ')
          ..write('pingInequality: $pingInequality, ')
          ..write('pingAddress1: $pingAddress1, ')
          ..write('pingAddress2: $pingAddress2, ')
          ..write('pingFrequency: $pingFrequency, ')
          ..write('pingFailuresBeforeAction: $pingFailuresBeforeAction, ')
          ..write('pingWaitAfterActionSeconds: $pingWaitAfterActionSeconds, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }
}

class $RelayEventsTable extends RelayEvents
    with TableInfo<$RelayEventsTable, RelayEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelayEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _relayIdMeta = const VerificationMeta(
    'relayId',
  );
  @override
  late final GeneratedColumn<int> relayId = GeneratedColumn<int>(
    'relay_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES relays (id)',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<int> state = GeneratedColumn<int>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerSourceMeta = const VerificationMeta(
    'triggerSource',
  );
  @override
  late final GeneratedColumn<int> triggerSource = GeneratedColumn<int>(
    'trigger_source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<int> ruleId = GeneratedColumn<int>(
    'rule_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relayId,
    timestamp,
    state,
    triggerSource,
    reason,
    ruleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relay_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelayEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('relay_id')) {
      context.handle(
        _relayIdMeta,
        relayId.isAcceptableOrUnknown(data['relay_id']!, _relayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_relayIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('trigger_source')) {
      context.handle(
        _triggerSourceMeta,
        triggerSource.isAcceptableOrUnknown(
          data['trigger_source']!,
          _triggerSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerSourceMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RelayEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelayEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      relayId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relay_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state'],
      )!,
      triggerSource: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trigger_source'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      ruleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rule_id'],
      ),
    );
  }

  @override
  $RelayEventsTable createAlias(String alias) {
    return $RelayEventsTable(attachedDatabase, alias);
  }
}

class RelayEvent extends DataClass implements Insertable<RelayEvent> {
  final int id;
  final int relayId;
  final DateTime timestamp;
  final int state;
  final int triggerSource;
  final String? reason;
  final int? ruleId;
  const RelayEvent({
    required this.id,
    required this.relayId,
    required this.timestamp,
    required this.state,
    required this.triggerSource,
    this.reason,
    this.ruleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['relay_id'] = Variable<int>(relayId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['state'] = Variable<int>(state);
    map['trigger_source'] = Variable<int>(triggerSource);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || ruleId != null) {
      map['rule_id'] = Variable<int>(ruleId);
    }
    return map;
  }

  RelayEventsCompanion toCompanion(bool nullToAbsent) {
    return RelayEventsCompanion(
      id: Value(id),
      relayId: Value(relayId),
      timestamp: Value(timestamp),
      state: Value(state),
      triggerSource: Value(triggerSource),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      ruleId: ruleId == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleId),
    );
  }

  factory RelayEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelayEvent(
      id: serializer.fromJson<int>(json['id']),
      relayId: serializer.fromJson<int>(json['relayId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      state: serializer.fromJson<int>(json['state']),
      triggerSource: serializer.fromJson<int>(json['triggerSource']),
      reason: serializer.fromJson<String?>(json['reason']),
      ruleId: serializer.fromJson<int?>(json['ruleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'relayId': serializer.toJson<int>(relayId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'state': serializer.toJson<int>(state),
      'triggerSource': serializer.toJson<int>(triggerSource),
      'reason': serializer.toJson<String?>(reason),
      'ruleId': serializer.toJson<int?>(ruleId),
    };
  }

  RelayEvent copyWith({
    int? id,
    int? relayId,
    DateTime? timestamp,
    int? state,
    int? triggerSource,
    Value<String?> reason = const Value.absent(),
    Value<int?> ruleId = const Value.absent(),
  }) => RelayEvent(
    id: id ?? this.id,
    relayId: relayId ?? this.relayId,
    timestamp: timestamp ?? this.timestamp,
    state: state ?? this.state,
    triggerSource: triggerSource ?? this.triggerSource,
    reason: reason.present ? reason.value : this.reason,
    ruleId: ruleId.present ? ruleId.value : this.ruleId,
  );
  RelayEvent copyWithCompanion(RelayEventsCompanion data) {
    return RelayEvent(
      id: data.id.present ? data.id.value : this.id,
      relayId: data.relayId.present ? data.relayId.value : this.relayId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      state: data.state.present ? data.state.value : this.state,
      triggerSource: data.triggerSource.present
          ? data.triggerSource.value
          : this.triggerSource,
      reason: data.reason.present ? data.reason.value : this.reason,
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelayEvent(')
          ..write('id: $id, ')
          ..write('relayId: $relayId, ')
          ..write('timestamp: $timestamp, ')
          ..write('state: $state, ')
          ..write('triggerSource: $triggerSource, ')
          ..write('reason: $reason, ')
          ..write('ruleId: $ruleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, relayId, timestamp, state, triggerSource, reason, ruleId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelayEvent &&
          other.id == this.id &&
          other.relayId == this.relayId &&
          other.timestamp == this.timestamp &&
          other.state == this.state &&
          other.triggerSource == this.triggerSource &&
          other.reason == this.reason &&
          other.ruleId == this.ruleId);
}

class RelayEventsCompanion extends UpdateCompanion<RelayEvent> {
  final Value<int> id;
  final Value<int> relayId;
  final Value<DateTime> timestamp;
  final Value<int> state;
  final Value<int> triggerSource;
  final Value<String?> reason;
  final Value<int?> ruleId;
  const RelayEventsCompanion({
    this.id = const Value.absent(),
    this.relayId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.state = const Value.absent(),
    this.triggerSource = const Value.absent(),
    this.reason = const Value.absent(),
    this.ruleId = const Value.absent(),
  });
  RelayEventsCompanion.insert({
    this.id = const Value.absent(),
    required int relayId,
    required DateTime timestamp,
    required int state,
    required int triggerSource,
    this.reason = const Value.absent(),
    this.ruleId = const Value.absent(),
  }) : relayId = Value(relayId),
       timestamp = Value(timestamp),
       state = Value(state),
       triggerSource = Value(triggerSource);
  static Insertable<RelayEvent> custom({
    Expression<int>? id,
    Expression<int>? relayId,
    Expression<DateTime>? timestamp,
    Expression<int>? state,
    Expression<int>? triggerSource,
    Expression<String>? reason,
    Expression<int>? ruleId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relayId != null) 'relay_id': relayId,
      if (timestamp != null) 'timestamp': timestamp,
      if (state != null) 'state': state,
      if (triggerSource != null) 'trigger_source': triggerSource,
      if (reason != null) 'reason': reason,
      if (ruleId != null) 'rule_id': ruleId,
    });
  }

  RelayEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? relayId,
    Value<DateTime>? timestamp,
    Value<int>? state,
    Value<int>? triggerSource,
    Value<String?>? reason,
    Value<int?>? ruleId,
  }) {
    return RelayEventsCompanion(
      id: id ?? this.id,
      relayId: relayId ?? this.relayId,
      timestamp: timestamp ?? this.timestamp,
      state: state ?? this.state,
      triggerSource: triggerSource ?? this.triggerSource,
      reason: reason ?? this.reason,
      ruleId: ruleId ?? this.ruleId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (relayId.present) {
      map['relay_id'] = Variable<int>(relayId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(state.value);
    }
    if (triggerSource.present) {
      map['trigger_source'] = Variable<int>(triggerSource.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (ruleId.present) {
      map['rule_id'] = Variable<int>(ruleId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelayEventsCompanion(')
          ..write('id: $id, ')
          ..write('relayId: $relayId, ')
          ..write('timestamp: $timestamp, ')
          ..write('state: $state, ')
          ..write('triggerSource: $triggerSource, ')
          ..write('reason: $reason, ')
          ..write('ruleId: $ruleId')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('IOX Relay'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _maintainerContactInfoMeta =
      const VerificationMeta('maintainerContactInfo');
  @override
  late final GeneratedColumn<String> maintainerContactInfo =
      GeneratedColumn<String>(
        'maintainer_contact_info',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _smtpHostMeta = const VerificationMeta(
    'smtpHost',
  );
  @override
  late final GeneratedColumn<String> smtpHost = GeneratedColumn<String>(
    'smtp_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _smtpPortMeta = const VerificationMeta(
    'smtpPort',
  );
  @override
  late final GeneratedColumn<int> smtpPort = GeneratedColumn<int>(
    'smtp_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(587),
  );
  static const VerificationMeta _smtpUsernameMeta = const VerificationMeta(
    'smtpUsername',
  );
  @override
  late final GeneratedColumn<String> smtpUsername = GeneratedColumn<String>(
    'smtp_username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _smtpPasswordMeta = const VerificationMeta(
    'smtpPassword',
  );
  @override
  late final GeneratedColumn<String> smtpPassword = GeneratedColumn<String>(
    'smtp_password',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _smtpFromEmailMeta = const VerificationMeta(
    'smtpFromEmail',
  );
  @override
  late final GeneratedColumn<String> smtpFromEmail = GeneratedColumn<String>(
    'smtp_from_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _smtpFromNameMeta = const VerificationMeta(
    'smtpFromName',
  );
  @override
  late final GeneratedColumn<String> smtpFromName = GeneratedColumn<String>(
    'smtp_from_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('IOX Relay System'),
  );
  static const VerificationMeta _smtpUseTlsMeta = const VerificationMeta(
    'smtpUseTls',
  );
  @override
  late final GeneratedColumn<bool> smtpUseTls = GeneratedColumn<bool>(
    'smtp_use_tls',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smtp_use_tls" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _smtpUseStartTlsMeta = const VerificationMeta(
    'smtpUseStartTls',
  );
  @override
  late final GeneratedColumn<bool> smtpUseStartTls = GeneratedColumn<bool>(
    'smtp_use_start_tls',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smtp_use_start_tls" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _relayNotificationEnabledMeta =
      const VerificationMeta('relayNotificationEnabled');
  @override
  late final GeneratedColumn<bool> relayNotificationEnabled =
      GeneratedColumn<bool>(
        'relay_notification_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("relay_notification_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _relayNotificationEmailMeta =
      const VerificationMeta('relayNotificationEmail');
  @override
  late final GeneratedColumn<String> relayNotificationEmail =
      GeneratedColumn<String>(
        'relay_notification_email',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _relayNotificationPreventDuplicatesMeta =
      const VerificationMeta('relayNotificationPreventDuplicates');
  @override
  late final GeneratedColumn<bool> relayNotificationPreventDuplicates =
      GeneratedColumn<bool>(
        'relay_notification_prevent_duplicates',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("relay_notification_prevent_duplicates" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _relayNotificationCooldownMinutesMeta =
      const VerificationMeta('relayNotificationCooldownMinutes');
  @override
  late final GeneratedColumn<int> relayNotificationCooldownMinutes =
      GeneratedColumn<int>(
        'relay_notification_cooldown_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(5),
      );
  static const VerificationMeta _deviceRestartNotificationEnabledMeta =
      const VerificationMeta('deviceRestartNotificationEnabled');
  @override
  late final GeneratedColumn<bool> deviceRestartNotificationEnabled =
      GeneratedColumn<bool>(
        'device_restart_notification_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("device_restart_notification_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _deviceRestartNotificationEmailMeta =
      const VerificationMeta('deviceRestartNotificationEmail');
  @override
  late final GeneratedColumn<String> deviceRestartNotificationEmail =
      GeneratedColumn<String>(
        'device_restart_notification_email',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _voltageNotificationEnabledMeta =
      const VerificationMeta('voltageNotificationEnabled');
  @override
  late final GeneratedColumn<bool> voltageNotificationEnabled =
      GeneratedColumn<bool>(
        'voltage_notification_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("voltage_notification_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _voltageNotificationEmailMeta =
      const VerificationMeta('voltageNotificationEmail');
  @override
  late final GeneratedColumn<String> voltageNotificationEmail =
      GeneratedColumn<String>(
        'voltage_notification_email',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _voltageHighThresholdMeta =
      const VerificationMeta('voltageHighThreshold');
  @override
  late final GeneratedColumn<double> voltageHighThreshold =
      GeneratedColumn<double>(
        'voltage_high_threshold',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(14.0),
      );
  static const VerificationMeta _voltageLowThresholdMeta =
      const VerificationMeta('voltageLowThreshold');
  @override
  late final GeneratedColumn<double> voltageLowThreshold =
      GeneratedColumn<double>(
        'voltage_low_threshold',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(11.0),
      );
  static const VerificationMeta _ioxNetEnabledMeta = const VerificationMeta(
    'ioxNetEnabled',
  );
  @override
  late final GeneratedColumn<bool> ioxNetEnabled = GeneratedColumn<bool>(
    'iox_net_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("iox_net_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deviceStartTimeMeta = const VerificationMeta(
    'deviceStartTime',
  );
  @override
  late final GeneratedColumn<DateTime> deviceStartTime =
      GeneratedColumn<DateTime>(
        'device_start_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    maintainerContactInfo,
    location,
    smtpHost,
    smtpPort,
    smtpUsername,
    smtpPassword,
    smtpFromEmail,
    smtpFromName,
    smtpUseTls,
    smtpUseStartTls,
    relayNotificationEnabled,
    relayNotificationEmail,
    relayNotificationPreventDuplicates,
    relayNotificationCooldownMinutes,
    deviceRestartNotificationEnabled,
    deviceRestartNotificationEmail,
    voltageNotificationEnabled,
    voltageNotificationEmail,
    voltageHighThreshold,
    voltageLowThreshold,
    ioxNetEnabled,
    deviceStartTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('maintainer_contact_info')) {
      context.handle(
        _maintainerContactInfoMeta,
        maintainerContactInfo.isAcceptableOrUnknown(
          data['maintainer_contact_info']!,
          _maintainerContactInfoMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('smtp_host')) {
      context.handle(
        _smtpHostMeta,
        smtpHost.isAcceptableOrUnknown(data['smtp_host']!, _smtpHostMeta),
      );
    }
    if (data.containsKey('smtp_port')) {
      context.handle(
        _smtpPortMeta,
        smtpPort.isAcceptableOrUnknown(data['smtp_port']!, _smtpPortMeta),
      );
    }
    if (data.containsKey('smtp_username')) {
      context.handle(
        _smtpUsernameMeta,
        smtpUsername.isAcceptableOrUnknown(
          data['smtp_username']!,
          _smtpUsernameMeta,
        ),
      );
    }
    if (data.containsKey('smtp_password')) {
      context.handle(
        _smtpPasswordMeta,
        smtpPassword.isAcceptableOrUnknown(
          data['smtp_password']!,
          _smtpPasswordMeta,
        ),
      );
    }
    if (data.containsKey('smtp_from_email')) {
      context.handle(
        _smtpFromEmailMeta,
        smtpFromEmail.isAcceptableOrUnknown(
          data['smtp_from_email']!,
          _smtpFromEmailMeta,
        ),
      );
    }
    if (data.containsKey('smtp_from_name')) {
      context.handle(
        _smtpFromNameMeta,
        smtpFromName.isAcceptableOrUnknown(
          data['smtp_from_name']!,
          _smtpFromNameMeta,
        ),
      );
    }
    if (data.containsKey('smtp_use_tls')) {
      context.handle(
        _smtpUseTlsMeta,
        smtpUseTls.isAcceptableOrUnknown(
          data['smtp_use_tls']!,
          _smtpUseTlsMeta,
        ),
      );
    }
    if (data.containsKey('smtp_use_start_tls')) {
      context.handle(
        _smtpUseStartTlsMeta,
        smtpUseStartTls.isAcceptableOrUnknown(
          data['smtp_use_start_tls']!,
          _smtpUseStartTlsMeta,
        ),
      );
    }
    if (data.containsKey('relay_notification_enabled')) {
      context.handle(
        _relayNotificationEnabledMeta,
        relayNotificationEnabled.isAcceptableOrUnknown(
          data['relay_notification_enabled']!,
          _relayNotificationEnabledMeta,
        ),
      );
    }
    if (data.containsKey('relay_notification_email')) {
      context.handle(
        _relayNotificationEmailMeta,
        relayNotificationEmail.isAcceptableOrUnknown(
          data['relay_notification_email']!,
          _relayNotificationEmailMeta,
        ),
      );
    }
    if (data.containsKey('relay_notification_prevent_duplicates')) {
      context.handle(
        _relayNotificationPreventDuplicatesMeta,
        relayNotificationPreventDuplicates.isAcceptableOrUnknown(
          data['relay_notification_prevent_duplicates']!,
          _relayNotificationPreventDuplicatesMeta,
        ),
      );
    }
    if (data.containsKey('relay_notification_cooldown_minutes')) {
      context.handle(
        _relayNotificationCooldownMinutesMeta,
        relayNotificationCooldownMinutes.isAcceptableOrUnknown(
          data['relay_notification_cooldown_minutes']!,
          _relayNotificationCooldownMinutesMeta,
        ),
      );
    }
    if (data.containsKey('device_restart_notification_enabled')) {
      context.handle(
        _deviceRestartNotificationEnabledMeta,
        deviceRestartNotificationEnabled.isAcceptableOrUnknown(
          data['device_restart_notification_enabled']!,
          _deviceRestartNotificationEnabledMeta,
        ),
      );
    }
    if (data.containsKey('device_restart_notification_email')) {
      context.handle(
        _deviceRestartNotificationEmailMeta,
        deviceRestartNotificationEmail.isAcceptableOrUnknown(
          data['device_restart_notification_email']!,
          _deviceRestartNotificationEmailMeta,
        ),
      );
    }
    if (data.containsKey('voltage_notification_enabled')) {
      context.handle(
        _voltageNotificationEnabledMeta,
        voltageNotificationEnabled.isAcceptableOrUnknown(
          data['voltage_notification_enabled']!,
          _voltageNotificationEnabledMeta,
        ),
      );
    }
    if (data.containsKey('voltage_notification_email')) {
      context.handle(
        _voltageNotificationEmailMeta,
        voltageNotificationEmail.isAcceptableOrUnknown(
          data['voltage_notification_email']!,
          _voltageNotificationEmailMeta,
        ),
      );
    }
    if (data.containsKey('voltage_high_threshold')) {
      context.handle(
        _voltageHighThresholdMeta,
        voltageHighThreshold.isAcceptableOrUnknown(
          data['voltage_high_threshold']!,
          _voltageHighThresholdMeta,
        ),
      );
    }
    if (data.containsKey('voltage_low_threshold')) {
      context.handle(
        _voltageLowThresholdMeta,
        voltageLowThreshold.isAcceptableOrUnknown(
          data['voltage_low_threshold']!,
          _voltageLowThresholdMeta,
        ),
      );
    }
    if (data.containsKey('iox_net_enabled')) {
      context.handle(
        _ioxNetEnabledMeta,
        ioxNetEnabled.isAcceptableOrUnknown(
          data['iox_net_enabled']!,
          _ioxNetEnabledMeta,
        ),
      );
    }
    if (data.containsKey('device_start_time')) {
      context.handle(
        _deviceStartTimeMeta,
        deviceStartTime.isAcceptableOrUnknown(
          data['device_start_time']!,
          _deviceStartTimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      maintainerContactInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}maintainer_contact_info'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      smtpHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_host'],
      )!,
      smtpPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}smtp_port'],
      )!,
      smtpUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_username'],
      )!,
      smtpPassword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_password'],
      )!,
      smtpFromEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_from_email'],
      )!,
      smtpFromName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_from_name'],
      )!,
      smtpUseTls: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smtp_use_tls'],
      )!,
      smtpUseStartTls: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smtp_use_start_tls'],
      )!,
      relayNotificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}relay_notification_enabled'],
      )!,
      relayNotificationEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relay_notification_email'],
      )!,
      relayNotificationPreventDuplicates: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}relay_notification_prevent_duplicates'],
      )!,
      relayNotificationCooldownMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relay_notification_cooldown_minutes'],
      )!,
      deviceRestartNotificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}device_restart_notification_enabled'],
      )!,
      deviceRestartNotificationEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_restart_notification_email'],
      )!,
      voltageNotificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}voltage_notification_enabled'],
      )!,
      voltageNotificationEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voltage_notification_email'],
      )!,
      voltageHighThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}voltage_high_threshold'],
      )!,
      voltageLowThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}voltage_low_threshold'],
      )!,
      ioxNetEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}iox_net_enabled'],
      )!,
      deviceStartTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}device_start_time'],
      ),
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final String name;
  final String description;
  final String maintainerContactInfo;
  final String location;
  final String smtpHost;
  final int smtpPort;
  final String smtpUsername;
  final String smtpPassword;
  final String smtpFromEmail;
  final String smtpFromName;
  final bool smtpUseTls;
  final bool smtpUseStartTls;
  final bool relayNotificationEnabled;
  final String relayNotificationEmail;
  final bool relayNotificationPreventDuplicates;
  final int relayNotificationCooldownMinutes;
  final bool deviceRestartNotificationEnabled;
  final String deviceRestartNotificationEmail;
  final bool voltageNotificationEnabled;
  final String voltageNotificationEmail;
  final double voltageHighThreshold;
  final double voltageLowThreshold;
  final bool ioxNetEnabled;
  final DateTime? deviceStartTime;
  const AppSetting({
    required this.id,
    required this.name,
    required this.description,
    required this.maintainerContactInfo,
    required this.location,
    required this.smtpHost,
    required this.smtpPort,
    required this.smtpUsername,
    required this.smtpPassword,
    required this.smtpFromEmail,
    required this.smtpFromName,
    required this.smtpUseTls,
    required this.smtpUseStartTls,
    required this.relayNotificationEnabled,
    required this.relayNotificationEmail,
    required this.relayNotificationPreventDuplicates,
    required this.relayNotificationCooldownMinutes,
    required this.deviceRestartNotificationEnabled,
    required this.deviceRestartNotificationEmail,
    required this.voltageNotificationEnabled,
    required this.voltageNotificationEmail,
    required this.voltageHighThreshold,
    required this.voltageLowThreshold,
    required this.ioxNetEnabled,
    this.deviceStartTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['maintainer_contact_info'] = Variable<String>(maintainerContactInfo);
    map['location'] = Variable<String>(location);
    map['smtp_host'] = Variable<String>(smtpHost);
    map['smtp_port'] = Variable<int>(smtpPort);
    map['smtp_username'] = Variable<String>(smtpUsername);
    map['smtp_password'] = Variable<String>(smtpPassword);
    map['smtp_from_email'] = Variable<String>(smtpFromEmail);
    map['smtp_from_name'] = Variable<String>(smtpFromName);
    map['smtp_use_tls'] = Variable<bool>(smtpUseTls);
    map['smtp_use_start_tls'] = Variable<bool>(smtpUseStartTls);
    map['relay_notification_enabled'] = Variable<bool>(
      relayNotificationEnabled,
    );
    map['relay_notification_email'] = Variable<String>(relayNotificationEmail);
    map['relay_notification_prevent_duplicates'] = Variable<bool>(
      relayNotificationPreventDuplicates,
    );
    map['relay_notification_cooldown_minutes'] = Variable<int>(
      relayNotificationCooldownMinutes,
    );
    map['device_restart_notification_enabled'] = Variable<bool>(
      deviceRestartNotificationEnabled,
    );
    map['device_restart_notification_email'] = Variable<String>(
      deviceRestartNotificationEmail,
    );
    map['voltage_notification_enabled'] = Variable<bool>(
      voltageNotificationEnabled,
    );
    map['voltage_notification_email'] = Variable<String>(
      voltageNotificationEmail,
    );
    map['voltage_high_threshold'] = Variable<double>(voltageHighThreshold);
    map['voltage_low_threshold'] = Variable<double>(voltageLowThreshold);
    map['iox_net_enabled'] = Variable<bool>(ioxNetEnabled);
    if (!nullToAbsent || deviceStartTime != null) {
      map['device_start_time'] = Variable<DateTime>(deviceStartTime);
    }
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      maintainerContactInfo: Value(maintainerContactInfo),
      location: Value(location),
      smtpHost: Value(smtpHost),
      smtpPort: Value(smtpPort),
      smtpUsername: Value(smtpUsername),
      smtpPassword: Value(smtpPassword),
      smtpFromEmail: Value(smtpFromEmail),
      smtpFromName: Value(smtpFromName),
      smtpUseTls: Value(smtpUseTls),
      smtpUseStartTls: Value(smtpUseStartTls),
      relayNotificationEnabled: Value(relayNotificationEnabled),
      relayNotificationEmail: Value(relayNotificationEmail),
      relayNotificationPreventDuplicates: Value(
        relayNotificationPreventDuplicates,
      ),
      relayNotificationCooldownMinutes: Value(relayNotificationCooldownMinutes),
      deviceRestartNotificationEnabled: Value(deviceRestartNotificationEnabled),
      deviceRestartNotificationEmail: Value(deviceRestartNotificationEmail),
      voltageNotificationEnabled: Value(voltageNotificationEnabled),
      voltageNotificationEmail: Value(voltageNotificationEmail),
      voltageHighThreshold: Value(voltageHighThreshold),
      voltageLowThreshold: Value(voltageLowThreshold),
      ioxNetEnabled: Value(ioxNetEnabled),
      deviceStartTime: deviceStartTime == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceStartTime),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      maintainerContactInfo: serializer.fromJson<String>(
        json['maintainerContactInfo'],
      ),
      location: serializer.fromJson<String>(json['location']),
      smtpHost: serializer.fromJson<String>(json['smtpHost']),
      smtpPort: serializer.fromJson<int>(json['smtpPort']),
      smtpUsername: serializer.fromJson<String>(json['smtpUsername']),
      smtpPassword: serializer.fromJson<String>(json['smtpPassword']),
      smtpFromEmail: serializer.fromJson<String>(json['smtpFromEmail']),
      smtpFromName: serializer.fromJson<String>(json['smtpFromName']),
      smtpUseTls: serializer.fromJson<bool>(json['smtpUseTls']),
      smtpUseStartTls: serializer.fromJson<bool>(json['smtpUseStartTls']),
      relayNotificationEnabled: serializer.fromJson<bool>(
        json['relayNotificationEnabled'],
      ),
      relayNotificationEmail: serializer.fromJson<String>(
        json['relayNotificationEmail'],
      ),
      relayNotificationPreventDuplicates: serializer.fromJson<bool>(
        json['relayNotificationPreventDuplicates'],
      ),
      relayNotificationCooldownMinutes: serializer.fromJson<int>(
        json['relayNotificationCooldownMinutes'],
      ),
      deviceRestartNotificationEnabled: serializer.fromJson<bool>(
        json['deviceRestartNotificationEnabled'],
      ),
      deviceRestartNotificationEmail: serializer.fromJson<String>(
        json['deviceRestartNotificationEmail'],
      ),
      voltageNotificationEnabled: serializer.fromJson<bool>(
        json['voltageNotificationEnabled'],
      ),
      voltageNotificationEmail: serializer.fromJson<String>(
        json['voltageNotificationEmail'],
      ),
      voltageHighThreshold: serializer.fromJson<double>(
        json['voltageHighThreshold'],
      ),
      voltageLowThreshold: serializer.fromJson<double>(
        json['voltageLowThreshold'],
      ),
      ioxNetEnabled: serializer.fromJson<bool>(json['ioxNetEnabled']),
      deviceStartTime: serializer.fromJson<DateTime?>(json['deviceStartTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'maintainerContactInfo': serializer.toJson<String>(maintainerContactInfo),
      'location': serializer.toJson<String>(location),
      'smtpHost': serializer.toJson<String>(smtpHost),
      'smtpPort': serializer.toJson<int>(smtpPort),
      'smtpUsername': serializer.toJson<String>(smtpUsername),
      'smtpPassword': serializer.toJson<String>(smtpPassword),
      'smtpFromEmail': serializer.toJson<String>(smtpFromEmail),
      'smtpFromName': serializer.toJson<String>(smtpFromName),
      'smtpUseTls': serializer.toJson<bool>(smtpUseTls),
      'smtpUseStartTls': serializer.toJson<bool>(smtpUseStartTls),
      'relayNotificationEnabled': serializer.toJson<bool>(
        relayNotificationEnabled,
      ),
      'relayNotificationEmail': serializer.toJson<String>(
        relayNotificationEmail,
      ),
      'relayNotificationPreventDuplicates': serializer.toJson<bool>(
        relayNotificationPreventDuplicates,
      ),
      'relayNotificationCooldownMinutes': serializer.toJson<int>(
        relayNotificationCooldownMinutes,
      ),
      'deviceRestartNotificationEnabled': serializer.toJson<bool>(
        deviceRestartNotificationEnabled,
      ),
      'deviceRestartNotificationEmail': serializer.toJson<String>(
        deviceRestartNotificationEmail,
      ),
      'voltageNotificationEnabled': serializer.toJson<bool>(
        voltageNotificationEnabled,
      ),
      'voltageNotificationEmail': serializer.toJson<String>(
        voltageNotificationEmail,
      ),
      'voltageHighThreshold': serializer.toJson<double>(voltageHighThreshold),
      'voltageLowThreshold': serializer.toJson<double>(voltageLowThreshold),
      'ioxNetEnabled': serializer.toJson<bool>(ioxNetEnabled),
      'deviceStartTime': serializer.toJson<DateTime?>(deviceStartTime),
    };
  }

  AppSetting copyWith({
    int? id,
    String? name,
    String? description,
    String? maintainerContactInfo,
    String? location,
    String? smtpHost,
    int? smtpPort,
    String? smtpUsername,
    String? smtpPassword,
    String? smtpFromEmail,
    String? smtpFromName,
    bool? smtpUseTls,
    bool? smtpUseStartTls,
    bool? relayNotificationEnabled,
    String? relayNotificationEmail,
    bool? relayNotificationPreventDuplicates,
    int? relayNotificationCooldownMinutes,
    bool? deviceRestartNotificationEnabled,
    String? deviceRestartNotificationEmail,
    bool? voltageNotificationEnabled,
    String? voltageNotificationEmail,
    double? voltageHighThreshold,
    double? voltageLowThreshold,
    bool? ioxNetEnabled,
    Value<DateTime?> deviceStartTime = const Value.absent(),
  }) => AppSetting(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    maintainerContactInfo: maintainerContactInfo ?? this.maintainerContactInfo,
    location: location ?? this.location,
    smtpHost: smtpHost ?? this.smtpHost,
    smtpPort: smtpPort ?? this.smtpPort,
    smtpUsername: smtpUsername ?? this.smtpUsername,
    smtpPassword: smtpPassword ?? this.smtpPassword,
    smtpFromEmail: smtpFromEmail ?? this.smtpFromEmail,
    smtpFromName: smtpFromName ?? this.smtpFromName,
    smtpUseTls: smtpUseTls ?? this.smtpUseTls,
    smtpUseStartTls: smtpUseStartTls ?? this.smtpUseStartTls,
    relayNotificationEnabled:
        relayNotificationEnabled ?? this.relayNotificationEnabled,
    relayNotificationEmail:
        relayNotificationEmail ?? this.relayNotificationEmail,
    relayNotificationPreventDuplicates:
        relayNotificationPreventDuplicates ??
        this.relayNotificationPreventDuplicates,
    relayNotificationCooldownMinutes:
        relayNotificationCooldownMinutes ??
        this.relayNotificationCooldownMinutes,
    deviceRestartNotificationEnabled:
        deviceRestartNotificationEnabled ??
        this.deviceRestartNotificationEnabled,
    deviceRestartNotificationEmail:
        deviceRestartNotificationEmail ?? this.deviceRestartNotificationEmail,
    voltageNotificationEnabled:
        voltageNotificationEnabled ?? this.voltageNotificationEnabled,
    voltageNotificationEmail:
        voltageNotificationEmail ?? this.voltageNotificationEmail,
    voltageHighThreshold: voltageHighThreshold ?? this.voltageHighThreshold,
    voltageLowThreshold: voltageLowThreshold ?? this.voltageLowThreshold,
    ioxNetEnabled: ioxNetEnabled ?? this.ioxNetEnabled,
    deviceStartTime: deviceStartTime.present
        ? deviceStartTime.value
        : this.deviceStartTime,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      maintainerContactInfo: data.maintainerContactInfo.present
          ? data.maintainerContactInfo.value
          : this.maintainerContactInfo,
      location: data.location.present ? data.location.value : this.location,
      smtpHost: data.smtpHost.present ? data.smtpHost.value : this.smtpHost,
      smtpPort: data.smtpPort.present ? data.smtpPort.value : this.smtpPort,
      smtpUsername: data.smtpUsername.present
          ? data.smtpUsername.value
          : this.smtpUsername,
      smtpPassword: data.smtpPassword.present
          ? data.smtpPassword.value
          : this.smtpPassword,
      smtpFromEmail: data.smtpFromEmail.present
          ? data.smtpFromEmail.value
          : this.smtpFromEmail,
      smtpFromName: data.smtpFromName.present
          ? data.smtpFromName.value
          : this.smtpFromName,
      smtpUseTls: data.smtpUseTls.present
          ? data.smtpUseTls.value
          : this.smtpUseTls,
      smtpUseStartTls: data.smtpUseStartTls.present
          ? data.smtpUseStartTls.value
          : this.smtpUseStartTls,
      relayNotificationEnabled: data.relayNotificationEnabled.present
          ? data.relayNotificationEnabled.value
          : this.relayNotificationEnabled,
      relayNotificationEmail: data.relayNotificationEmail.present
          ? data.relayNotificationEmail.value
          : this.relayNotificationEmail,
      relayNotificationPreventDuplicates:
          data.relayNotificationPreventDuplicates.present
          ? data.relayNotificationPreventDuplicates.value
          : this.relayNotificationPreventDuplicates,
      relayNotificationCooldownMinutes:
          data.relayNotificationCooldownMinutes.present
          ? data.relayNotificationCooldownMinutes.value
          : this.relayNotificationCooldownMinutes,
      deviceRestartNotificationEnabled:
          data.deviceRestartNotificationEnabled.present
          ? data.deviceRestartNotificationEnabled.value
          : this.deviceRestartNotificationEnabled,
      deviceRestartNotificationEmail:
          data.deviceRestartNotificationEmail.present
          ? data.deviceRestartNotificationEmail.value
          : this.deviceRestartNotificationEmail,
      voltageNotificationEnabled: data.voltageNotificationEnabled.present
          ? data.voltageNotificationEnabled.value
          : this.voltageNotificationEnabled,
      voltageNotificationEmail: data.voltageNotificationEmail.present
          ? data.voltageNotificationEmail.value
          : this.voltageNotificationEmail,
      voltageHighThreshold: data.voltageHighThreshold.present
          ? data.voltageHighThreshold.value
          : this.voltageHighThreshold,
      voltageLowThreshold: data.voltageLowThreshold.present
          ? data.voltageLowThreshold.value
          : this.voltageLowThreshold,
      ioxNetEnabled: data.ioxNetEnabled.present
          ? data.ioxNetEnabled.value
          : this.ioxNetEnabled,
      deviceStartTime: data.deviceStartTime.present
          ? data.deviceStartTime.value
          : this.deviceStartTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('maintainerContactInfo: $maintainerContactInfo, ')
          ..write('location: $location, ')
          ..write('smtpHost: $smtpHost, ')
          ..write('smtpPort: $smtpPort, ')
          ..write('smtpUsername: $smtpUsername, ')
          ..write('smtpPassword: $smtpPassword, ')
          ..write('smtpFromEmail: $smtpFromEmail, ')
          ..write('smtpFromName: $smtpFromName, ')
          ..write('smtpUseTls: $smtpUseTls, ')
          ..write('smtpUseStartTls: $smtpUseStartTls, ')
          ..write('relayNotificationEnabled: $relayNotificationEnabled, ')
          ..write('relayNotificationEmail: $relayNotificationEmail, ')
          ..write(
            'relayNotificationPreventDuplicates: $relayNotificationPreventDuplicates, ',
          )
          ..write(
            'relayNotificationCooldownMinutes: $relayNotificationCooldownMinutes, ',
          )
          ..write(
            'deviceRestartNotificationEnabled: $deviceRestartNotificationEnabled, ',
          )
          ..write(
            'deviceRestartNotificationEmail: $deviceRestartNotificationEmail, ',
          )
          ..write('voltageNotificationEnabled: $voltageNotificationEnabled, ')
          ..write('voltageNotificationEmail: $voltageNotificationEmail, ')
          ..write('voltageHighThreshold: $voltageHighThreshold, ')
          ..write('voltageLowThreshold: $voltageLowThreshold, ')
          ..write('ioxNetEnabled: $ioxNetEnabled, ')
          ..write('deviceStartTime: $deviceStartTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    description,
    maintainerContactInfo,
    location,
    smtpHost,
    smtpPort,
    smtpUsername,
    smtpPassword,
    smtpFromEmail,
    smtpFromName,
    smtpUseTls,
    smtpUseStartTls,
    relayNotificationEnabled,
    relayNotificationEmail,
    relayNotificationPreventDuplicates,
    relayNotificationCooldownMinutes,
    deviceRestartNotificationEnabled,
    deviceRestartNotificationEmail,
    voltageNotificationEnabled,
    voltageNotificationEmail,
    voltageHighThreshold,
    voltageLowThreshold,
    ioxNetEnabled,
    deviceStartTime,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.maintainerContactInfo == this.maintainerContactInfo &&
          other.location == this.location &&
          other.smtpHost == this.smtpHost &&
          other.smtpPort == this.smtpPort &&
          other.smtpUsername == this.smtpUsername &&
          other.smtpPassword == this.smtpPassword &&
          other.smtpFromEmail == this.smtpFromEmail &&
          other.smtpFromName == this.smtpFromName &&
          other.smtpUseTls == this.smtpUseTls &&
          other.smtpUseStartTls == this.smtpUseStartTls &&
          other.relayNotificationEnabled == this.relayNotificationEnabled &&
          other.relayNotificationEmail == this.relayNotificationEmail &&
          other.relayNotificationPreventDuplicates ==
              this.relayNotificationPreventDuplicates &&
          other.relayNotificationCooldownMinutes ==
              this.relayNotificationCooldownMinutes &&
          other.deviceRestartNotificationEnabled ==
              this.deviceRestartNotificationEnabled &&
          other.deviceRestartNotificationEmail ==
              this.deviceRestartNotificationEmail &&
          other.voltageNotificationEnabled == this.voltageNotificationEnabled &&
          other.voltageNotificationEmail == this.voltageNotificationEmail &&
          other.voltageHighThreshold == this.voltageHighThreshold &&
          other.voltageLowThreshold == this.voltageLowThreshold &&
          other.ioxNetEnabled == this.ioxNetEnabled &&
          other.deviceStartTime == this.deviceStartTime);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> maintainerContactInfo;
  final Value<String> location;
  final Value<String> smtpHost;
  final Value<int> smtpPort;
  final Value<String> smtpUsername;
  final Value<String> smtpPassword;
  final Value<String> smtpFromEmail;
  final Value<String> smtpFromName;
  final Value<bool> smtpUseTls;
  final Value<bool> smtpUseStartTls;
  final Value<bool> relayNotificationEnabled;
  final Value<String> relayNotificationEmail;
  final Value<bool> relayNotificationPreventDuplicates;
  final Value<int> relayNotificationCooldownMinutes;
  final Value<bool> deviceRestartNotificationEnabled;
  final Value<String> deviceRestartNotificationEmail;
  final Value<bool> voltageNotificationEnabled;
  final Value<String> voltageNotificationEmail;
  final Value<double> voltageHighThreshold;
  final Value<double> voltageLowThreshold;
  final Value<bool> ioxNetEnabled;
  final Value<DateTime?> deviceStartTime;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.maintainerContactInfo = const Value.absent(),
    this.location = const Value.absent(),
    this.smtpHost = const Value.absent(),
    this.smtpPort = const Value.absent(),
    this.smtpUsername = const Value.absent(),
    this.smtpPassword = const Value.absent(),
    this.smtpFromEmail = const Value.absent(),
    this.smtpFromName = const Value.absent(),
    this.smtpUseTls = const Value.absent(),
    this.smtpUseStartTls = const Value.absent(),
    this.relayNotificationEnabled = const Value.absent(),
    this.relayNotificationEmail = const Value.absent(),
    this.relayNotificationPreventDuplicates = const Value.absent(),
    this.relayNotificationCooldownMinutes = const Value.absent(),
    this.deviceRestartNotificationEnabled = const Value.absent(),
    this.deviceRestartNotificationEmail = const Value.absent(),
    this.voltageNotificationEnabled = const Value.absent(),
    this.voltageNotificationEmail = const Value.absent(),
    this.voltageHighThreshold = const Value.absent(),
    this.voltageLowThreshold = const Value.absent(),
    this.ioxNetEnabled = const Value.absent(),
    this.deviceStartTime = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.maintainerContactInfo = const Value.absent(),
    this.location = const Value.absent(),
    this.smtpHost = const Value.absent(),
    this.smtpPort = const Value.absent(),
    this.smtpUsername = const Value.absent(),
    this.smtpPassword = const Value.absent(),
    this.smtpFromEmail = const Value.absent(),
    this.smtpFromName = const Value.absent(),
    this.smtpUseTls = const Value.absent(),
    this.smtpUseStartTls = const Value.absent(),
    this.relayNotificationEnabled = const Value.absent(),
    this.relayNotificationEmail = const Value.absent(),
    this.relayNotificationPreventDuplicates = const Value.absent(),
    this.relayNotificationCooldownMinutes = const Value.absent(),
    this.deviceRestartNotificationEnabled = const Value.absent(),
    this.deviceRestartNotificationEmail = const Value.absent(),
    this.voltageNotificationEnabled = const Value.absent(),
    this.voltageNotificationEmail = const Value.absent(),
    this.voltageHighThreshold = const Value.absent(),
    this.voltageLowThreshold = const Value.absent(),
    this.ioxNetEnabled = const Value.absent(),
    this.deviceStartTime = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? maintainerContactInfo,
    Expression<String>? location,
    Expression<String>? smtpHost,
    Expression<int>? smtpPort,
    Expression<String>? smtpUsername,
    Expression<String>? smtpPassword,
    Expression<String>? smtpFromEmail,
    Expression<String>? smtpFromName,
    Expression<bool>? smtpUseTls,
    Expression<bool>? smtpUseStartTls,
    Expression<bool>? relayNotificationEnabled,
    Expression<String>? relayNotificationEmail,
    Expression<bool>? relayNotificationPreventDuplicates,
    Expression<int>? relayNotificationCooldownMinutes,
    Expression<bool>? deviceRestartNotificationEnabled,
    Expression<String>? deviceRestartNotificationEmail,
    Expression<bool>? voltageNotificationEnabled,
    Expression<String>? voltageNotificationEmail,
    Expression<double>? voltageHighThreshold,
    Expression<double>? voltageLowThreshold,
    Expression<bool>? ioxNetEnabled,
    Expression<DateTime>? deviceStartTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (maintainerContactInfo != null)
        'maintainer_contact_info': maintainerContactInfo,
      if (location != null) 'location': location,
      if (smtpHost != null) 'smtp_host': smtpHost,
      if (smtpPort != null) 'smtp_port': smtpPort,
      if (smtpUsername != null) 'smtp_username': smtpUsername,
      if (smtpPassword != null) 'smtp_password': smtpPassword,
      if (smtpFromEmail != null) 'smtp_from_email': smtpFromEmail,
      if (smtpFromName != null) 'smtp_from_name': smtpFromName,
      if (smtpUseTls != null) 'smtp_use_tls': smtpUseTls,
      if (smtpUseStartTls != null) 'smtp_use_start_tls': smtpUseStartTls,
      if (relayNotificationEnabled != null)
        'relay_notification_enabled': relayNotificationEnabled,
      if (relayNotificationEmail != null)
        'relay_notification_email': relayNotificationEmail,
      if (relayNotificationPreventDuplicates != null)
        'relay_notification_prevent_duplicates':
            relayNotificationPreventDuplicates,
      if (relayNotificationCooldownMinutes != null)
        'relay_notification_cooldown_minutes': relayNotificationCooldownMinutes,
      if (deviceRestartNotificationEnabled != null)
        'device_restart_notification_enabled': deviceRestartNotificationEnabled,
      if (deviceRestartNotificationEmail != null)
        'device_restart_notification_email': deviceRestartNotificationEmail,
      if (voltageNotificationEnabled != null)
        'voltage_notification_enabled': voltageNotificationEnabled,
      if (voltageNotificationEmail != null)
        'voltage_notification_email': voltageNotificationEmail,
      if (voltageHighThreshold != null)
        'voltage_high_threshold': voltageHighThreshold,
      if (voltageLowThreshold != null)
        'voltage_low_threshold': voltageLowThreshold,
      if (ioxNetEnabled != null) 'iox_net_enabled': ioxNetEnabled,
      if (deviceStartTime != null) 'device_start_time': deviceStartTime,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? maintainerContactInfo,
    Value<String>? location,
    Value<String>? smtpHost,
    Value<int>? smtpPort,
    Value<String>? smtpUsername,
    Value<String>? smtpPassword,
    Value<String>? smtpFromEmail,
    Value<String>? smtpFromName,
    Value<bool>? smtpUseTls,
    Value<bool>? smtpUseStartTls,
    Value<bool>? relayNotificationEnabled,
    Value<String>? relayNotificationEmail,
    Value<bool>? relayNotificationPreventDuplicates,
    Value<int>? relayNotificationCooldownMinutes,
    Value<bool>? deviceRestartNotificationEnabled,
    Value<String>? deviceRestartNotificationEmail,
    Value<bool>? voltageNotificationEnabled,
    Value<String>? voltageNotificationEmail,
    Value<double>? voltageHighThreshold,
    Value<double>? voltageLowThreshold,
    Value<bool>? ioxNetEnabled,
    Value<DateTime?>? deviceStartTime,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      maintainerContactInfo:
          maintainerContactInfo ?? this.maintainerContactInfo,
      location: location ?? this.location,
      smtpHost: smtpHost ?? this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      smtpUsername: smtpUsername ?? this.smtpUsername,
      smtpPassword: smtpPassword ?? this.smtpPassword,
      smtpFromEmail: smtpFromEmail ?? this.smtpFromEmail,
      smtpFromName: smtpFromName ?? this.smtpFromName,
      smtpUseTls: smtpUseTls ?? this.smtpUseTls,
      smtpUseStartTls: smtpUseStartTls ?? this.smtpUseStartTls,
      relayNotificationEnabled:
          relayNotificationEnabled ?? this.relayNotificationEnabled,
      relayNotificationEmail:
          relayNotificationEmail ?? this.relayNotificationEmail,
      relayNotificationPreventDuplicates:
          relayNotificationPreventDuplicates ??
          this.relayNotificationPreventDuplicates,
      relayNotificationCooldownMinutes:
          relayNotificationCooldownMinutes ??
          this.relayNotificationCooldownMinutes,
      deviceRestartNotificationEnabled:
          deviceRestartNotificationEnabled ??
          this.deviceRestartNotificationEnabled,
      deviceRestartNotificationEmail:
          deviceRestartNotificationEmail ?? this.deviceRestartNotificationEmail,
      voltageNotificationEnabled:
          voltageNotificationEnabled ?? this.voltageNotificationEnabled,
      voltageNotificationEmail:
          voltageNotificationEmail ?? this.voltageNotificationEmail,
      voltageHighThreshold: voltageHighThreshold ?? this.voltageHighThreshold,
      voltageLowThreshold: voltageLowThreshold ?? this.voltageLowThreshold,
      ioxNetEnabled: ioxNetEnabled ?? this.ioxNetEnabled,
      deviceStartTime: deviceStartTime ?? this.deviceStartTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (maintainerContactInfo.present) {
      map['maintainer_contact_info'] = Variable<String>(
        maintainerContactInfo.value,
      );
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (smtpHost.present) {
      map['smtp_host'] = Variable<String>(smtpHost.value);
    }
    if (smtpPort.present) {
      map['smtp_port'] = Variable<int>(smtpPort.value);
    }
    if (smtpUsername.present) {
      map['smtp_username'] = Variable<String>(smtpUsername.value);
    }
    if (smtpPassword.present) {
      map['smtp_password'] = Variable<String>(smtpPassword.value);
    }
    if (smtpFromEmail.present) {
      map['smtp_from_email'] = Variable<String>(smtpFromEmail.value);
    }
    if (smtpFromName.present) {
      map['smtp_from_name'] = Variable<String>(smtpFromName.value);
    }
    if (smtpUseTls.present) {
      map['smtp_use_tls'] = Variable<bool>(smtpUseTls.value);
    }
    if (smtpUseStartTls.present) {
      map['smtp_use_start_tls'] = Variable<bool>(smtpUseStartTls.value);
    }
    if (relayNotificationEnabled.present) {
      map['relay_notification_enabled'] = Variable<bool>(
        relayNotificationEnabled.value,
      );
    }
    if (relayNotificationEmail.present) {
      map['relay_notification_email'] = Variable<String>(
        relayNotificationEmail.value,
      );
    }
    if (relayNotificationPreventDuplicates.present) {
      map['relay_notification_prevent_duplicates'] = Variable<bool>(
        relayNotificationPreventDuplicates.value,
      );
    }
    if (relayNotificationCooldownMinutes.present) {
      map['relay_notification_cooldown_minutes'] = Variable<int>(
        relayNotificationCooldownMinutes.value,
      );
    }
    if (deviceRestartNotificationEnabled.present) {
      map['device_restart_notification_enabled'] = Variable<bool>(
        deviceRestartNotificationEnabled.value,
      );
    }
    if (deviceRestartNotificationEmail.present) {
      map['device_restart_notification_email'] = Variable<String>(
        deviceRestartNotificationEmail.value,
      );
    }
    if (voltageNotificationEnabled.present) {
      map['voltage_notification_enabled'] = Variable<bool>(
        voltageNotificationEnabled.value,
      );
    }
    if (voltageNotificationEmail.present) {
      map['voltage_notification_email'] = Variable<String>(
        voltageNotificationEmail.value,
      );
    }
    if (voltageHighThreshold.present) {
      map['voltage_high_threshold'] = Variable<double>(
        voltageHighThreshold.value,
      );
    }
    if (voltageLowThreshold.present) {
      map['voltage_low_threshold'] = Variable<double>(
        voltageLowThreshold.value,
      );
    }
    if (ioxNetEnabled.present) {
      map['iox_net_enabled'] = Variable<bool>(ioxNetEnabled.value);
    }
    if (deviceStartTime.present) {
      map['device_start_time'] = Variable<DateTime>(deviceStartTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('maintainerContactInfo: $maintainerContactInfo, ')
          ..write('location: $location, ')
          ..write('smtpHost: $smtpHost, ')
          ..write('smtpPort: $smtpPort, ')
          ..write('smtpUsername: $smtpUsername, ')
          ..write('smtpPassword: $smtpPassword, ')
          ..write('smtpFromEmail: $smtpFromEmail, ')
          ..write('smtpFromName: $smtpFromName, ')
          ..write('smtpUseTls: $smtpUseTls, ')
          ..write('smtpUseStartTls: $smtpUseStartTls, ')
          ..write('relayNotificationEnabled: $relayNotificationEnabled, ')
          ..write('relayNotificationEmail: $relayNotificationEmail, ')
          ..write(
            'relayNotificationPreventDuplicates: $relayNotificationPreventDuplicates, ',
          )
          ..write(
            'relayNotificationCooldownMinutes: $relayNotificationCooldownMinutes, ',
          )
          ..write(
            'deviceRestartNotificationEnabled: $deviceRestartNotificationEnabled, ',
          )
          ..write(
            'deviceRestartNotificationEmail: $deviceRestartNotificationEmail, ',
          )
          ..write('voltageNotificationEnabled: $voltageNotificationEnabled, ')
          ..write('voltageNotificationEmail: $voltageNotificationEmail, ')
          ..write('voltageHighThreshold: $voltageHighThreshold, ')
          ..write('voltageLowThreshold: $voltageLowThreshold, ')
          ..write('ioxNetEnabled: $ioxNetEnabled, ')
          ..write('deviceStartTime: $deviceStartTime')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, username, passwordHash, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String username;
  final String passwordHash;
  final DateTime createdAt;
  const User({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['username'] = Variable<String>(username);
    map['password_hash'] = Variable<String>(passwordHash);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      username: Value(username),
      passwordHash: Value(passwordHash),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'username': serializer.toJson<String>(username),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? passwordHash,
    DateTime? createdAt,
  }) => User(
    id: id ?? this.id,
    username: username ?? this.username,
    passwordHash: passwordHash ?? this.passwordHash,
    createdAt: createdAt ?? this.createdAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, username, passwordHash, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.username == this.username &&
          other.passwordHash == this.passwordHash &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> username;
  final Value<String> passwordHash;
  final Value<DateTime> createdAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String username,
    required String passwordHash,
    required DateTime createdAt,
  }) : username = Value(username),
       passwordHash = Value(passwordHash),
       createdAt = Value(createdAt);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? username,
    Expression<String>? passwordHash,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? username,
    Value<String>? passwordHash,
    Value<DateTime>? createdAt,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    token,
    createdAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int id;
  final int userId;
  final String token;
  final DateTime createdAt;
  final DateTime expiresAt;
  const Session({
    required this.id,
    required this.userId,
    required this.token,
    required this.createdAt,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['token'] = Variable<String>(token);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      userId: Value(userId),
      token: Value(token),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      token: serializer.fromJson<String>(json['token']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'token': serializer.toJson<String>(token),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
    };
  }

  Session copyWith({
    int? id,
    int? userId,
    String? token,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) => Session(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    token: token ?? this.token,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      token: data.token.present ? data.token.value : this.token,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('token: $token, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, token, createdAt, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.token == this.token &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<int> userId;
  final Value<String> token;
  final Value<DateTime> createdAt;
  final Value<DateTime> expiresAt;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.token = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required String token,
    required DateTime createdAt,
    required DateTime expiresAt,
  }) : userId = Value(userId),
       token = Value(token),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? token,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? expiresAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (token != null) 'token': token,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<String>? token,
    Value<DateTime>? createdAt,
    Value<DateTime>? expiresAt,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('token: $token, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }
}

class $PortForwardsTable extends PortForwards
    with TableInfo<$PortForwardsTable, PortForward> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortForwardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalPortStartMeta = const VerificationMeta(
    'externalPortStart',
  );
  @override
  late final GeneratedColumn<int> externalPortStart = GeneratedColumn<int>(
    'external_port_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalPortEndMeta = const VerificationMeta(
    'externalPortEnd',
  );
  @override
  late final GeneratedColumn<int> externalPortEnd = GeneratedColumn<int>(
    'external_port_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _internalPortStartMeta = const VerificationMeta(
    'internalPortStart',
  );
  @override
  late final GeneratedColumn<int> internalPortStart = GeneratedColumn<int>(
    'internal_port_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _internalPortEndMeta = const VerificationMeta(
    'internalPortEnd',
  );
  @override
  late final GeneratedColumn<int> internalPortEnd = GeneratedColumn<int>(
    'internal_port_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetHostMeta = const VerificationMeta(
    'targetHost',
  );
  @override
  late final GeneratedColumn<String> targetHost = GeneratedColumn<String>(
    'target_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tcp'),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    externalPortStart,
    externalPortEnd,
    internalPortStart,
    internalPortEnd,
    targetHost,
    protocol,
    isEnabled,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'port_forwards';
  @override
  VerificationContext validateIntegrity(
    Insertable<PortForward> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('external_port_start')) {
      context.handle(
        _externalPortStartMeta,
        externalPortStart.isAcceptableOrUnknown(
          data['external_port_start']!,
          _externalPortStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_externalPortStartMeta);
    }
    if (data.containsKey('external_port_end')) {
      context.handle(
        _externalPortEndMeta,
        externalPortEnd.isAcceptableOrUnknown(
          data['external_port_end']!,
          _externalPortEndMeta,
        ),
      );
    }
    if (data.containsKey('internal_port_start')) {
      context.handle(
        _internalPortStartMeta,
        internalPortStart.isAcceptableOrUnknown(
          data['internal_port_start']!,
          _internalPortStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_internalPortStartMeta);
    }
    if (data.containsKey('internal_port_end')) {
      context.handle(
        _internalPortEndMeta,
        internalPortEnd.isAcceptableOrUnknown(
          data['internal_port_end']!,
          _internalPortEndMeta,
        ),
      );
    }
    if (data.containsKey('target_host')) {
      context.handle(
        _targetHostMeta,
        targetHost.isAcceptableOrUnknown(data['target_host']!, _targetHostMeta),
      );
    } else if (isInserting) {
      context.missing(_targetHostMeta);
    }
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortForward map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortForward(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      externalPortStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}external_port_start'],
      )!,
      externalPortEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}external_port_end'],
      ),
      internalPortStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}internal_port_start'],
      )!,
      internalPortEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}internal_port_end'],
      ),
      targetHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_host'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $PortForwardsTable createAlias(String alias) {
    return $PortForwardsTable(attachedDatabase, alias);
  }
}

class PortForward extends DataClass implements Insertable<PortForward> {
  final int id;
  final String name;
  final int externalPortStart;
  final int? externalPortEnd;
  final int internalPortStart;
  final int? internalPortEnd;
  final String targetHost;
  final String protocol;
  final bool isEnabled;
  final String? description;
  const PortForward({
    required this.id,
    required this.name,
    required this.externalPortStart,
    this.externalPortEnd,
    required this.internalPortStart,
    this.internalPortEnd,
    required this.targetHost,
    required this.protocol,
    required this.isEnabled,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['external_port_start'] = Variable<int>(externalPortStart);
    if (!nullToAbsent || externalPortEnd != null) {
      map['external_port_end'] = Variable<int>(externalPortEnd);
    }
    map['internal_port_start'] = Variable<int>(internalPortStart);
    if (!nullToAbsent || internalPortEnd != null) {
      map['internal_port_end'] = Variable<int>(internalPortEnd);
    }
    map['target_host'] = Variable<String>(targetHost);
    map['protocol'] = Variable<String>(protocol);
    map['is_enabled'] = Variable<bool>(isEnabled);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  PortForwardsCompanion toCompanion(bool nullToAbsent) {
    return PortForwardsCompanion(
      id: Value(id),
      name: Value(name),
      externalPortStart: Value(externalPortStart),
      externalPortEnd: externalPortEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(externalPortEnd),
      internalPortStart: Value(internalPortStart),
      internalPortEnd: internalPortEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(internalPortEnd),
      targetHost: Value(targetHost),
      protocol: Value(protocol),
      isEnabled: Value(isEnabled),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory PortForward.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortForward(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      externalPortStart: serializer.fromJson<int>(json['externalPortStart']),
      externalPortEnd: serializer.fromJson<int?>(json['externalPortEnd']),
      internalPortStart: serializer.fromJson<int>(json['internalPortStart']),
      internalPortEnd: serializer.fromJson<int?>(json['internalPortEnd']),
      targetHost: serializer.fromJson<String>(json['targetHost']),
      protocol: serializer.fromJson<String>(json['protocol']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'externalPortStart': serializer.toJson<int>(externalPortStart),
      'externalPortEnd': serializer.toJson<int?>(externalPortEnd),
      'internalPortStart': serializer.toJson<int>(internalPortStart),
      'internalPortEnd': serializer.toJson<int?>(internalPortEnd),
      'targetHost': serializer.toJson<String>(targetHost),
      'protocol': serializer.toJson<String>(protocol),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'description': serializer.toJson<String?>(description),
    };
  }

  PortForward copyWith({
    int? id,
    String? name,
    int? externalPortStart,
    Value<int?> externalPortEnd = const Value.absent(),
    int? internalPortStart,
    Value<int?> internalPortEnd = const Value.absent(),
    String? targetHost,
    String? protocol,
    bool? isEnabled,
    Value<String?> description = const Value.absent(),
  }) => PortForward(
    id: id ?? this.id,
    name: name ?? this.name,
    externalPortStart: externalPortStart ?? this.externalPortStart,
    externalPortEnd: externalPortEnd.present
        ? externalPortEnd.value
        : this.externalPortEnd,
    internalPortStart: internalPortStart ?? this.internalPortStart,
    internalPortEnd: internalPortEnd.present
        ? internalPortEnd.value
        : this.internalPortEnd,
    targetHost: targetHost ?? this.targetHost,
    protocol: protocol ?? this.protocol,
    isEnabled: isEnabled ?? this.isEnabled,
    description: description.present ? description.value : this.description,
  );
  PortForward copyWithCompanion(PortForwardsCompanion data) {
    return PortForward(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      externalPortStart: data.externalPortStart.present
          ? data.externalPortStart.value
          : this.externalPortStart,
      externalPortEnd: data.externalPortEnd.present
          ? data.externalPortEnd.value
          : this.externalPortEnd,
      internalPortStart: data.internalPortStart.present
          ? data.internalPortStart.value
          : this.internalPortStart,
      internalPortEnd: data.internalPortEnd.present
          ? data.internalPortEnd.value
          : this.internalPortEnd,
      targetHost: data.targetHost.present
          ? data.targetHost.value
          : this.targetHost,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortForward(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('externalPortStart: $externalPortStart, ')
          ..write('externalPortEnd: $externalPortEnd, ')
          ..write('internalPortStart: $internalPortStart, ')
          ..write('internalPortEnd: $internalPortEnd, ')
          ..write('targetHost: $targetHost, ')
          ..write('protocol: $protocol, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    externalPortStart,
    externalPortEnd,
    internalPortStart,
    internalPortEnd,
    targetHost,
    protocol,
    isEnabled,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortForward &&
          other.id == this.id &&
          other.name == this.name &&
          other.externalPortStart == this.externalPortStart &&
          other.externalPortEnd == this.externalPortEnd &&
          other.internalPortStart == this.internalPortStart &&
          other.internalPortEnd == this.internalPortEnd &&
          other.targetHost == this.targetHost &&
          other.protocol == this.protocol &&
          other.isEnabled == this.isEnabled &&
          other.description == this.description);
}

class PortForwardsCompanion extends UpdateCompanion<PortForward> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> externalPortStart;
  final Value<int?> externalPortEnd;
  final Value<int> internalPortStart;
  final Value<int?> internalPortEnd;
  final Value<String> targetHost;
  final Value<String> protocol;
  final Value<bool> isEnabled;
  final Value<String?> description;
  const PortForwardsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.externalPortStart = const Value.absent(),
    this.externalPortEnd = const Value.absent(),
    this.internalPortStart = const Value.absent(),
    this.internalPortEnd = const Value.absent(),
    this.targetHost = const Value.absent(),
    this.protocol = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.description = const Value.absent(),
  });
  PortForwardsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int externalPortStart,
    this.externalPortEnd = const Value.absent(),
    required int internalPortStart,
    this.internalPortEnd = const Value.absent(),
    required String targetHost,
    this.protocol = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.description = const Value.absent(),
  }) : name = Value(name),
       externalPortStart = Value(externalPortStart),
       internalPortStart = Value(internalPortStart),
       targetHost = Value(targetHost);
  static Insertable<PortForward> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? externalPortStart,
    Expression<int>? externalPortEnd,
    Expression<int>? internalPortStart,
    Expression<int>? internalPortEnd,
    Expression<String>? targetHost,
    Expression<String>? protocol,
    Expression<bool>? isEnabled,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (externalPortStart != null) 'external_port_start': externalPortStart,
      if (externalPortEnd != null) 'external_port_end': externalPortEnd,
      if (internalPortStart != null) 'internal_port_start': internalPortStart,
      if (internalPortEnd != null) 'internal_port_end': internalPortEnd,
      if (targetHost != null) 'target_host': targetHost,
      if (protocol != null) 'protocol': protocol,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (description != null) 'description': description,
    });
  }

  PortForwardsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? externalPortStart,
    Value<int?>? externalPortEnd,
    Value<int>? internalPortStart,
    Value<int?>? internalPortEnd,
    Value<String>? targetHost,
    Value<String>? protocol,
    Value<bool>? isEnabled,
    Value<String?>? description,
  }) {
    return PortForwardsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      externalPortStart: externalPortStart ?? this.externalPortStart,
      externalPortEnd: externalPortEnd ?? this.externalPortEnd,
      internalPortStart: internalPortStart ?? this.internalPortStart,
      internalPortEnd: internalPortEnd ?? this.internalPortEnd,
      targetHost: targetHost ?? this.targetHost,
      protocol: protocol ?? this.protocol,
      isEnabled: isEnabled ?? this.isEnabled,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (externalPortStart.present) {
      map['external_port_start'] = Variable<int>(externalPortStart.value);
    }
    if (externalPortEnd.present) {
      map['external_port_end'] = Variable<int>(externalPortEnd.value);
    }
    if (internalPortStart.present) {
      map['internal_port_start'] = Variable<int>(internalPortStart.value);
    }
    if (internalPortEnd.present) {
      map['internal_port_end'] = Variable<int>(internalPortEnd.value);
    }
    if (targetHost.present) {
      map['target_host'] = Variable<String>(targetHost.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortForwardsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('externalPortStart: $externalPortStart, ')
          ..write('externalPortEnd: $externalPortEnd, ')
          ..write('internalPortStart: $internalPortStart, ')
          ..write('internalPortEnd: $internalPortEnd, ')
          ..write('targetHost: $targetHost, ')
          ..write('protocol: $protocol, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $VoltageReadingsTable extends VoltageReadings
    with TableInfo<$VoltageReadingsTable, VoltageReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoltageReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voltageMeta = const VerificationMeta(
    'voltage',
  );
  @override
  late final GeneratedColumn<double> voltage = GeneratedColumn<double>(
    'voltage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, timestamp, voltage];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voltage_readings';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoltageReading> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('voltage')) {
      context.handle(
        _voltageMeta,
        voltage.isAcceptableOrUnknown(data['voltage']!, _voltageMeta),
      );
    } else if (isInserting) {
      context.missing(_voltageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoltageReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoltageReading(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      voltage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}voltage'],
      )!,
    );
  }

  @override
  $VoltageReadingsTable createAlias(String alias) {
    return $VoltageReadingsTable(attachedDatabase, alias);
  }
}

class VoltageReading extends DataClass implements Insertable<VoltageReading> {
  final int id;
  final DateTime timestamp;
  final double voltage;
  const VoltageReading({
    required this.id,
    required this.timestamp,
    required this.voltage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['voltage'] = Variable<double>(voltage);
    return map;
  }

  VoltageReadingsCompanion toCompanion(bool nullToAbsent) {
    return VoltageReadingsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      voltage: Value(voltage),
    );
  }

  factory VoltageReading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoltageReading(
      id: serializer.fromJson<int>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      voltage: serializer.fromJson<double>(json['voltage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'voltage': serializer.toJson<double>(voltage),
    };
  }

  VoltageReading copyWith({int? id, DateTime? timestamp, double? voltage}) =>
      VoltageReading(
        id: id ?? this.id,
        timestamp: timestamp ?? this.timestamp,
        voltage: voltage ?? this.voltage,
      );
  VoltageReading copyWithCompanion(VoltageReadingsCompanion data) {
    return VoltageReading(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      voltage: data.voltage.present ? data.voltage.value : this.voltage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoltageReading(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('voltage: $voltage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timestamp, voltage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoltageReading &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.voltage == this.voltage);
}

class VoltageReadingsCompanion extends UpdateCompanion<VoltageReading> {
  final Value<int> id;
  final Value<DateTime> timestamp;
  final Value<double> voltage;
  const VoltageReadingsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.voltage = const Value.absent(),
  });
  VoltageReadingsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime timestamp,
    required double voltage,
  }) : timestamp = Value(timestamp),
       voltage = Value(voltage);
  static Insertable<VoltageReading> custom({
    Expression<int>? id,
    Expression<DateTime>? timestamp,
    Expression<double>? voltage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (voltage != null) 'voltage': voltage,
    });
  }

  VoltageReadingsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? timestamp,
    Value<double>? voltage,
  }) {
    return VoltageReadingsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      voltage: voltage ?? this.voltage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (voltage.present) {
      map['voltage'] = Variable<double>(voltage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoltageReadingsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('voltage: $voltage')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RelaysTable relays = $RelaysTable(this);
  late final $RelayRulesTable relayRules = $RelayRulesTable(this);
  late final $RelayEventsTable relayEvents = $RelayEventsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $PortForwardsTable portForwards = $PortForwardsTable(this);
  late final $VoltageReadingsTable voltageReadings = $VoltageReadingsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    relays,
    relayRules,
    relayEvents,
    appSettings,
    users,
    sessions,
    portForwards,
    voltageReadings,
  ];
}

typedef $$RelaysTableCreateCompanionBuilder =
    RelaysCompanion Function({
      Value<int> id,
      required int relayNumber,
      required String name,
      Value<int> state,
      required int gpioPin,
      Value<bool> showCycleOption,
      Value<bool> showOnOffOption,
      Value<bool> showOnHomeScreen,
      Value<int> cycleDurationSec,
      Value<bool> redIsEnergized,
      Value<String> onText,
      Value<String> offText,
      Value<int> defaultRelayState,
      Value<String?> cycleButtonLabel,
      Value<String?> turnOnButtonLabel,
      Value<String?> turnOffButtonLabel,
    });
typedef $$RelaysTableUpdateCompanionBuilder =
    RelaysCompanion Function({
      Value<int> id,
      Value<int> relayNumber,
      Value<String> name,
      Value<int> state,
      Value<int> gpioPin,
      Value<bool> showCycleOption,
      Value<bool> showOnOffOption,
      Value<bool> showOnHomeScreen,
      Value<int> cycleDurationSec,
      Value<bool> redIsEnergized,
      Value<String> onText,
      Value<String> offText,
      Value<int> defaultRelayState,
      Value<String?> cycleButtonLabel,
      Value<String?> turnOnButtonLabel,
      Value<String?> turnOffButtonLabel,
    });

final class $$RelaysTableReferences
    extends BaseReferences<_$AppDatabase, $RelaysTable, Relay> {
  $$RelaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RelayRulesTable, List<RelayRule>>
  _relayRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.relayRules,
    aliasName: $_aliasNameGenerator(db.relays.id, db.relayRules.relayId),
  );

  $$RelayRulesTableProcessedTableManager get relayRulesRefs {
    final manager = $$RelayRulesTableTableManager(
      $_db,
      $_db.relayRules,
    ).filter((f) => f.relayId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_relayRulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RelayEventsTable, List<RelayEvent>>
  _relayEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.relayEvents,
    aliasName: $_aliasNameGenerator(db.relays.id, db.relayEvents.relayId),
  );

  $$RelayEventsTableProcessedTableManager get relayEventsRefs {
    final manager = $$RelayEventsTableTableManager(
      $_db,
      $_db.relayEvents,
    ).filter((f) => f.relayId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_relayEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RelaysTableFilterComposer
    extends Composer<_$AppDatabase, $RelaysTable> {
  $$RelaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get relayNumber => $composableBuilder(
    column: $table.relayNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gpioPin => $composableBuilder(
    column: $table.gpioPin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showCycleOption => $composableBuilder(
    column: $table.showCycleOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showOnOffOption => $composableBuilder(
    column: $table.showOnOffOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showOnHomeScreen => $composableBuilder(
    column: $table.showOnHomeScreen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleDurationSec => $composableBuilder(
    column: $table.cycleDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get redIsEnergized => $composableBuilder(
    column: $table.redIsEnergized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onText => $composableBuilder(
    column: $table.onText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get offText => $composableBuilder(
    column: $table.offText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultRelayState => $composableBuilder(
    column: $table.defaultRelayState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleButtonLabel => $composableBuilder(
    column: $table.cycleButtonLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get turnOnButtonLabel => $composableBuilder(
    column: $table.turnOnButtonLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get turnOffButtonLabel => $composableBuilder(
    column: $table.turnOffButtonLabel,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> relayRulesRefs(
    Expression<bool> Function($$RelayRulesTableFilterComposer f) f,
  ) {
    final $$RelayRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.relayRules,
      getReferencedColumn: (t) => t.relayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelayRulesTableFilterComposer(
            $db: $db,
            $table: $db.relayRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> relayEventsRefs(
    Expression<bool> Function($$RelayEventsTableFilterComposer f) f,
  ) {
    final $$RelayEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.relayEvents,
      getReferencedColumn: (t) => t.relayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelayEventsTableFilterComposer(
            $db: $db,
            $table: $db.relayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RelaysTableOrderingComposer
    extends Composer<_$AppDatabase, $RelaysTable> {
  $$RelaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get relayNumber => $composableBuilder(
    column: $table.relayNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gpioPin => $composableBuilder(
    column: $table.gpioPin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showCycleOption => $composableBuilder(
    column: $table.showCycleOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showOnOffOption => $composableBuilder(
    column: $table.showOnOffOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showOnHomeScreen => $composableBuilder(
    column: $table.showOnHomeScreen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleDurationSec => $composableBuilder(
    column: $table.cycleDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get redIsEnergized => $composableBuilder(
    column: $table.redIsEnergized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onText => $composableBuilder(
    column: $table.onText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get offText => $composableBuilder(
    column: $table.offText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultRelayState => $composableBuilder(
    column: $table.defaultRelayState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleButtonLabel => $composableBuilder(
    column: $table.cycleButtonLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get turnOnButtonLabel => $composableBuilder(
    column: $table.turnOnButtonLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get turnOffButtonLabel => $composableBuilder(
    column: $table.turnOffButtonLabel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelaysTable> {
  $$RelaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get relayNumber => $composableBuilder(
    column: $table.relayNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get gpioPin =>
      $composableBuilder(column: $table.gpioPin, builder: (column) => column);

  GeneratedColumn<bool> get showCycleOption => $composableBuilder(
    column: $table.showCycleOption,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showOnOffOption => $composableBuilder(
    column: $table.showOnOffOption,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showOnHomeScreen => $composableBuilder(
    column: $table.showOnHomeScreen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cycleDurationSec => $composableBuilder(
    column: $table.cycleDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get redIsEnergized => $composableBuilder(
    column: $table.redIsEnergized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get onText =>
      $composableBuilder(column: $table.onText, builder: (column) => column);

  GeneratedColumn<String> get offText =>
      $composableBuilder(column: $table.offText, builder: (column) => column);

  GeneratedColumn<int> get defaultRelayState => $composableBuilder(
    column: $table.defaultRelayState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cycleButtonLabel => $composableBuilder(
    column: $table.cycleButtonLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get turnOnButtonLabel => $composableBuilder(
    column: $table.turnOnButtonLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get turnOffButtonLabel => $composableBuilder(
    column: $table.turnOffButtonLabel,
    builder: (column) => column,
  );

  Expression<T> relayRulesRefs<T extends Object>(
    Expression<T> Function($$RelayRulesTableAnnotationComposer a) f,
  ) {
    final $$RelayRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.relayRules,
      getReferencedColumn: (t) => t.relayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelayRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.relayRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> relayEventsRefs<T extends Object>(
    Expression<T> Function($$RelayEventsTableAnnotationComposer a) f,
  ) {
    final $$RelayEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.relayEvents,
      getReferencedColumn: (t) => t.relayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelayEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.relayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RelaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelaysTable,
          Relay,
          $$RelaysTableFilterComposer,
          $$RelaysTableOrderingComposer,
          $$RelaysTableAnnotationComposer,
          $$RelaysTableCreateCompanionBuilder,
          $$RelaysTableUpdateCompanionBuilder,
          (Relay, $$RelaysTableReferences),
          Relay,
          PrefetchHooks Function({bool relayRulesRefs, bool relayEventsRefs})
        > {
  $$RelaysTableTableManager(_$AppDatabase db, $RelaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> relayNumber = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<int> gpioPin = const Value.absent(),
                Value<bool> showCycleOption = const Value.absent(),
                Value<bool> showOnOffOption = const Value.absent(),
                Value<bool> showOnHomeScreen = const Value.absent(),
                Value<int> cycleDurationSec = const Value.absent(),
                Value<bool> redIsEnergized = const Value.absent(),
                Value<String> onText = const Value.absent(),
                Value<String> offText = const Value.absent(),
                Value<int> defaultRelayState = const Value.absent(),
                Value<String?> cycleButtonLabel = const Value.absent(),
                Value<String?> turnOnButtonLabel = const Value.absent(),
                Value<String?> turnOffButtonLabel = const Value.absent(),
              }) => RelaysCompanion(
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
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int relayNumber,
                required String name,
                Value<int> state = const Value.absent(),
                required int gpioPin,
                Value<bool> showCycleOption = const Value.absent(),
                Value<bool> showOnOffOption = const Value.absent(),
                Value<bool> showOnHomeScreen = const Value.absent(),
                Value<int> cycleDurationSec = const Value.absent(),
                Value<bool> redIsEnergized = const Value.absent(),
                Value<String> onText = const Value.absent(),
                Value<String> offText = const Value.absent(),
                Value<int> defaultRelayState = const Value.absent(),
                Value<String?> cycleButtonLabel = const Value.absent(),
                Value<String?> turnOnButtonLabel = const Value.absent(),
                Value<String?> turnOffButtonLabel = const Value.absent(),
              }) => RelaysCompanion.insert(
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
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$RelaysTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({relayRulesRefs = false, relayEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (relayRulesRefs) db.relayRules,
                    if (relayEventsRefs) db.relayEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (relayRulesRefs)
                        await $_getPrefetchedData<
                          Relay,
                          $RelaysTable,
                          RelayRule
                        >(
                          currentTable: table,
                          referencedTable: $$RelaysTableReferences
                              ._relayRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RelaysTableReferences(
                                db,
                                table,
                                p0,
                              ).relayRulesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.relayId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (relayEventsRefs)
                        await $_getPrefetchedData<
                          Relay,
                          $RelaysTable,
                          RelayEvent
                        >(
                          currentTable: table,
                          referencedTable: $$RelaysTableReferences
                              ._relayEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RelaysTableReferences(
                                db,
                                table,
                                p0,
                              ).relayEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.relayId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RelaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelaysTable,
      Relay,
      $$RelaysTableFilterComposer,
      $$RelaysTableOrderingComposer,
      $$RelaysTableAnnotationComposer,
      $$RelaysTableCreateCompanionBuilder,
      $$RelaysTableUpdateCompanionBuilder,
      (Relay, $$RelaysTableReferences),
      Relay,
      PrefetchHooks Function({bool relayRulesRefs, bool relayEventsRefs})
    >;
typedef $$RelayRulesTableCreateCompanionBuilder =
    RelayRulesCompanion Function({
      Value<int> id,
      required int relayId,
      Value<int> action,
      Value<int> trigger,
      Value<int> hour,
      Value<int> minute,
      Value<int> weekDay,
      Value<bool> disabled,
      Value<String?> days,
      Value<int> pingInequality,
      Value<String> pingAddress1,
      Value<String> pingAddress2,
      Value<int> pingFrequency,
      Value<int> pingFailuresBeforeAction,
      Value<int> pingWaitAfterActionSeconds,
      Value<int> retryCount,
    });
typedef $$RelayRulesTableUpdateCompanionBuilder =
    RelayRulesCompanion Function({
      Value<int> id,
      Value<int> relayId,
      Value<int> action,
      Value<int> trigger,
      Value<int> hour,
      Value<int> minute,
      Value<int> weekDay,
      Value<bool> disabled,
      Value<String?> days,
      Value<int> pingInequality,
      Value<String> pingAddress1,
      Value<String> pingAddress2,
      Value<int> pingFrequency,
      Value<int> pingFailuresBeforeAction,
      Value<int> pingWaitAfterActionSeconds,
      Value<int> retryCount,
    });

final class $$RelayRulesTableReferences
    extends BaseReferences<_$AppDatabase, $RelayRulesTable, RelayRule> {
  $$RelayRulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RelaysTable _relayIdTable(_$AppDatabase db) => db.relays.createAlias(
    $_aliasNameGenerator(db.relayRules.relayId, db.relays.id),
  );

  $$RelaysTableProcessedTableManager get relayId {
    final $_column = $_itemColumn<int>('relay_id')!;

    final manager = $$RelaysTableTableManager(
      $_db,
      $_db.relays,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_relayIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RelayRulesTableFilterComposer
    extends Composer<_$AppDatabase, $RelayRulesTable> {
  $$RelayRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekDay => $composableBuilder(
    column: $table.weekDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get disabled => $composableBuilder(
    column: $table.disabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pingInequality => $composableBuilder(
    column: $table.pingInequality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pingAddress1 => $composableBuilder(
    column: $table.pingAddress1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pingAddress2 => $composableBuilder(
    column: $table.pingAddress2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pingFrequency => $composableBuilder(
    column: $table.pingFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pingFailuresBeforeAction => $composableBuilder(
    column: $table.pingFailuresBeforeAction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pingWaitAfterActionSeconds => $composableBuilder(
    column: $table.pingWaitAfterActionSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  $$RelaysTableFilterComposer get relayId {
    final $$RelaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relayId,
      referencedTable: $db.relays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelaysTableFilterComposer(
            $db: $db,
            $table: $db.relays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelayRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RelayRulesTable> {
  $$RelayRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekDay => $composableBuilder(
    column: $table.weekDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get disabled => $composableBuilder(
    column: $table.disabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pingInequality => $composableBuilder(
    column: $table.pingInequality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pingAddress1 => $composableBuilder(
    column: $table.pingAddress1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pingAddress2 => $composableBuilder(
    column: $table.pingAddress2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pingFrequency => $composableBuilder(
    column: $table.pingFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pingFailuresBeforeAction => $composableBuilder(
    column: $table.pingFailuresBeforeAction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pingWaitAfterActionSeconds => $composableBuilder(
    column: $table.pingWaitAfterActionSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$RelaysTableOrderingComposer get relayId {
    final $$RelaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relayId,
      referencedTable: $db.relays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelaysTableOrderingComposer(
            $db: $db,
            $table: $db.relays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelayRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelayRulesTable> {
  $$RelayRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<int> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<int> get weekDay =>
      $composableBuilder(column: $table.weekDay, builder: (column) => column);

  GeneratedColumn<bool> get disabled =>
      $composableBuilder(column: $table.disabled, builder: (column) => column);

  GeneratedColumn<String> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<int> get pingInequality => $composableBuilder(
    column: $table.pingInequality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pingAddress1 => $composableBuilder(
    column: $table.pingAddress1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pingAddress2 => $composableBuilder(
    column: $table.pingAddress2,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pingFrequency => $composableBuilder(
    column: $table.pingFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pingFailuresBeforeAction => $composableBuilder(
    column: $table.pingFailuresBeforeAction,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pingWaitAfterActionSeconds => $composableBuilder(
    column: $table.pingWaitAfterActionSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  $$RelaysTableAnnotationComposer get relayId {
    final $$RelaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relayId,
      referencedTable: $db.relays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelaysTableAnnotationComposer(
            $db: $db,
            $table: $db.relays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelayRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelayRulesTable,
          RelayRule,
          $$RelayRulesTableFilterComposer,
          $$RelayRulesTableOrderingComposer,
          $$RelayRulesTableAnnotationComposer,
          $$RelayRulesTableCreateCompanionBuilder,
          $$RelayRulesTableUpdateCompanionBuilder,
          (RelayRule, $$RelayRulesTableReferences),
          RelayRule,
          PrefetchHooks Function({bool relayId})
        > {
  $$RelayRulesTableTableManager(_$AppDatabase db, $RelayRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelayRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelayRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelayRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> relayId = const Value.absent(),
                Value<int> action = const Value.absent(),
                Value<int> trigger = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<int> weekDay = const Value.absent(),
                Value<bool> disabled = const Value.absent(),
                Value<String?> days = const Value.absent(),
                Value<int> pingInequality = const Value.absent(),
                Value<String> pingAddress1 = const Value.absent(),
                Value<String> pingAddress2 = const Value.absent(),
                Value<int> pingFrequency = const Value.absent(),
                Value<int> pingFailuresBeforeAction = const Value.absent(),
                Value<int> pingWaitAfterActionSeconds = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
              }) => RelayRulesCompanion(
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
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int relayId,
                Value<int> action = const Value.absent(),
                Value<int> trigger = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<int> weekDay = const Value.absent(),
                Value<bool> disabled = const Value.absent(),
                Value<String?> days = const Value.absent(),
                Value<int> pingInequality = const Value.absent(),
                Value<String> pingAddress1 = const Value.absent(),
                Value<String> pingAddress2 = const Value.absent(),
                Value<int> pingFrequency = const Value.absent(),
                Value<int> pingFailuresBeforeAction = const Value.absent(),
                Value<int> pingWaitAfterActionSeconds = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
              }) => RelayRulesCompanion.insert(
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
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RelayRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({relayId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (relayId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.relayId,
                                referencedTable: $$RelayRulesTableReferences
                                    ._relayIdTable(db),
                                referencedColumn: $$RelayRulesTableReferences
                                    ._relayIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RelayRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelayRulesTable,
      RelayRule,
      $$RelayRulesTableFilterComposer,
      $$RelayRulesTableOrderingComposer,
      $$RelayRulesTableAnnotationComposer,
      $$RelayRulesTableCreateCompanionBuilder,
      $$RelayRulesTableUpdateCompanionBuilder,
      (RelayRule, $$RelayRulesTableReferences),
      RelayRule,
      PrefetchHooks Function({bool relayId})
    >;
typedef $$RelayEventsTableCreateCompanionBuilder =
    RelayEventsCompanion Function({
      Value<int> id,
      required int relayId,
      required DateTime timestamp,
      required int state,
      required int triggerSource,
      Value<String?> reason,
      Value<int?> ruleId,
    });
typedef $$RelayEventsTableUpdateCompanionBuilder =
    RelayEventsCompanion Function({
      Value<int> id,
      Value<int> relayId,
      Value<DateTime> timestamp,
      Value<int> state,
      Value<int> triggerSource,
      Value<String?> reason,
      Value<int?> ruleId,
    });

final class $$RelayEventsTableReferences
    extends BaseReferences<_$AppDatabase, $RelayEventsTable, RelayEvent> {
  $$RelayEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RelaysTable _relayIdTable(_$AppDatabase db) => db.relays.createAlias(
    $_aliasNameGenerator(db.relayEvents.relayId, db.relays.id),
  );

  $$RelaysTableProcessedTableManager get relayId {
    final $_column = $_itemColumn<int>('relay_id')!;

    final manager = $$RelaysTableTableManager(
      $_db,
      $_db.relays,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_relayIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RelayEventsTableFilterComposer
    extends Composer<_$AppDatabase, $RelayEventsTable> {
  $$RelayEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get triggerSource => $composableBuilder(
    column: $table.triggerSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnFilters(column),
  );

  $$RelaysTableFilterComposer get relayId {
    final $$RelaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relayId,
      referencedTable: $db.relays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelaysTableFilterComposer(
            $db: $db,
            $table: $db.relays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelayEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelayEventsTable> {
  $$RelayEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get triggerSource => $composableBuilder(
    column: $table.triggerSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnOrderings(column),
  );

  $$RelaysTableOrderingComposer get relayId {
    final $$RelaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relayId,
      referencedTable: $db.relays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelaysTableOrderingComposer(
            $db: $db,
            $table: $db.relays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelayEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelayEventsTable> {
  $$RelayEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get triggerSource => $composableBuilder(
    column: $table.triggerSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get ruleId =>
      $composableBuilder(column: $table.ruleId, builder: (column) => column);

  $$RelaysTableAnnotationComposer get relayId {
    final $$RelaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relayId,
      referencedTable: $db.relays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelaysTableAnnotationComposer(
            $db: $db,
            $table: $db.relays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelayEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelayEventsTable,
          RelayEvent,
          $$RelayEventsTableFilterComposer,
          $$RelayEventsTableOrderingComposer,
          $$RelayEventsTableAnnotationComposer,
          $$RelayEventsTableCreateCompanionBuilder,
          $$RelayEventsTableUpdateCompanionBuilder,
          (RelayEvent, $$RelayEventsTableReferences),
          RelayEvent,
          PrefetchHooks Function({bool relayId})
        > {
  $$RelayEventsTableTableManager(_$AppDatabase db, $RelayEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelayEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelayEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelayEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> relayId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<int> triggerSource = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int?> ruleId = const Value.absent(),
              }) => RelayEventsCompanion(
                id: id,
                relayId: relayId,
                timestamp: timestamp,
                state: state,
                triggerSource: triggerSource,
                reason: reason,
                ruleId: ruleId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int relayId,
                required DateTime timestamp,
                required int state,
                required int triggerSource,
                Value<String?> reason = const Value.absent(),
                Value<int?> ruleId = const Value.absent(),
              }) => RelayEventsCompanion.insert(
                id: id,
                relayId: relayId,
                timestamp: timestamp,
                state: state,
                triggerSource: triggerSource,
                reason: reason,
                ruleId: ruleId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RelayEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({relayId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (relayId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.relayId,
                                referencedTable: $$RelayEventsTableReferences
                                    ._relayIdTable(db),
                                referencedColumn: $$RelayEventsTableReferences
                                    ._relayIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RelayEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelayEventsTable,
      RelayEvent,
      $$RelayEventsTableFilterComposer,
      $$RelayEventsTableOrderingComposer,
      $$RelayEventsTableAnnotationComposer,
      $$RelayEventsTableCreateCompanionBuilder,
      $$RelayEventsTableUpdateCompanionBuilder,
      (RelayEvent, $$RelayEventsTableReferences),
      RelayEvent,
      PrefetchHooks Function({bool relayId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String> maintainerContactInfo,
      Value<String> location,
      Value<String> smtpHost,
      Value<int> smtpPort,
      Value<String> smtpUsername,
      Value<String> smtpPassword,
      Value<String> smtpFromEmail,
      Value<String> smtpFromName,
      Value<bool> smtpUseTls,
      Value<bool> smtpUseStartTls,
      Value<bool> relayNotificationEnabled,
      Value<String> relayNotificationEmail,
      Value<bool> relayNotificationPreventDuplicates,
      Value<int> relayNotificationCooldownMinutes,
      Value<bool> deviceRestartNotificationEnabled,
      Value<String> deviceRestartNotificationEmail,
      Value<bool> voltageNotificationEnabled,
      Value<String> voltageNotificationEmail,
      Value<double> voltageHighThreshold,
      Value<double> voltageLowThreshold,
      Value<bool> ioxNetEnabled,
      Value<DateTime?> deviceStartTime,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String> maintainerContactInfo,
      Value<String> location,
      Value<String> smtpHost,
      Value<int> smtpPort,
      Value<String> smtpUsername,
      Value<String> smtpPassword,
      Value<String> smtpFromEmail,
      Value<String> smtpFromName,
      Value<bool> smtpUseTls,
      Value<bool> smtpUseStartTls,
      Value<bool> relayNotificationEnabled,
      Value<String> relayNotificationEmail,
      Value<bool> relayNotificationPreventDuplicates,
      Value<int> relayNotificationCooldownMinutes,
      Value<bool> deviceRestartNotificationEnabled,
      Value<String> deviceRestartNotificationEmail,
      Value<bool> voltageNotificationEnabled,
      Value<String> voltageNotificationEmail,
      Value<double> voltageHighThreshold,
      Value<double> voltageLowThreshold,
      Value<bool> ioxNetEnabled,
      Value<DateTime?> deviceStartTime,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get maintainerContactInfo => $composableBuilder(
    column: $table.maintainerContactInfo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpHost => $composableBuilder(
    column: $table.smtpHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get smtpPort => $composableBuilder(
    column: $table.smtpPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpUsername => $composableBuilder(
    column: $table.smtpUsername,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpPassword => $composableBuilder(
    column: $table.smtpPassword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpFromEmail => $composableBuilder(
    column: $table.smtpFromEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpFromName => $composableBuilder(
    column: $table.smtpFromName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smtpUseTls => $composableBuilder(
    column: $table.smtpUseTls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smtpUseStartTls => $composableBuilder(
    column: $table.smtpUseStartTls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get relayNotificationEnabled => $composableBuilder(
    column: $table.relayNotificationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relayNotificationEmail => $composableBuilder(
    column: $table.relayNotificationEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get relayNotificationPreventDuplicates =>
      $composableBuilder(
        column: $table.relayNotificationPreventDuplicates,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<int> get relayNotificationCooldownMinutes => $composableBuilder(
    column: $table.relayNotificationCooldownMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deviceRestartNotificationEnabled =>
      $composableBuilder(
        column: $table.deviceRestartNotificationEnabled,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<String> get deviceRestartNotificationEmail =>
      $composableBuilder(
        column: $table.deviceRestartNotificationEmail,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<bool> get voltageNotificationEnabled => $composableBuilder(
    column: $table.voltageNotificationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voltageNotificationEmail => $composableBuilder(
    column: $table.voltageNotificationEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voltageHighThreshold => $composableBuilder(
    column: $table.voltageHighThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voltageLowThreshold => $composableBuilder(
    column: $table.voltageLowThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ioxNetEnabled => $composableBuilder(
    column: $table.ioxNetEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deviceStartTime => $composableBuilder(
    column: $table.deviceStartTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get maintainerContactInfo => $composableBuilder(
    column: $table.maintainerContactInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpHost => $composableBuilder(
    column: $table.smtpHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get smtpPort => $composableBuilder(
    column: $table.smtpPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpUsername => $composableBuilder(
    column: $table.smtpUsername,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpPassword => $composableBuilder(
    column: $table.smtpPassword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpFromEmail => $composableBuilder(
    column: $table.smtpFromEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpFromName => $composableBuilder(
    column: $table.smtpFromName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smtpUseTls => $composableBuilder(
    column: $table.smtpUseTls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smtpUseStartTls => $composableBuilder(
    column: $table.smtpUseStartTls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get relayNotificationEnabled => $composableBuilder(
    column: $table.relayNotificationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relayNotificationEmail => $composableBuilder(
    column: $table.relayNotificationEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get relayNotificationPreventDuplicates =>
      $composableBuilder(
        column: $table.relayNotificationPreventDuplicates,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<int> get relayNotificationCooldownMinutes =>
      $composableBuilder(
        column: $table.relayNotificationCooldownMinutes,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get deviceRestartNotificationEnabled =>
      $composableBuilder(
        column: $table.deviceRestartNotificationEnabled,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<String> get deviceRestartNotificationEmail =>
      $composableBuilder(
        column: $table.deviceRestartNotificationEmail,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get voltageNotificationEnabled => $composableBuilder(
    column: $table.voltageNotificationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voltageNotificationEmail => $composableBuilder(
    column: $table.voltageNotificationEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voltageHighThreshold => $composableBuilder(
    column: $table.voltageHighThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voltageLowThreshold => $composableBuilder(
    column: $table.voltageLowThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ioxNetEnabled => $composableBuilder(
    column: $table.ioxNetEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deviceStartTime => $composableBuilder(
    column: $table.deviceStartTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get maintainerContactInfo => $composableBuilder(
    column: $table.maintainerContactInfo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get smtpHost =>
      $composableBuilder(column: $table.smtpHost, builder: (column) => column);

  GeneratedColumn<int> get smtpPort =>
      $composableBuilder(column: $table.smtpPort, builder: (column) => column);

  GeneratedColumn<String> get smtpUsername => $composableBuilder(
    column: $table.smtpUsername,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpPassword => $composableBuilder(
    column: $table.smtpPassword,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpFromEmail => $composableBuilder(
    column: $table.smtpFromEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpFromName => $composableBuilder(
    column: $table.smtpFromName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smtpUseTls => $composableBuilder(
    column: $table.smtpUseTls,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smtpUseStartTls => $composableBuilder(
    column: $table.smtpUseStartTls,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get relayNotificationEnabled => $composableBuilder(
    column: $table.relayNotificationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relayNotificationEmail => $composableBuilder(
    column: $table.relayNotificationEmail,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get relayNotificationPreventDuplicates =>
      $composableBuilder(
        column: $table.relayNotificationPreventDuplicates,
        builder: (column) => column,
      );

  GeneratedColumn<int> get relayNotificationCooldownMinutes =>
      $composableBuilder(
        column: $table.relayNotificationCooldownMinutes,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get deviceRestartNotificationEnabled =>
      $composableBuilder(
        column: $table.deviceRestartNotificationEnabled,
        builder: (column) => column,
      );

  GeneratedColumn<String> get deviceRestartNotificationEmail =>
      $composableBuilder(
        column: $table.deviceRestartNotificationEmail,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get voltageNotificationEnabled => $composableBuilder(
    column: $table.voltageNotificationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voltageNotificationEmail => $composableBuilder(
    column: $table.voltageNotificationEmail,
    builder: (column) => column,
  );

  GeneratedColumn<double> get voltageHighThreshold => $composableBuilder(
    column: $table.voltageHighThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<double> get voltageLowThreshold => $composableBuilder(
    column: $table.voltageLowThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ioxNetEnabled => $composableBuilder(
    column: $table.ioxNetEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deviceStartTime => $composableBuilder(
    column: $table.deviceStartTime,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> maintainerContactInfo = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> smtpHost = const Value.absent(),
                Value<int> smtpPort = const Value.absent(),
                Value<String> smtpUsername = const Value.absent(),
                Value<String> smtpPassword = const Value.absent(),
                Value<String> smtpFromEmail = const Value.absent(),
                Value<String> smtpFromName = const Value.absent(),
                Value<bool> smtpUseTls = const Value.absent(),
                Value<bool> smtpUseStartTls = const Value.absent(),
                Value<bool> relayNotificationEnabled = const Value.absent(),
                Value<String> relayNotificationEmail = const Value.absent(),
                Value<bool> relayNotificationPreventDuplicates =
                    const Value.absent(),
                Value<int> relayNotificationCooldownMinutes =
                    const Value.absent(),
                Value<bool> deviceRestartNotificationEnabled =
                    const Value.absent(),
                Value<String> deviceRestartNotificationEmail =
                    const Value.absent(),
                Value<bool> voltageNotificationEnabled = const Value.absent(),
                Value<String> voltageNotificationEmail = const Value.absent(),
                Value<double> voltageHighThreshold = const Value.absent(),
                Value<double> voltageLowThreshold = const Value.absent(),
                Value<bool> ioxNetEnabled = const Value.absent(),
                Value<DateTime?> deviceStartTime = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                name: name,
                description: description,
                maintainerContactInfo: maintainerContactInfo,
                location: location,
                smtpHost: smtpHost,
                smtpPort: smtpPort,
                smtpUsername: smtpUsername,
                smtpPassword: smtpPassword,
                smtpFromEmail: smtpFromEmail,
                smtpFromName: smtpFromName,
                smtpUseTls: smtpUseTls,
                smtpUseStartTls: smtpUseStartTls,
                relayNotificationEnabled: relayNotificationEnabled,
                relayNotificationEmail: relayNotificationEmail,
                relayNotificationPreventDuplicates:
                    relayNotificationPreventDuplicates,
                relayNotificationCooldownMinutes:
                    relayNotificationCooldownMinutes,
                deviceRestartNotificationEnabled:
                    deviceRestartNotificationEnabled,
                deviceRestartNotificationEmail: deviceRestartNotificationEmail,
                voltageNotificationEnabled: voltageNotificationEnabled,
                voltageNotificationEmail: voltageNotificationEmail,
                voltageHighThreshold: voltageHighThreshold,
                voltageLowThreshold: voltageLowThreshold,
                ioxNetEnabled: ioxNetEnabled,
                deviceStartTime: deviceStartTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> maintainerContactInfo = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> smtpHost = const Value.absent(),
                Value<int> smtpPort = const Value.absent(),
                Value<String> smtpUsername = const Value.absent(),
                Value<String> smtpPassword = const Value.absent(),
                Value<String> smtpFromEmail = const Value.absent(),
                Value<String> smtpFromName = const Value.absent(),
                Value<bool> smtpUseTls = const Value.absent(),
                Value<bool> smtpUseStartTls = const Value.absent(),
                Value<bool> relayNotificationEnabled = const Value.absent(),
                Value<String> relayNotificationEmail = const Value.absent(),
                Value<bool> relayNotificationPreventDuplicates =
                    const Value.absent(),
                Value<int> relayNotificationCooldownMinutes =
                    const Value.absent(),
                Value<bool> deviceRestartNotificationEnabled =
                    const Value.absent(),
                Value<String> deviceRestartNotificationEmail =
                    const Value.absent(),
                Value<bool> voltageNotificationEnabled = const Value.absent(),
                Value<String> voltageNotificationEmail = const Value.absent(),
                Value<double> voltageHighThreshold = const Value.absent(),
                Value<double> voltageLowThreshold = const Value.absent(),
                Value<bool> ioxNetEnabled = const Value.absent(),
                Value<DateTime?> deviceStartTime = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                name: name,
                description: description,
                maintainerContactInfo: maintainerContactInfo,
                location: location,
                smtpHost: smtpHost,
                smtpPort: smtpPort,
                smtpUsername: smtpUsername,
                smtpPassword: smtpPassword,
                smtpFromEmail: smtpFromEmail,
                smtpFromName: smtpFromName,
                smtpUseTls: smtpUseTls,
                smtpUseStartTls: smtpUseStartTls,
                relayNotificationEnabled: relayNotificationEnabled,
                relayNotificationEmail: relayNotificationEmail,
                relayNotificationPreventDuplicates:
                    relayNotificationPreventDuplicates,
                relayNotificationCooldownMinutes:
                    relayNotificationCooldownMinutes,
                deviceRestartNotificationEnabled:
                    deviceRestartNotificationEnabled,
                deviceRestartNotificationEmail: deviceRestartNotificationEmail,
                voltageNotificationEnabled: voltageNotificationEnabled,
                voltageNotificationEmail: voltageNotificationEmail,
                voltageHighThreshold: voltageHighThreshold,
                voltageLowThreshold: voltageLowThreshold,
                ioxNetEnabled: ioxNetEnabled,
                deviceStartTime: deviceStartTime,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      required String username,
      required String passwordHash,
      required DateTime createdAt,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String> username,
      Value<String> passwordHash,
      Value<DateTime> createdAt,
    });

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: $_aliasNameGenerator(db.users.id, db.sessions.userId),
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({bool sessionsRefs})
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                username: username,
                passwordHash: passwordHash,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String username,
                required String passwordHash,
                required DateTime createdAt,
              }) => UsersCompanion.insert(
                id: id,
                username: username,
                passwordHash: passwordHash,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$UsersTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({sessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (sessionsRefs) db.sessions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionsRefs)
                    await $_getPrefetchedData<User, $UsersTable, Session>(
                      currentTable: table,
                      referencedTable: $$UsersTableReferences
                          ._sessionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UsersTableReferences(db, table, p0).sessionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.userId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({bool sessionsRefs})
    >;
typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      required int userId,
      required String token,
      required DateTime createdAt,
      required DateTime expiresAt,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<String> token,
      Value<DateTime> createdAt,
      Value<DateTime> expiresAt,
    });

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.sessions.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({bool userId})
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                userId: userId,
                token: token,
                createdAt: createdAt,
                expiresAt: expiresAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int userId,
                required String token,
                required DateTime createdAt,
                required DateTime expiresAt,
              }) => SessionsCompanion.insert(
                id: id,
                userId: userId,
                token: token,
                createdAt: createdAt,
                expiresAt: expiresAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$SessionsTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$SessionsTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({bool userId})
    >;
typedef $$PortForwardsTableCreateCompanionBuilder =
    PortForwardsCompanion Function({
      Value<int> id,
      required String name,
      required int externalPortStart,
      Value<int?> externalPortEnd,
      required int internalPortStart,
      Value<int?> internalPortEnd,
      required String targetHost,
      Value<String> protocol,
      Value<bool> isEnabled,
      Value<String?> description,
    });
typedef $$PortForwardsTableUpdateCompanionBuilder =
    PortForwardsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> externalPortStart,
      Value<int?> externalPortEnd,
      Value<int> internalPortStart,
      Value<int?> internalPortEnd,
      Value<String> targetHost,
      Value<String> protocol,
      Value<bool> isEnabled,
      Value<String?> description,
    });

class $$PortForwardsTableFilterComposer
    extends Composer<_$AppDatabase, $PortForwardsTable> {
  $$PortForwardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get externalPortStart => $composableBuilder(
    column: $table.externalPortStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get externalPortEnd => $composableBuilder(
    column: $table.externalPortEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get internalPortStart => $composableBuilder(
    column: $table.internalPortStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get internalPortEnd => $composableBuilder(
    column: $table.internalPortEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetHost => $composableBuilder(
    column: $table.targetHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PortForwardsTableOrderingComposer
    extends Composer<_$AppDatabase, $PortForwardsTable> {
  $$PortForwardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get externalPortStart => $composableBuilder(
    column: $table.externalPortStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get externalPortEnd => $composableBuilder(
    column: $table.externalPortEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get internalPortStart => $composableBuilder(
    column: $table.internalPortStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get internalPortEnd => $composableBuilder(
    column: $table.internalPortEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetHost => $composableBuilder(
    column: $table.targetHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PortForwardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortForwardsTable> {
  $$PortForwardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get externalPortStart => $composableBuilder(
    column: $table.externalPortStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get externalPortEnd => $composableBuilder(
    column: $table.externalPortEnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get internalPortStart => $composableBuilder(
    column: $table.internalPortStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get internalPortEnd => $composableBuilder(
    column: $table.internalPortEnd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetHost => $composableBuilder(
    column: $table.targetHost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$PortForwardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PortForwardsTable,
          PortForward,
          $$PortForwardsTableFilterComposer,
          $$PortForwardsTableOrderingComposer,
          $$PortForwardsTableAnnotationComposer,
          $$PortForwardsTableCreateCompanionBuilder,
          $$PortForwardsTableUpdateCompanionBuilder,
          (
            PortForward,
            BaseReferences<_$AppDatabase, $PortForwardsTable, PortForward>,
          ),
          PortForward,
          PrefetchHooks Function()
        > {
  $$PortForwardsTableTableManager(_$AppDatabase db, $PortForwardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortForwardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortForwardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortForwardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> externalPortStart = const Value.absent(),
                Value<int?> externalPortEnd = const Value.absent(),
                Value<int> internalPortStart = const Value.absent(),
                Value<int?> internalPortEnd = const Value.absent(),
                Value<String> targetHost = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => PortForwardsCompanion(
                id: id,
                name: name,
                externalPortStart: externalPortStart,
                externalPortEnd: externalPortEnd,
                internalPortStart: internalPortStart,
                internalPortEnd: internalPortEnd,
                targetHost: targetHost,
                protocol: protocol,
                isEnabled: isEnabled,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int externalPortStart,
                Value<int?> externalPortEnd = const Value.absent(),
                required int internalPortStart,
                Value<int?> internalPortEnd = const Value.absent(),
                required String targetHost,
                Value<String> protocol = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => PortForwardsCompanion.insert(
                id: id,
                name: name,
                externalPortStart: externalPortStart,
                externalPortEnd: externalPortEnd,
                internalPortStart: internalPortStart,
                internalPortEnd: internalPortEnd,
                targetHost: targetHost,
                protocol: protocol,
                isEnabled: isEnabled,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PortForwardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PortForwardsTable,
      PortForward,
      $$PortForwardsTableFilterComposer,
      $$PortForwardsTableOrderingComposer,
      $$PortForwardsTableAnnotationComposer,
      $$PortForwardsTableCreateCompanionBuilder,
      $$PortForwardsTableUpdateCompanionBuilder,
      (
        PortForward,
        BaseReferences<_$AppDatabase, $PortForwardsTable, PortForward>,
      ),
      PortForward,
      PrefetchHooks Function()
    >;
typedef $$VoltageReadingsTableCreateCompanionBuilder =
    VoltageReadingsCompanion Function({
      Value<int> id,
      required DateTime timestamp,
      required double voltage,
    });
typedef $$VoltageReadingsTableUpdateCompanionBuilder =
    VoltageReadingsCompanion Function({
      Value<int> id,
      Value<DateTime> timestamp,
      Value<double> voltage,
    });

class $$VoltageReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $VoltageReadingsTable> {
  $$VoltageReadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voltage => $composableBuilder(
    column: $table.voltage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VoltageReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $VoltageReadingsTable> {
  $$VoltageReadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voltage => $composableBuilder(
    column: $table.voltage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoltageReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoltageReadingsTable> {
  $$VoltageReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get voltage =>
      $composableBuilder(column: $table.voltage, builder: (column) => column);
}

class $$VoltageReadingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoltageReadingsTable,
          VoltageReading,
          $$VoltageReadingsTableFilterComposer,
          $$VoltageReadingsTableOrderingComposer,
          $$VoltageReadingsTableAnnotationComposer,
          $$VoltageReadingsTableCreateCompanionBuilder,
          $$VoltageReadingsTableUpdateCompanionBuilder,
          (
            VoltageReading,
            BaseReferences<
              _$AppDatabase,
              $VoltageReadingsTable,
              VoltageReading
            >,
          ),
          VoltageReading,
          PrefetchHooks Function()
        > {
  $$VoltageReadingsTableTableManager(
    _$AppDatabase db,
    $VoltageReadingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoltageReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoltageReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoltageReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double> voltage = const Value.absent(),
              }) => VoltageReadingsCompanion(
                id: id,
                timestamp: timestamp,
                voltage: voltage,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime timestamp,
                required double voltage,
              }) => VoltageReadingsCompanion.insert(
                id: id,
                timestamp: timestamp,
                voltage: voltage,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VoltageReadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoltageReadingsTable,
      VoltageReading,
      $$VoltageReadingsTableFilterComposer,
      $$VoltageReadingsTableOrderingComposer,
      $$VoltageReadingsTableAnnotationComposer,
      $$VoltageReadingsTableCreateCompanionBuilder,
      $$VoltageReadingsTableUpdateCompanionBuilder,
      (
        VoltageReading,
        BaseReferences<_$AppDatabase, $VoltageReadingsTable, VoltageReading>,
      ),
      VoltageReading,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RelaysTableTableManager get relays =>
      $$RelaysTableTableManager(_db, _db.relays);
  $$RelayRulesTableTableManager get relayRules =>
      $$RelayRulesTableTableManager(_db, _db.relayRules);
  $$RelayEventsTableTableManager get relayEvents =>
      $$RelayEventsTableTableManager(_db, _db.relayEvents);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$PortForwardsTableTableManager get portForwards =>
      $$PortForwardsTableTableManager(_db, _db.portForwards);
  $$VoltageReadingsTableTableManager get voltageReadings =>
      $$VoltageReadingsTableTableManager(_db, _db.voltageReadings);
}
