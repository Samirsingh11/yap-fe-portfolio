import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/user.dart';

part 'people_you_may_know.freezed.dart';
part 'people_you_may_know.g.dart';

/// A model for people a user may know for friend suggestions.
@freezed
class PeopleYouMayKnow with _$PeopleYouMayKnow {
  const factory PeopleYouMayKnow({
    required User user,
    @JsonKey(name: 'value') @Default(0) int mutualConnectionsCount,
    int? type,
    List<User>? friends,
  }) = _PeopleYouMayKnow;

  factory PeopleYouMayKnow.fromJson(Map<String, dynamic> json) =>
      _$PeopleYouMayKnowFromJson(json);
}
