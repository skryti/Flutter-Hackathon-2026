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

abstract class DiscoveryHistory
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DiscoveryHistory._({
    this.id,
    required this.authUserId,
    required this.wordEntryId,
    required this.action,
    required this.discoveredAt,
  });

  factory DiscoveryHistory({
    int? id,
    required _isc.UuidValue authUserId,
    required int wordEntryId,
    required String action,
    required DateTime discoveredAt,
  }) = _DiscoveryHistoryImpl;

  factory DiscoveryHistory.fromJson(Map<String, dynamic> jsonSerialization) {
    return DiscoveryHistory(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      wordEntryId: jsonSerialization['wordEntryId'] as int,
      action: jsonSerialization['action'] as String,
      discoveredAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['discoveredAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  int wordEntryId;

  String action;

  DateTime discoveredAt;

  /// Returns a shallow copy of this [DiscoveryHistory]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DiscoveryHistory copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    int? wordEntryId,
    String? action,
    DateTime? discoveredAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiscoveryHistory',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      'action': action,
      'discoveredAt': discoveredAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DiscoveryHistory',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      'action': action,
      'discoveredAt': discoveredAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DiscoveryHistoryImpl extends DiscoveryHistory {
  _DiscoveryHistoryImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required int wordEntryId,
    required String action,
    required DateTime discoveredAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         wordEntryId: wordEntryId,
         action: action,
         discoveredAt: discoveredAt,
       );

  /// Returns a shallow copy of this [DiscoveryHistory]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DiscoveryHistory copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    int? wordEntryId,
    String? action,
    DateTime? discoveredAt,
  }) {
    return DiscoveryHistory(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      wordEntryId: wordEntryId ?? this.wordEntryId,
      action: action ?? this.action,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }
}
