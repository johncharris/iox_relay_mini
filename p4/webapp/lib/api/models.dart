// Plain Dart models matching the C server's JSON schema.
// No Serverpod dependency — use dart:convert for serialization.

enum RelayState { deEnergized, energized }
enum RelayAction { cycle, energize, deEnergize }
enum RelayTrigger { daily, ping }
enum RelayTriggerSource { rule, api }
enum PingInequality { single, and_, or_ }
enum PortForwardProtocol { tcp, udp, both }

// ── Relay ──────────────────────────────────────────────────────────────────

class Relay {
  int? id;
  int relayNumber;
  String name;
  RelayState state;
  int gpioPin;
  bool showCycleOption;
  bool showOnOffOption;
  bool showOnHomeScreen;
  int cycleDurationSec;
  bool redIsEnergized;
  String onText;
  String offText;
  RelayState defaultRelayState;
  String? cycleButtonLabel;
  String? turnOnButtonLabel;
  String? turnOffButtonLabel;
  List<RelayRule>? rules;

  Relay({
    this.id,
    required this.relayNumber,
    required this.name,
    required this.state,
    required this.gpioPin,
    this.showCycleOption = true,
    this.showOnOffOption = false,
    this.showOnHomeScreen = true,
    this.cycleDurationSec = 30,
    this.redIsEnergized = true,
    this.onText = 'On',
    this.offText = 'Off',
    required this.defaultRelayState,
    this.cycleButtonLabel,
    this.turnOnButtonLabel,
    this.turnOffButtonLabel,
    this.rules,
  });

  factory Relay.fromJson(Map<String, dynamic> j) => Relay(
        id:                    j['id'] as int?,
        relayNumber:           j['relayNumber'] as int? ?? 0,
        name:                  j['name'] as String? ?? '',
        state:                 RelayState.values[(j['state'] as int?) ?? 0],
        gpioPin:               j['gpioPin'] as int? ?? 0,
        showCycleOption:       j['showCycleOption'] as bool? ?? true,
        showOnOffOption:       j['showOnOffOption'] as bool? ?? false,
        showOnHomeScreen:      j['showOnHomeScreen'] as bool? ?? true,
        cycleDurationSec:      j['cycleDurationSec'] as int? ?? 30,
        redIsEnergized:        j['redIsEnergized'] as bool? ?? true,
        onText:                j['onText'] as String? ?? 'On',
        offText:               j['offText'] as String? ?? 'Off',
        defaultRelayState:     RelayState.values[(j['defaultRelayState'] as int?) ?? 0],
        cycleButtonLabel:      j['cycleButtonLabel'] as String?,
        turnOnButtonLabel:     j['turnOnButtonLabel'] as String?,
        turnOffButtonLabel:    j['turnOffButtonLabel'] as String?,
        rules:                 (j['rules'] as List<dynamic>?)
            ?.map((r) => RelayRule.fromJson(r as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'relayNumber':        relayNumber,
        'name':               name,
        'state':              state.index,
        'gpioPin':            gpioPin,
        'showCycleOption':    showCycleOption,
        'showOnOffOption':    showOnOffOption,
        'showOnHomeScreen':   showOnHomeScreen,
        'cycleDurationSec':   cycleDurationSec,
        'redIsEnergized':     redIsEnergized,
        'onText':             onText,
        'offText':            offText,
        'defaultRelayState':  defaultRelayState.index,
        'cycleButtonLabel':   cycleButtonLabel,
        'turnOnButtonLabel':  turnOnButtonLabel,
        'turnOffButtonLabel': turnOffButtonLabel,
      };
}

// ── RelayRule ──────────────────────────────────────────────────────────────

class RelayRule {
  int? id;
  int? relayId;
  RelayAction action;
  RelayTrigger trigger;
  int hour;
  int minute;
  int weekDay;
  bool disabled;
  Set<int>? days;
  PingInequality pingInequality;
  String pingAddress1;
  String pingAddress2;
  int pingFrequency;
  int pingFailuresBeforeAction;
  int pingWaitAfterActionSeconds;
  int retryCount;

  RelayRule({
    this.id,
    this.relayId,
    required this.action,
    required this.trigger,
    this.hour = 0,
    this.minute = 0,
    this.weekDay = 0,
    this.disabled = false,
    this.days,
    this.pingInequality = PingInequality.single,
    this.pingAddress1 = '',
    this.pingAddress2 = '',
    this.pingFrequency = 30,
    this.pingFailuresBeforeAction = 10,
    this.pingWaitAfterActionSeconds = 60,
    this.retryCount = 0,
  });

  factory RelayRule.fromJson(Map<String, dynamic> j) => RelayRule(
        id:                          j['id'] as int?,
        relayId:                     j['relayId'] as int?,
        action:                      RelayAction.values[(j['action'] as int?) ?? 0],
        trigger:                     RelayTrigger.values[(j['trigger'] as int?) ?? 0],
        hour:                        j['hour'] as int? ?? 0,
        minute:                      j['minute'] as int? ?? 0,
        weekDay:                     j['weekDay'] as int? ?? 0,
        disabled:                    j['disabled'] as bool? ?? false,
        days:                        (j['days'] as List<dynamic>?)?.map((e) => e as int).toSet(),
        pingInequality:              PingInequality.values[(j['pingInequality'] as int?) ?? 0],
        pingAddress1:                j['pingAddress1'] as String? ?? '',
        pingAddress2:                j['pingAddress2'] as String? ?? '',
        pingFrequency:               j['pingFrequency'] as int? ?? 30,
        pingFailuresBeforeAction:    j['pingFailuresBeforeAction'] as int? ?? 10,
        pingWaitAfterActionSeconds:  j['pingWaitAfterActionSeconds'] as int? ?? 60,
        retryCount:                  j['retryCount'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        if (id != null)      'id':     id,
        if (relayId != null) 'relayId': relayId,
        'action':   action.index,
        'trigger':  trigger.index,
        'hour':     hour,
        'minute':   minute,
        'weekDay':  weekDay,
        'disabled': disabled,
        'days':     days?.toList(),
        'pingInequality':             pingInequality.index,
        'pingAddress1':               pingAddress1,
        'pingAddress2':               pingAddress2,
        'pingFrequency':              pingFrequency,
        'pingFailuresBeforeAction':   pingFailuresBeforeAction,
        'pingWaitAfterActionSeconds': pingWaitAfterActionSeconds,
        'retryCount':                 retryCount,
      };
}

// ── RelayEvent ─────────────────────────────────────────────────────────────

class RelayEvent {
  int? id;
  int relayId;
  DateTime timestamp;
  RelayState state;
  RelayTriggerSource triggerSource;
  String? reason;
  int? ruleId;

  RelayEvent({
    this.id,
    required this.relayId,
    required this.timestamp,
    required this.state,
    required this.triggerSource,
    this.reason,
    this.ruleId,
  });

  factory RelayEvent.fromJson(Map<String, dynamic> j) => RelayEvent(
        id:            j['id'] as int?,
        relayId:       j['relayId'] as int? ?? 0,
        timestamp:     DateTime.parse(j['timestamp'] as String),
        state:         RelayState.values[(j['state'] as int?) ?? 0],
        triggerSource: RelayTriggerSource.values[(j['triggerSource'] as int?) ?? 0],
        reason:        j['reason'] as String?,
        ruleId:        j['ruleId'] as int?,
      );
}

// ── Settings ───────────────────────────────────────────────────────────────

class Settings {
  int? id;
  String name;
  String description;
  String maintainerContactInfo;
  String location;
  String smtpHost;
  int smtpPort;
  String smtpUsername;
  String smtpPassword;
  String smtpFromEmail;
  String smtpFromName;
  bool smtpUseTls;
  bool smtpUseStartTls;
  bool relayNotificationEnabled;
  String relayNotificationEmail;
  bool relayNotificationPreventDuplicates;
  int relayNotificationCooldownMinutes;
  bool deviceRestartNotificationEnabled;
  String deviceRestartNotificationEmail;
  bool voltageNotificationEnabled;
  String voltageNotificationEmail;
  double voltageHighThreshold;
  double voltageLowThreshold;
  bool ioxNetEnabled;
  DateTime? deviceStartTime;

  Settings({
    this.id,
    required this.name,
    this.description = '',
    this.maintainerContactInfo = '',
    this.location = '',
    this.smtpHost = '',
    this.smtpPort = 587,
    this.smtpUsername = '',
    this.smtpPassword = '',
    this.smtpFromEmail = '',
    this.smtpFromName = '',
    this.smtpUseTls = false,
    this.smtpUseStartTls = true,
    this.relayNotificationEnabled = false,
    this.relayNotificationEmail = '',
    this.relayNotificationPreventDuplicates = true,
    this.relayNotificationCooldownMinutes = 5,
    this.deviceRestartNotificationEnabled = false,
    this.deviceRestartNotificationEmail = '',
    this.voltageNotificationEnabled = false,
    this.voltageNotificationEmail = '',
    this.voltageHighThreshold = 14.0,
    this.voltageLowThreshold = 10.0,
    this.ioxNetEnabled = false,
    this.deviceStartTime,
  });

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        id:                                  j['id'] as int?,
        name:                                j['name'] as String? ?? 'IOX Relay',
        description:                         j['description'] as String? ?? '',
        maintainerContactInfo:               j['maintainerContactInfo'] as String? ?? '',
        location:                            j['location'] as String? ?? '',
        smtpHost:                            j['smtpHost'] as String? ?? '',
        smtpPort:                            j['smtpPort'] as int? ?? 587,
        smtpUsername:                        j['smtpUsername'] as String? ?? '',
        smtpPassword:                        j['smtpPassword'] as String? ?? '',
        smtpFromEmail:                       j['smtpFromEmail'] as String? ?? '',
        smtpFromName:                        j['smtpFromName'] as String? ?? '',
        smtpUseTls:                          j['smtpUseTls'] as bool? ?? false,
        smtpUseStartTls:                     j['smtpUseStartTls'] as bool? ?? true,
        relayNotificationEnabled:            j['relayNotificationEnabled'] as bool? ?? false,
        relayNotificationEmail:              j['relayNotificationEmail'] as String? ?? '',
        relayNotificationPreventDuplicates:  j['relayNotificationPreventDuplicates'] as bool? ?? true,
        relayNotificationCooldownMinutes:    j['relayNotificationCooldownMinutes'] as int? ?? 5,
        deviceRestartNotificationEnabled:    j['deviceRestartNotificationEnabled'] as bool? ?? false,
        deviceRestartNotificationEmail:      j['deviceRestartNotificationEmail'] as String? ?? '',
        voltageNotificationEnabled:          j['voltageNotificationEnabled'] as bool? ?? false,
        voltageNotificationEmail:            j['voltageNotificationEmail'] as String? ?? '',
        voltageHighThreshold:                (j['voltageHighThreshold'] as num?)?.toDouble() ?? 14.0,
        voltageLowThreshold:                 (j['voltageLowThreshold'] as num?)?.toDouble() ?? 10.0,
        ioxNetEnabled:                       j['ioxNetEnabled'] as bool? ?? false,
        deviceStartTime:                     j['deviceStartTime'] != null
            ? DateTime.tryParse(j['deviceStartTime'] as String)
            : null,
      );
}

// ── IoxNetStatus ───────────────────────────────────────────────────────────

class IoxNetStatus {
  String hostname;
  bool isRunning;
  String statusMessage;
  String managementUrl;
  bool needsConfiguration;

  IoxNetStatus({
    required this.hostname,
    required this.isRunning,
    required this.statusMessage,
    this.managementUrl = 'https://net.iox.tools',
    required this.needsConfiguration,
  });

  factory IoxNetStatus.fromJson(Map<String, dynamic> j) => IoxNetStatus(
        hostname:          j['hostname'] as String? ?? '',
        isRunning:         j['isRunning'] as bool? ?? false,
        statusMessage:     j['statusMessage'] as String? ?? '',
        managementUrl:     j['managementUrl'] as String? ?? 'https://net.iox.tools',
        needsConfiguration: j['needsConfiguration'] as bool? ?? false,
      );
}

// ── PortForward ────────────────────────────────────────────────────────────

class PortForward {
  int? id;
  String name;
  int externalPortStart;
  int externalPortEnd;
  int internalPortStart;
  int internalPortEnd;
  String targetHost;
  PortForwardProtocol protocol;
  bool isEnabled;
  String? description;

  PortForward({
    this.id,
    required this.name,
    required this.externalPortStart,
    required this.externalPortEnd,
    required this.internalPortStart,
    required this.internalPortEnd,
    required this.targetHost,
    this.protocol = PortForwardProtocol.tcp,
    this.isEnabled = true,
    this.description,
  });

  factory PortForward.fromJson(Map<String, dynamic> j) => PortForward(
        id:                 j['id'] as int?,
        name:               j['name'] as String? ?? '',
        externalPortStart:  j['externalPortStart'] as int? ?? 0,
        externalPortEnd:    j['externalPortEnd'] as int? ?? 0,
        internalPortStart:  j['internalPortStart'] as int? ?? 0,
        internalPortEnd:    j['internalPortEnd'] as int? ?? 0,
        targetHost:         j['targetHost'] as String? ?? '',
        protocol:           _pfProtocol(j['protocol'] as String?),
        isEnabled:          j['isEnabled'] as bool? ?? true,
        description:        j['description'] as String?,
      );

  static PortForwardProtocol _pfProtocol(String? s) {
    switch (s) {
      case 'udp':  return PortForwardProtocol.udp;
      case 'both': return PortForwardProtocol.both;
      default:     return PortForwardProtocol.tcp;
    }
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name':               name,
        'externalPortStart':  externalPortStart,
        'externalPortEnd':    externalPortEnd,
        'internalPortStart':  internalPortStart,
        'internalPortEnd':    internalPortEnd,
        'targetHost':         targetHost,
        'protocol':           protocol.name,
        'isEnabled':          isEnabled,
        'description':        description,
      };
}

// ── AuthResponse ───────────────────────────────────────────────────────────

class AuthResponse {
  bool success;
  String? token;
  String? username;
  String? message;

  AuthResponse({
    required this.success,
    this.token,
    this.username,
    this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        success:  j['success'] as bool? ?? false,
        token:    j['token'] as String?,
        username: j['username'] as String?,
        message:  j['message'] as String?,
      );
}

// ── PingMessage ────────────────────────────────────────────────────────────

class PingMessage {
  DateTime timestamp;
  int relayId;
  bool success;
  String address;
  String message;

  PingMessage({
    required this.timestamp,
    required this.relayId,
    required this.success,
    required this.address,
    required this.message,
  });

  factory PingMessage.fromJson(Map<String, dynamic> j) => PingMessage(
        timestamp: j['timestamp'] is int
            ? DateTime.fromMillisecondsSinceEpoch(j['timestamp'] as int)
            : DateTime.tryParse(j['timestamp'].toString()) ?? DateTime.now(),
        relayId:   j['relayId'] as int? ?? 0,
        success:   j['success'] as bool? ?? false,
        address:   j['address'] as String? ?? '',
        message:   j['message'] as String? ?? '',
      );
}

// ── VoltageReading ─────────────────────────────────────────────────────────

class VoltageReading {
  int? id;
  DateTime timestamp;
  double voltage;

  VoltageReading({this.id, required this.timestamp, required this.voltage});

  factory VoltageReading.fromJson(Map<String, dynamic> j) => VoltageReading(
        id:        j['id'] as int?,
        timestamp: DateTime.parse(j['timestamp'] as String),
        voltage:   (j['voltage'] as num).toDouble(),
      );
}

// ── ProductInfo ────────────────────────────────────────────────────────────

class ProductInfo {
  String productName;
  String productVersion;

  ProductInfo({required this.productName, required this.productVersion});

  factory ProductInfo.fromJson(Map<String, dynamic> j) => ProductInfo(
        productName:    j['productName'] as String? ?? '',
        productVersion: j['productVersion'] as String? ?? '',
      );
}

// ── TimeInfo ───────────────────────────────────────────────────────────────

class TimeInfo {
  DateTime dateTime;
  String timeZone;
  bool ntpEnabled;

  TimeInfo({required this.dateTime, required this.timeZone, this.ntpEnabled = false});

  factory TimeInfo.fromJson(Map<String, dynamic> j) => TimeInfo(
        dateTime:   DateTime.parse(j['dateTime'] as String),
        timeZone:   j['timeZone'] as String? ?? 'UTC',
        ntpEnabled: j['ntpEnabled'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'dateTime':   dateTime.toIso8601String(),
        'timeZone':   timeZone,
        'ntpEnabled': ntpEnabled,
      };
}
