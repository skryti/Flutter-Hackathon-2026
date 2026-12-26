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
import 'package:hello_serverpod_client/src/protocol/protocol.dart' as _irfvbxxn;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../vocabulary/word_entry.dart' as _idscfktl;

abstract class DiscoveryHistoryItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DiscoveryHistoryItem._({
    required this.id,
    required this.action,
    required this.discoveredAt,
    required this.wordEntry,
    required this.isSaved,
  });

  factory DiscoveryHistoryItem({
    required int id,
    required String action,
    required DateTime discoveredAt,
    required _idscfktl.WordEntry wordEntry,
    required bool isSaved,
  }) = _DiscoveryHistoryItemImpl;

  factory DiscoveryHistoryItem.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return DiscoveryHistoryItem(
      id: jsonSerialization['id'] as int,
      action: jsonSerialization['action'] as String,
      discoveredAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['discoveredAt'],
      ),
      wordEntry: _irfvbxxn.Protocol().deserialize<_idscfktl.WordEntry>(
        jsonSerialization['wordEntry'],
      ),
      isSaved: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSaved']),
    );
  }

  int id;

  String action;

  DateTime discoveredAt;

  _idscfktl.WordEntry wordEntry;

  bool isSaved;

  /// Returns a shallow copy of this [DiscoveryHistoryItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DiscoveryHistoryItem copyWith({
    int? id,
    String? action,
    DateTime? discoveredAt,
    _idscfktl.WordEntry? wordEntry,
    bool? isSaved,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiscoveryHistoryItem',
      'id': id,
      'action': action,
      'discoveredAt': discoveredAt.toJson(),
      'wordEntry': wordEntry.toJson(),
      'isSaved': isSaved,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DiscoveryHistoryItem',
      'id': id,
      'action': action,
      'discoveredAt': discoveredAt.toJson(),
      'wordEntry': wordEntry.toJsonForProtocol(),
      'isSaved': isSaved,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DiscoveryHistoryItemImpl extends DiscoveryHistoryItem {
  _DiscoveryHistoryItemImpl({
    required int id,
    required String action,
    required DateTime discoveredAt,
    required _idscfktl.WordEntry wordEntry,
    required bool isSaved,
  }) : super._(
         id: id,
         action: action,
         discoveredAt: discoveredAt,
         wordEntry: wordEntry,
         isSaved: isSaved,
       );

  /// Returns a shallow copy of this [DiscoveryHistoryItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DiscoveryHistoryItem copyWith({
    int? id,
    String? action,
    DateTime? discoveredAt,
    _idscfktl.WordEntry? wordEntry,
    bool? isSaved,
  }) {
    return DiscoveryHistoryItem(
      id: id ?? this.id,
      action: action ?? this.action,
      discoveredAt: discoveredAt ?? this.discoveredAt,
      wordEntry: wordEntry ?? this.wordEntry.copyWith(),
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
