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

abstract class IoxNetStatus
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  IoxNetStatus._({
    required this.hostname,
    required this.isRunning,
    required this.statusMessage,
    required this.managementUrl,
    required this.needsConfiguration,
  });

  factory IoxNetStatus({
    required String hostname,
    required bool isRunning,
    required String statusMessage,
    required String managementUrl,
    required bool needsConfiguration,
  }) = _IoxNetStatusImpl;

  factory IoxNetStatus.fromJson(Map<String, dynamic> jsonSerialization) {
    return IoxNetStatus(
      hostname: jsonSerialization['hostname'] as String,
      isRunning: jsonSerialization['isRunning'] as bool,
      statusMessage: jsonSerialization['statusMessage'] as String,
      managementUrl: jsonSerialization['managementUrl'] as String,
      needsConfiguration: jsonSerialization['needsConfiguration'] as bool,
    );
  }

  String hostname;

  bool isRunning;

  String statusMessage;

  String managementUrl;

  bool needsConfiguration;

  /// Returns a shallow copy of this [IoxNetStatus]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  IoxNetStatus copyWith({
    String? hostname,
    bool? isRunning,
    String? statusMessage,
    String? managementUrl,
    bool? needsConfiguration,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IoxNetStatus',
      'hostname': hostname,
      'isRunning': isRunning,
      'statusMessage': statusMessage,
      'managementUrl': managementUrl,
      'needsConfiguration': needsConfiguration,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IoxNetStatus',
      'hostname': hostname,
      'isRunning': isRunning,
      'statusMessage': statusMessage,
      'managementUrl': managementUrl,
      'needsConfiguration': needsConfiguration,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _IoxNetStatusImpl extends IoxNetStatus {
  _IoxNetStatusImpl({
    required String hostname,
    required bool isRunning,
    required String statusMessage,
    required String managementUrl,
    required bool needsConfiguration,
  }) : super._(
         hostname: hostname,
         isRunning: isRunning,
         statusMessage: statusMessage,
         managementUrl: managementUrl,
         needsConfiguration: needsConfiguration,
       );

  /// Returns a shallow copy of this [IoxNetStatus]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  IoxNetStatus copyWith({
    String? hostname,
    bool? isRunning,
    String? statusMessage,
    String? managementUrl,
    bool? needsConfiguration,
  }) {
    return IoxNetStatus(
      hostname: hostname ?? this.hostname,
      isRunning: isRunning ?? this.isRunning,
      statusMessage: statusMessage ?? this.statusMessage,
      managementUrl: managementUrl ?? this.managementUrl,
      needsConfiguration: needsConfiguration ?? this.needsConfiguration,
    );
  }
}
