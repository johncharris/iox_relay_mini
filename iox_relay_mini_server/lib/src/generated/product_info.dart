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

abstract class ProductInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ProductInfo._({
    required this.productVersion,
    required this.productName,
  });

  factory ProductInfo({
    required String productVersion,
    required String productName,
  }) = _ProductInfoImpl;

  factory ProductInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductInfo(
      productVersion: jsonSerialization['productVersion'] as String,
      productName: jsonSerialization['productName'] as String,
    );
  }

  String productVersion;

  String productName;

  /// Returns a shallow copy of this [ProductInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ProductInfo copyWith({
    String? productVersion,
    String? productName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductInfo',
      'productVersion': productVersion,
      'productName': productName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductInfo',
      'productVersion': productVersion,
      'productName': productName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ProductInfoImpl extends ProductInfo {
  _ProductInfoImpl({
    required String productVersion,
    required String productName,
  }) : super._(
         productVersion: productVersion,
         productName: productName,
       );

  /// Returns a shallow copy of this [ProductInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ProductInfo copyWith({
    String? productVersion,
    String? productName,
  }) {
    return ProductInfo(
      productVersion: productVersion ?? this.productVersion,
      productName: productName ?? this.productName,
    );
  }
}
