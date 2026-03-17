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

abstract class PortForwardTestResultDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PortForwardTestResultDto._({
    required this.success,
    this.portForwardName,
    this.targetReachable,
    required this.message,
    this.error,
  });

  factory PortForwardTestResultDto({
    required bool success,
    String? portForwardName,
    bool? targetReachable,
    required String message,
    String? error,
  }) = _PortForwardTestResultDtoImpl;

  factory PortForwardTestResultDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PortForwardTestResultDto(
      success: jsonSerialization['success'] as bool,
      portForwardName: jsonSerialization['portForwardName'] as String?,
      targetReachable: jsonSerialization['targetReachable'] as bool?,
      message: jsonSerialization['message'] as String,
      error: jsonSerialization['error'] as String?,
    );
  }

  bool success;

  String? portForwardName;

  bool? targetReachable;

  String message;

  String? error;

  /// Returns a shallow copy of this [PortForwardTestResultDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PortForwardTestResultDto copyWith({
    bool? success,
    String? portForwardName,
    bool? targetReachable,
    String? message,
    String? error,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PortForwardTestResultDto',
      'success': success,
      if (portForwardName != null) 'portForwardName': portForwardName,
      if (targetReachable != null) 'targetReachable': targetReachable,
      'message': message,
      if (error != null) 'error': error,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PortForwardTestResultDto',
      'success': success,
      if (portForwardName != null) 'portForwardName': portForwardName,
      if (targetReachable != null) 'targetReachable': targetReachable,
      'message': message,
      if (error != null) 'error': error,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PortForwardTestResultDtoImpl extends PortForwardTestResultDto {
  _PortForwardTestResultDtoImpl({
    required bool success,
    String? portForwardName,
    bool? targetReachable,
    required String message,
    String? error,
  }) : super._(
         success: success,
         portForwardName: portForwardName,
         targetReachable: targetReachable,
         message: message,
         error: error,
       );

  /// Returns a shallow copy of this [PortForwardTestResultDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PortForwardTestResultDto copyWith({
    bool? success,
    Object? portForwardName = _Undefined,
    Object? targetReachable = _Undefined,
    String? message,
    Object? error = _Undefined,
  }) {
    return PortForwardTestResultDto(
      success: success ?? this.success,
      portForwardName: portForwardName is String?
          ? portForwardName
          : this.portForwardName,
      targetReachable: targetReachable is bool?
          ? targetReachable
          : this.targetReachable,
      message: message ?? this.message,
      error: error is String? ? error : this.error,
    );
  }
}
