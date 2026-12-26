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
import '../vocabulary/saved_word.dart' as _ics7mtzu;
import '../vocabulary/word_details.dart' as _ifzmw9nc;

abstract class SavedWordView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SavedWordView._({
    required this.savedWord,
    required this.details,
  });

  factory SavedWordView({
    required _ics7mtzu.SavedWord savedWord,
    required _ifzmw9nc.WordDetails details,
  }) = _SavedWordViewImpl;

  factory SavedWordView.fromJson(Map<String, dynamic> jsonSerialization) {
    return SavedWordView(
      savedWord: _irfvbxxn.Protocol().deserialize<_ics7mtzu.SavedWord>(
        jsonSerialization['savedWord'],
      ),
      details: _irfvbxxn.Protocol().deserialize<_ifzmw9nc.WordDetails>(
        jsonSerialization['details'],
      ),
    );
  }

  _ics7mtzu.SavedWord savedWord;

  _ifzmw9nc.WordDetails details;

  /// Returns a shallow copy of this [SavedWordView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SavedWordView copyWith({
    _ics7mtzu.SavedWord? savedWord,
    _ifzmw9nc.WordDetails? details,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SavedWordView',
      'savedWord': savedWord.toJson(),
      'details': details.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SavedWordView',
      'savedWord': savedWord.toJsonForProtocol(),
      'details': details.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SavedWordViewImpl extends SavedWordView {
  _SavedWordViewImpl({
    required _ics7mtzu.SavedWord savedWord,
    required _ifzmw9nc.WordDetails details,
  }) : super._(
         savedWord: savedWord,
         details: details,
       );

  /// Returns a shallow copy of this [SavedWordView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SavedWordView copyWith({
    _ics7mtzu.SavedWord? savedWord,
    _ifzmw9nc.WordDetails? details,
  }) {
    return SavedWordView(
      savedWord: savedWord ?? this.savedWord.copyWith(),
      details: details ?? this.details.copyWith(),
    );
  }
}
