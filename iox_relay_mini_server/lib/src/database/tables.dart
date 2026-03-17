import 'package:drift/drift.dart';

class Relays extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get relayNumber => integer()();
  TextColumn get name => text()();
  IntColumn get state => integer().withDefault(const Constant(0))();
  IntColumn get gpioPin => integer()();
  BoolColumn get showCycleOption => boolean().withDefault(const Constant(true))();
  BoolColumn get showOnOffOption => boolean().withDefault(const Constant(false))();
  BoolColumn get showOnHomeScreen => boolean().withDefault(const Constant(true))();
  IntColumn get cycleDurationSec => integer().withDefault(const Constant(30))();
  BoolColumn get redIsEnergized => boolean().withDefault(const Constant(true))();
  TextColumn get onText => text().withDefault(const Constant('On'))();
  TextColumn get offText => text().withDefault(const Constant('Off'))();
  IntColumn get defaultRelayState => integer().withDefault(const Constant(0))();
  TextColumn get cycleButtonLabel => text().nullable()();
  TextColumn get turnOnButtonLabel => text().nullable()();
  TextColumn get turnOffButtonLabel => text().nullable()();
}

class RelayRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get relayId => integer().references(Relays, #id)();
  IntColumn get action => integer().withDefault(const Constant(1))();
  IntColumn get trigger => integer().withDefault(const Constant(0))();
  IntColumn get hour => integer().withDefault(const Constant(0))();
  IntColumn get minute => integer().withDefault(const Constant(0))();
  IntColumn get weekDay => integer().withDefault(const Constant(0))();
  BoolColumn get disabled => boolean().withDefault(const Constant(false))();
  TextColumn get days => text().nullable()();
  IntColumn get pingInequality => integer().withDefault(const Constant(0))();
  TextColumn get pingAddress1 => text().withDefault(const Constant(''))();
  TextColumn get pingAddress2 => text().withDefault(const Constant(''))();
  IntColumn get pingFrequency => integer().withDefault(const Constant(30))();
  IntColumn get pingFailuresBeforeAction =>
      integer().withDefault(const Constant(10))();
  IntColumn get pingWaitAfterActionSeconds =>
      integer().withDefault(const Constant(60))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
}

class RelayEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get relayId => integer().references(Relays, #id)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get state => integer()();
  IntColumn get triggerSource => integer()();
  TextColumn get reason => text().nullable()();
  IntColumn get ruleId => integer().nullable()();
}

class AppSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withDefault(const Constant('IOX Relay'))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get maintainerContactInfo =>
      text().withDefault(const Constant(''))();
  TextColumn get location => text().withDefault(const Constant(''))();
  TextColumn get smtpHost => text().withDefault(const Constant(''))();
  IntColumn get smtpPort => integer().withDefault(const Constant(587))();
  TextColumn get smtpUsername => text().withDefault(const Constant(''))();
  TextColumn get smtpPassword => text().withDefault(const Constant(''))();
  TextColumn get smtpFromEmail => text().withDefault(const Constant(''))();
  TextColumn get smtpFromName =>
      text().withDefault(const Constant('IOX Relay System'))();
  BoolColumn get smtpUseTls =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get smtpUseStartTls =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get relayNotificationEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get relayNotificationEmail =>
      text().withDefault(const Constant(''))();
  BoolColumn get relayNotificationPreventDuplicates =>
      boolean().withDefault(const Constant(true))();
  IntColumn get relayNotificationCooldownMinutes =>
      integer().withDefault(const Constant(5))();
  BoolColumn get deviceRestartNotificationEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get deviceRestartNotificationEmail =>
      text().withDefault(const Constant(''))();
  BoolColumn get voltageNotificationEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get voltageNotificationEmail =>
      text().withDefault(const Constant(''))();
  RealColumn get voltageHighThreshold =>
      real().withDefault(const Constant(14.0))();
  RealColumn get voltageLowThreshold =>
      real().withDefault(const Constant(11.0))();
  BoolColumn get ioxNetEnabled =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get deviceStartTime => dateTime().nullable()();
}

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text().unique()();
  TextColumn get passwordHash => text()();
  DateTimeColumn get createdAt => dateTime()();
}

class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get token => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime()();
}

class PortForwards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get externalPortStart => integer()();
  IntColumn get externalPortEnd => integer().nullable()();
  IntColumn get internalPortStart => integer()();
  IntColumn get internalPortEnd => integer().nullable()();
  TextColumn get targetHost => text()();
  TextColumn get protocol => text().withDefault(const Constant('tcp'))();
  BoolColumn get isEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get description => text().nullable()();
}

class VoltageReadings extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get voltage => real()();
}
