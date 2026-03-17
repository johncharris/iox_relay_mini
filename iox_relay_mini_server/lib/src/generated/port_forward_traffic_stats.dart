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

abstract class PortForwardTrafficStats
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PortForwardTrafficStats._({
    this.portForwardId,
    required this.name,
    required this.protocol,
    required this.externalPort,
    required this.targetHost,
    required this.internalPort,
    required this.packetsCount,
    required this.bytesTransferred,
    required this.timestamp,
  });

  factory PortForwardTrafficStats({
    int? portForwardId,
    required String name,
    required String protocol,
    required int externalPort,
    required String targetHost,
    required int internalPort,
    required int packetsCount,
    required int bytesTransferred,
    required DateTime timestamp,
  }) = _PortForwardTrafficStatsImpl;

  factory PortForwardTrafficStats.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PortForwardTrafficStats(
      portForwardId: jsonSerialization['portForwardId'] as int?,
      name: jsonSerialization['name'] as String,
      protocol: jsonSerialization['protocol'] as String,
      externalPort: jsonSerialization['externalPort'] as int,
      targetHost: jsonSerialization['targetHost'] as String,
      internalPort: jsonSerialization['internalPort'] as int,
      packetsCount: jsonSerialization['packetsCount'] as int,
      bytesTransferred: jsonSerialization['bytesTransferred'] as int,
      timestamp: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  int? portForwardId;

  String name;

  String protocol;

  int externalPort;

  String targetHost;

  int internalPort;

  int packetsCount;

  int bytesTransferred;

  DateTime timestamp;

  /// Returns a shallow copy of this [PortForwardTrafficStats]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PortForwardTrafficStats copyWith({
    int? portForwardId,
    String? name,
    String? protocol,
    int? externalPort,
    String? targetHost,
    int? internalPort,
    int? packetsCount,
    int? bytesTransferred,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PortForwardTrafficStats',
      if (portForwardId != null) 'portForwardId': portForwardId,
      'name': name,
      'protocol': protocol,
      'externalPort': externalPort,
      'targetHost': targetHost,
      'internalPort': internalPort,
      'packetsCount': packetsCount,
      'bytesTransferred': bytesTransferred,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PortForwardTrafficStats',
      if (portForwardId != null) 'portForwardId': portForwardId,
      'name': name,
      'protocol': protocol,
      'externalPort': externalPort,
      'targetHost': targetHost,
      'internalPort': internalPort,
      'packetsCount': packetsCount,
      'bytesTransferred': bytesTransferred,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PortForwardTrafficStatsImpl extends PortForwardTrafficStats {
  _PortForwardTrafficStatsImpl({
    int? portForwardId,
    required String name,
    required String protocol,
    required int externalPort,
    required String targetHost,
    required int internalPort,
    required int packetsCount,
    required int bytesTransferred,
    required DateTime timestamp,
  }) : super._(
         portForwardId: portForwardId,
         name: name,
         protocol: protocol,
         externalPort: externalPort,
         targetHost: targetHost,
         internalPort: internalPort,
         packetsCount: packetsCount,
         bytesTransferred: bytesTransferred,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [PortForwardTrafficStats]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PortForwardTrafficStats copyWith({
    Object? portForwardId = _Undefined,
    String? name,
    String? protocol,
    int? externalPort,
    String? targetHost,
    int? internalPort,
    int? packetsCount,
    int? bytesTransferred,
    DateTime? timestamp,
  }) {
    return PortForwardTrafficStats(
      portForwardId: portForwardId is int? ? portForwardId : this.portForwardId,
      name: name ?? this.name,
      protocol: protocol ?? this.protocol,
      externalPort: externalPort ?? this.externalPort,
      targetHost: targetHost ?? this.targetHost,
      internalPort: internalPort ?? this.internalPort,
      packetsCount: packetsCount ?? this.packetsCount,
      bytesTransferred: bytesTransferred ?? this.bytesTransferred,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
