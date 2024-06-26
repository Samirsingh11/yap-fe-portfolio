import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/user.dart';

part 'suggested_user.freezed.dart';
part 'suggested_user.g.dart';

/// A model for a suggested user to be a friend.
@freezed
class SuggestedUser with _$SuggestedUser {
  const SuggestedUser._();

  factory SuggestedUser({
    User? user,
    @JsonKey(name: 'value') required int mutualValue,
    @JsonKey(name: 'p') String? phone,
    int? type,
  }) = _SuggestedUser;

  String get id => (user?.id.toString() ?? phone)!;

  factory SuggestedUser.fromJson(Map<String, dynamic> json) =>
      _$SuggestedUserFromJson(json);
}
