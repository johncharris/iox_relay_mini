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

abstract class VoltageReading
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  VoltageReading._({
    this.id,
    required this.timestamp,
    required this.voltage,
  });

  factory VoltageReading({
    int? id,
    required DateTime timestamp,
    required double voltage,
  }) = _VoltageReadingImpl;

  factory VoltageReading.fromJson(Map<String, dynamic> jsonSerialization) {
    return VoltageReading(
      id: jsonSerialization['id'] as int?,
      timestamp: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      voltage: (jsonSerialization['voltage'] as num).toDouble(),
    );
  }

  int? id;

  DateTime timestamp;

  double voltage;

  /// Returns a shallow copy of this [VoltageReading]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  VoltageReading copyWith({
    int? id,
    DateTime? timestamp,
    double? voltage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VoltageReading',
      if (id != null) 'id': id,
      'timestamp': timestamp.toJson(),
      'voltage': voltage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VoltageReading',
      if (id != null) 'id': id,
      'timestamp': timestamp.toJson(),
      'voltage': voltage,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VoltageReadingImpl extends VoltageReading {
  _VoltageReadingImpl({
    int? id,
    required DateTime timestamp,
    required double voltage,
  }) : super._(
         id: id,
         timestamp: timestamp,
         voltage: voltage,
       );

  /// Returns a shallow copy of this [VoltageReading]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  VoltageReading copyWith({
    Object? id = _Undefined,
    DateTime? timestamp,
    double? voltage,
  }) {
    return VoltageReading(
      id: id is int? ? id : this.id,
      timestamp: timestamp ?? this.timestamp,
      voltage: voltage ?? this.voltage,
    );
  }
}
