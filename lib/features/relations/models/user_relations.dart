import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';

part 'user_relations.freezed.dart';
part 'user_relations.g.dart';

/// A model for user relations.
@freezed
class UserRelations with _$UserRelations {
  const UserRelations._();

  factory UserRelations({
    required User user,
    required RelationsStatusEnum status,
  }) = _UserRelations;

  factory UserRelations.fromJson(Map<String, dynamic> json) =>
      _$UserRelationsFromJson(json);
}
