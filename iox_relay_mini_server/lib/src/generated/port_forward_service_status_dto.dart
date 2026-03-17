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

abstract class PortForwardServiceStatusDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PortForwardServiceStatusDto._({
    required this.available,
    required this.initialized,
    this.ipForwardingEnabled,
    this.tableName,
    this.chainName,
    this.activeRules,
    this.error,
  });

  factory PortForwardServiceStatusDto({
    required bool available,
    required bool initialized,
    bool? ipForwardingEnabled,
    String? tableName,
    String? chainName,
    int? activeRules,
    String? error,
  }) = _PortForwardServiceStatusDtoImpl;

  factory PortForwardServiceStatusDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PortForwardServiceStatusDto(
      available: jsonSerialization['available'] as bool,
      initialized: jsonSerialization['initialized'] as bool,
      ipForwardingEnabled: jsonSerialization['ipForwardingEnabled'] as bool?,
      tableName: jsonSerialization['tableName'] as String?,
      chainName: jsonSerialization['chainName'] as String?,
      activeRules: jsonSerialization['activeRules'] as int?,
      error: jsonSerialization['error'] as String?,
    );
  }

  bool available;

  bool initialized;

  bool? ipForwardingEnabled;

  String? tableName;

  String? chainName;

  int? activeRules;

  String? error;

  /// Returns a shallow copy of this [PortForwardServiceStatusDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PortForwardServiceStatusDto copyWith({
    bool? available,
    bool? initialized,
    bool? ipForwardingEnabled,
    String? tableName,
    String? chainName,
    int? activeRules,
    String? error,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PortForwardServiceStatusDto',
      'available': available,
      'initialized': initialized,
      if (ipForwardingEnabled != null)
        'ipForwardingEnabled': ipForwardingEnabled,
      if (tableName != null) 'tableName': tableName,
      if (chainName != null) 'chainName': chainName,
      if (activeRules != null) 'activeRules': activeRules,
      if (error != null) 'error': error,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PortForwardServiceStatusDto',
      'available': available,
      'initialized': initialized,
      if (ipForwardingEnabled != null)
        'ipForwardingEnabled': ipForwardingEnabled,
      if (tableName != null) 'tableName': tableName,
      if (chainName != null) 'chainName': chainName,
      if (activeRules != null) 'activeRules': activeRules,
      if (error != null) 'error': error,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PortForwardServiceStatusDtoImpl extends PortForwardServiceStatusDto {
  _PortForwardServiceStatusDtoImpl({
    required bool available,
    required bool initialized,
    bool? ipForwardingEnabled,
    String? tableName,
    String? chainName,
    int? activeRules,
    String? error,
  }) : super._(
         available: available,
         initialized: initialized,
         ipForwardingEnabled: ipForwardingEnabled,
         tableName: tableName,
         chainName: chainName,
         activeRules: activeRules,
         error: error,
       );

  /// Returns a shallow copy of this [PortForwardServiceStatusDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PortForwardServiceStatusDto copyWith({
    bool? available,
    bool? initialized,
    Object? ipForwardingEnabled = _Undefined,
    Object? tableName = _Undefined,
    Object? chainName = _Undefined,
    Object? activeRules = _Undefined,
    Object? error = _Undefined,
  }) {
    return PortForwardServiceStatusDto(
      available: available ?? this.available,
      initialized: initialized ?? this.initialized,
      ipForwardingEnabled: ipForwardingEnabled is bool?
          ? ipForwardingEnabled
          : this.ipForwardingEnabled,
      tableName: tableName is String? ? tableName : this.tableName,
      chainName: chainName is String? ? chainName : this.chainName,
      activeRules: activeRules is int? ? activeRules : this.activeRules,
      error: error is String? ? error : this.error,
    );
  }
}
