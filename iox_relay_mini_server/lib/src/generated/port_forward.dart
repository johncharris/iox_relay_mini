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
import 'port_forward_protocol.dart' as _i2;

abstract class PortForward
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PortForward._({
    this.id,
    required this.name,
    required this.externalPortStart,
    this.externalPortEnd,
    required this.internalPortStart,
    this.internalPortEnd,
    required this.targetHost,
    _i2.PortForwardProtocol? protocol,
    bool? isEnabled,
    this.description,
  }) : protocol = protocol ?? _i2.PortForwardProtocol.tcp,
       isEnabled = isEnabled ?? true;

  factory PortForward({
    int? id,
    required String name,
    required int externalPortStart,
    int? externalPortEnd,
    required int internalPortStart,
    int? internalPortEnd,
    required String targetHost,
    _i2.PortForwardProtocol? protocol,
    bool? isEnabled,
    String? description,
  }) = _PortForwardImpl;

  factory PortForward.fromJson(Map<String, dynamic> jsonSerialization) {
    return PortForward(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      externalPortStart: jsonSerialization['externalPortStart'] as int,
      externalPortEnd: jsonSerialization['externalPortEnd'] as int?,
      internalPortStart: jsonSerialization['internalPortStart'] as int,
      internalPortEnd: jsonSerialization['internalPortEnd'] as int?,
      targetHost: jsonSerialization['targetHost'] as String,
      protocol: jsonSerialization['protocol'] == null
          ? null
          : _i2.PortForwardProtocol.fromJson(
              (jsonSerialization['protocol'] as String),
            ),
      isEnabled: jsonSerialization['isEnabled'] as bool?,
      description: jsonSerialization['description'] as String?,
    );
  }

  int? id;

  String name;

  int externalPortStart;

  int? externalPortEnd;

  int internalPortStart;

  int? internalPortEnd;

  String targetHost;

  _i2.PortForwardProtocol protocol;

  bool isEnabled;

  String? description;

  /// Returns a shallow copy of this [PortForward]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PortForward copyWith({
    int? id,
    String? name,
    int? externalPortStart,
    int? externalPortEnd,
    int? internalPortStart,
    int? internalPortEnd,
    String? targetHost,
    _i2.PortForwardProtocol? protocol,
    bool? isEnabled,
    String? description,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PortForward',
      if (id != null) 'id': id,
      'name': name,
      'externalPortStart': externalPortStart,
      if (externalPortEnd != null) 'externalPortEnd': externalPortEnd,
      'internalPortStart': internalPortStart,
      if (internalPortEnd != null) 'internalPortEnd': internalPortEnd,
      'targetHost': targetHost,
      'protocol': protocol.toJson(),
      'isEnabled': isEnabled,
      if (description != null) 'description': description,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PortForward',
      if (id != null) 'id': id,
      'name': name,
      'externalPortStart': externalPortStart,
      if (externalPortEnd != null) 'externalPortEnd': externalPortEnd,
      'internalPortStart': internalPortStart,
      if (internalPortEnd != null) 'internalPortEnd': internalPortEnd,
      'targetHost': targetHost,
      'protocol': protocol.toJson(),
      'isEnabled': isEnabled,
      if (description != null) 'description': description,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PortForwardImpl extends PortForward {
  _PortForwardImpl({
    int? id,
    required String name,
    required int externalPortStart,
    int? externalPortEnd,
    required int internalPortStart,
    int? internalPortEnd,
    required String targetHost,
    _i2.PortForwardProtocol? protocol,
    bool? isEnabled,
    String? description,
  }) : super._(
         id: id,
         name: name,
         externalPortStart: externalPortStart,
         externalPortEnd: externalPortEnd,
         internalPortStart: internalPortStart,
         internalPortEnd: internalPortEnd,
         targetHost: targetHost,
         protocol: protocol,
         isEnabled: isEnabled,
         description: description,
       );

  /// Returns a shallow copy of this [PortForward]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PortForward copyWith({
    Object? id = _Undefined,
    String? name,
    int? externalPortStart,
    Object? externalPortEnd = _Undefined,
    int? internalPortStart,
    Object? internalPortEnd = _Undefined,
    String? targetHost,
    _i2.PortForwardProtocol? protocol,
    bool? isEnabled,
    Object? description = _Undefined,
  }) {
    return PortForward(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      externalPortStart: externalPortStart ?? this.externalPortStart,
      externalPortEnd: externalPortEnd is int?
          ? externalPortEnd
          : this.externalPortEnd,
      internalPortStart: internalPortStart ?? this.internalPortStart,
      internalPortEnd: internalPortEnd is int?
          ? internalPortEnd
          : this.internalPortEnd,
      targetHost: targetHost ?? this.targetHost,
      protocol: protocol ?? this.protocol,
      isEnabled: isEnabled ?? this.isEnabled,
      description: description is String? ? description : this.description,
    );
  }
}
