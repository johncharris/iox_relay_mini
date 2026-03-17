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

abstract class PingMessage
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PingMessage._({
    required this.timestamp,
    required this.relayId,
    required this.success,
    required this.address,
    required this.message,
  });

  factory PingMessage({
    required DateTime timestamp,
    required int relayId,
    required bool success,
    required String address,
    required String message,
  }) = _PingMessageImpl;

  factory PingMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return PingMessage(
      timestamp: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      relayId: jsonSerialization['relayId'] as int,
      success: jsonSerialization['success'] as bool,
      address: jsonSerialization['address'] as String,
      message: jsonSerialization['message'] as String,
    );
  }

  DateTime timestamp;

  int relayId;

  bool success;

  String address;

  String message;

  /// Returns a shallow copy of this [PingMessage]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PingMessage copyWith({
    DateTime? timestamp,
    int? relayId,
    bool? success,
    String? address,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PingMessage',
      'timestamp': timestamp.toJson(),
      'relayId': relayId,
      'success': success,
      'address': address,
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PingMessage',
      'timestamp': timestamp.toJson(),
      'relayId': relayId,
      'success': success,
      'address': address,
      'message': message,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _PingMessageImpl extends PingMessage {
  _PingMessageImpl({
    required DateTime timestamp,
    required int relayId,
    required bool success,
    required String address,
    required String message,
  }) : super._(
         timestamp: timestamp,
         relayId: relayId,
         success: success,
         address: address,
         message: message,
       );

  /// Returns a shallow copy of this [PingMessage]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PingMessage copyWith({
    DateTime? timestamp,
    int? relayId,
    bool? success,
    String? address,
    String? message,
  }) {
    return PingMessage(
      timestamp: timestamp ?? this.timestamp,
      relayId: relayId ?? this.relayId,
      success: success ?? this.success,
      address: address ?? this.address,
      message: message ?? this.message,
    );
  }
}
