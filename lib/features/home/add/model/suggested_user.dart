import 'package:freezed_annotation/freezed_annotation.dart';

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
    String? subtitle,
    String? title,
    String? initials,
  }) = _SuggestedUser;

  String get name => title ?? '${firstName ?? ''} ${lastName ?? ''}';

  factory SuggestedUser.fromJson(Map<String, dynamic> json) =>
      _$SuggestedUserFromJson(json);
}
