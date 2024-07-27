import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';

part 'suggested_user.freezed.dart';
part 'suggested_user.g.dart';

/// A model for a suggested user to be a friend.
@freezed
class SuggestedUser with _$SuggestedUser {
  const SuggestedUser._();

  factory SuggestedUser({
    required int id,
    String? firstName,
    String? lastName,
    String? profilePic,
    @Default(null) String? subtitle,
    String? title,
    String? initials,
    String? number,
    @Default(false) bool? isTick,
    @Default(RelationsStatusEnum.none) RelationsStatusEnum? status,
    @Default(false) bool isCrossable,
  }) = _SuggestedUser;

  String get name => title ?? '${firstName ?? ''} ${lastName ?? ''}';

  factory SuggestedUser.fromJson(Map<String, dynamic> json) =>
      _$SuggestedUserFromJson(json);

  SuggestedUser setTick(bool value) => copyWith(isTick: value);
}
