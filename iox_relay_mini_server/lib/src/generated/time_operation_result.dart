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

abstract class TimeOperationResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TimeOperationResult._({
    required this.status,
    this.message,
    this.error,
  });

  factory TimeOperationResult({
    required int status,
    String? message,
    String? error,
  }) = _TimeOperationResultImpl;

  factory TimeOperationResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimeOperationResult(
      status: jsonSerialization['status'] as int,
      message: jsonSerialization['message'] as String?,
      error: jsonSerialization['error'] as String?,
    );
  }

  int status;

  String? message;

  String? error;

  /// Returns a shallow copy of this [TimeOperationResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TimeOperationResult copyWith({
    int? status,
    String? message,
    String? error,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimeOperationResult',
      'status': status,
      if (message != null) 'message': message,
      if (error != null) 'error': error,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimeOperationResult',
      'status': status,
      if (message != null) 'message': message,
      if (error != null) 'error': error,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TimeOperationResultImpl extends TimeOperationResult {
  _TimeOperationResultImpl({
    required int status,
    String? message,
    String? error,
  }) : super._(
         status: status,
         message: message,
         error: error,
       );

  /// Returns a shallow copy of this [TimeOperationResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TimeOperationResult copyWith({
    int? status,
    Object? message = _Undefined,
    Object? error = _Undefined,
  }) {
    return TimeOperationResult(
      status: status ?? this.status,
      message: message is String? ? message : this.message,
      error: error is String? ? error : this.error,
    );
  }
}
