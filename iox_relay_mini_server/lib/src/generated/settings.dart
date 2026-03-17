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

abstract class Settings
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  Settings._({
    this.id,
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
    this.deviceStartTime,
  }) : name = name ?? 'IOX Relay',
       description = description ?? '',
       maintainerContactInfo = maintainerContactInfo ?? '',
       location = location ?? '',
       smtpHost = smtpHost ?? '',
       smtpPort = smtpPort ?? 587,
       smtpUsername = smtpUsername ?? '',
       smtpPassword = smtpPassword ?? '',
       smtpFromEmail = smtpFromEmail ?? '',
       smtpFromName = smtpFromName ?? 'IOX Relay System',
       smtpUseTls = smtpUseTls ?? true,
       smtpUseStartTls = smtpUseStartTls ?? true,
       relayNotificationEnabled = relayNotificationEnabled ?? false,
       relayNotificationEmail = relayNotificationEmail ?? '',
       relayNotificationPreventDuplicates =
           relayNotificationPreventDuplicates ?? true,
       relayNotificationCooldownMinutes = relayNotificationCooldownMinutes ?? 5,
       deviceRestartNotificationEnabled =
           deviceRestartNotificationEnabled ?? false,
       deviceRestartNotificationEmail = deviceRestartNotificationEmail ?? '',
       voltageNotificationEnabled = voltageNotificationEnabled ?? false,
       voltageNotificationEmail = voltageNotificationEmail ?? '',
       voltageHighThreshold = voltageHighThreshold ?? 14.0,
       voltageLowThreshold = voltageLowThreshold ?? 11.0,
       ioxNetEnabled = ioxNetEnabled ?? false;

  factory Settings({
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
    DateTime? deviceStartTime,
  }) = _SettingsImpl;

  factory Settings.fromJson(Map<String, dynamic> jsonSerialization) {
    return Settings(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String?,
      description: jsonSerialization['description'] as String?,
      maintainerContactInfo:
          jsonSerialization['maintainerContactInfo'] as String?,
      location: jsonSerialization['location'] as String?,
      smtpHost: jsonSerialization['smtpHost'] as String?,
      smtpPort: jsonSerialization['smtpPort'] as int?,
      smtpUsername: jsonSerialization['smtpUsername'] as String?,
      smtpPassword: jsonSerialization['smtpPassword'] as String?,
      smtpFromEmail: jsonSerialization['smtpFromEmail'] as String?,
      smtpFromName: jsonSerialization['smtpFromName'] as String?,
      smtpUseTls: jsonSerialization['smtpUseTls'] as bool?,
      smtpUseStartTls: jsonSerialization['smtpUseStartTls'] as bool?,
      relayNotificationEnabled:
          jsonSerialization['relayNotificationEnabled'] as bool?,
      relayNotificationEmail:
          jsonSerialization['relayNotificationEmail'] as String?,
      relayNotificationPreventDuplicates:
          jsonSerialization['relayNotificationPreventDuplicates'] as bool?,
      relayNotificationCooldownMinutes:
          jsonSerialization['relayNotificationCooldownMinutes'] as int?,
      deviceRestartNotificationEnabled:
          jsonSerialization['deviceRestartNotificationEnabled'] as bool?,
      deviceRestartNotificationEmail:
          jsonSerialization['deviceRestartNotificationEmail'] as String?,
      voltageNotificationEnabled:
          jsonSerialization['voltageNotificationEnabled'] as bool?,
      voltageNotificationEmail:
          jsonSerialization['voltageNotificationEmail'] as String?,
      voltageHighThreshold: (jsonSerialization['voltageHighThreshold'] as num?)
          ?.toDouble(),
      voltageLowThreshold: (jsonSerialization['voltageLowThreshold'] as num?)
          ?.toDouble(),
      ioxNetEnabled: jsonSerialization['ioxNetEnabled'] as bool?,
      deviceStartTime: jsonSerialization['deviceStartTime'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['deviceStartTime'],
            ),
    );
  }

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

  /// Returns a shallow copy of this [Settings]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Settings copyWith({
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
    DateTime? deviceStartTime,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Settings',
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'maintainerContactInfo': maintainerContactInfo,
      'location': location,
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
      'relayNotificationPreventDuplicates': relayNotificationPreventDuplicates,
      'relayNotificationCooldownMinutes': relayNotificationCooldownMinutes,
      'deviceRestartNotificationEnabled': deviceRestartNotificationEnabled,
      'deviceRestartNotificationEmail': deviceRestartNotificationEmail,
      'voltageNotificationEnabled': voltageNotificationEnabled,
      'voltageNotificationEmail': voltageNotificationEmail,
      'voltageHighThreshold': voltageHighThreshold,
      'voltageLowThreshold': voltageLowThreshold,
      'ioxNetEnabled': ioxNetEnabled,
      if (deviceStartTime != null) 'deviceStartTime': deviceStartTime?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Settings',
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'maintainerContactInfo': maintainerContactInfo,
      'location': location,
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
      'relayNotificationPreventDuplicates': relayNotificationPreventDuplicates,
      'relayNotificationCooldownMinutes': relayNotificationCooldownMinutes,
      'deviceRestartNotificationEnabled': deviceRestartNotificationEnabled,
      'deviceRestartNotificationEmail': deviceRestartNotificationEmail,
      'voltageNotificationEnabled': voltageNotificationEnabled,
      'voltageNotificationEmail': voltageNotificationEmail,
      'voltageHighThreshold': voltageHighThreshold,
      'voltageLowThreshold': voltageLowThreshold,
      'ioxNetEnabled': ioxNetEnabled,
      if (deviceStartTime != null) 'deviceStartTime': deviceStartTime?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettingsImpl extends Settings {
  _SettingsImpl({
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
    DateTime? deviceStartTime,
  }) : super._(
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
         relayNotificationPreventDuplicates: relayNotificationPreventDuplicates,
         relayNotificationCooldownMinutes: relayNotificationCooldownMinutes,
         deviceRestartNotificationEnabled: deviceRestartNotificationEnabled,
         deviceRestartNotificationEmail: deviceRestartNotificationEmail,
         voltageNotificationEnabled: voltageNotificationEnabled,
         voltageNotificationEmail: voltageNotificationEmail,
         voltageHighThreshold: voltageHighThreshold,
         voltageLowThreshold: voltageLowThreshold,
         ioxNetEnabled: ioxNetEnabled,
         deviceStartTime: deviceStartTime,
       );

  /// Returns a shallow copy of this [Settings]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Settings copyWith({
    Object? id = _Undefined,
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
    Object? deviceStartTime = _Undefined,
  }) {
    return Settings(
      id: id is int? ? id : this.id,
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
      deviceStartTime: deviceStartTime is DateTime?
          ? deviceStartTime
          : this.deviceStartTime,
    );
  }
}
