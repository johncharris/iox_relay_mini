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

abstract class AuthResponse
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AuthResponse._({
    required this.success,
    this.token,
    this.username,
    this.message,
  });

  factory AuthResponse({
    required bool success,
    String? token,
    String? username,
    String? message,
  }) = _AuthResponseImpl;

  factory AuthResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthResponse(
      success: jsonSerialization['success'] as bool,
      token: jsonSerialization['token'] as String?,
      username: jsonSerialization['username'] as String?,
      message: jsonSerialization['message'] as String?,
    );
  }

  bool success;

  String? token;

  String? username;

  String? message;

  /// Returns a shallow copy of this [AuthResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthResponse copyWith({
    bool? success,
    String? token,
    String? username,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthResponse',
      'success': success,
      if (token != null) 'token': token,
      if (username != null) 'username': username,
      if (message != null) 'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuthResponse',
      'success': success,
      if (token != null) 'token': token,
      if (username != null) 'username': username,
      if (message != null) 'message': message,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuthResponseImpl extends AuthResponse {
  _AuthResponseImpl({
    required bool success,
    String? token,
    String? username,
    String? message,
  }) : super._(
         success: success,
         token: token,
         username: username,
         message: message,
       );

  /// Returns a shallow copy of this [AuthResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthResponse copyWith({
    bool? success,
    Object? token = _Undefined,
    Object? username = _Undefined,
    Object? message = _Undefined,
  }) {
    return AuthResponse(
      success: success ?? this.success,
      token: token is String? ? token : this.token,
      username: username is String? ? username : this.username,
      message: message is String? ? message : this.message,
    );
  }
}
