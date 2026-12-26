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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class WordMeaningItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WordMeaningItem._({
    required this.definition,
    this.example,
  });

  factory WordMeaningItem({
    required String definition,
    String? example,
  }) = _WordMeaningItemImpl;

  factory WordMeaningItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordMeaningItem(
      definition: jsonSerialization['definition'] as String,
      example: jsonSerialization['example'] as String?,
    );
  }

  String definition;

  String? example;

  /// Returns a shallow copy of this [WordMeaningItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WordMeaningItem copyWith({
    String? definition,
    String? example,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordMeaningItem',
      'definition': definition,
      if (example != null) 'example': example,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordMeaningItem',
      'definition': definition,
      if (example != null) 'example': example,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WordMeaningItemImpl extends WordMeaningItem {
  _WordMeaningItemImpl({
    required String definition,
    String? example,
  }) : super._(
         definition: definition,
         example: example,
       );

  /// Returns a shallow copy of this [WordMeaningItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WordMeaningItem copyWith({
    String? definition,
    Object? example = _Undefined,
  }) {
    return WordMeaningItem(
      definition: definition ?? this.definition,
      example: example is String? ? example : this.example,
    );
  }
}
