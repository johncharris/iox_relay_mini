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

abstract class TimeInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TimeInfo._({
    required this.timeZone,
    required this.ntp,
    required this.dateTime,
  });

  factory TimeInfo({
    required String timeZone,
    required bool ntp,
    required DateTime dateTime,
  }) = _TimeInfoImpl;

  factory TimeInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimeInfo(
      timeZone: jsonSerialization['timeZone'] as String,
      ntp: jsonSerialization['ntp'] as bool,
      dateTime: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['dateTime'],
      ),
    );
  }

  String timeZone;

  bool ntp;

  DateTime dateTime;

  /// Returns a shallow copy of this [TimeInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TimeInfo copyWith({
    String? timeZone,
    bool? ntp,
    DateTime? dateTime,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimeInfo',
      'timeZone': timeZone,
      'ntp': ntp,
      'dateTime': dateTime.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimeInfo',
      'timeZone': timeZone,
      'ntp': ntp,
      'dateTime': dateTime.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TimeInfoImpl extends TimeInfo {
  _TimeInfoImpl({
    required String timeZone,
    required bool ntp,
    required DateTime dateTime,
  }) : super._(
         timeZone: timeZone,
         ntp: ntp,
         dateTime: dateTime,
       );

  /// Returns a shallow copy of this [TimeInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TimeInfo copyWith({
    String? timeZone,
    bool? ntp,
    DateTime? dateTime,
  }) {
    return TimeInfo(
      timeZone: timeZone ?? this.timeZone,
      ntp: ntp ?? this.ntp,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
