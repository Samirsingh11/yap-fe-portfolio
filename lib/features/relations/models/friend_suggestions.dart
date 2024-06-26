import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/relations/models/suggested_user.dart';

part 'friend_suggestions.freezed.dart';
part 'friend_suggestions.g.dart';

List<SuggestedUser> _parseMfToValue(List data) {
  return data
      .map((e) => <String, dynamic>{...e, 'value': e['mf']})
      .map((e) => SuggestedUser.fromJson(e))
      .toList();
}

/// A model for friend suggestions.
@freezed
class FriendSuggestions with _$FriendSuggestions {
  const FriendSuggestions._();

  factory FriendSuggestions({
    @Default([]) @JsonKey(name: 'pymk') List<SuggestedUser> peopleYouMayKnow,
    @Default([]) @JsonKey(name: 'fof') List<SuggestedUser> friendsOfFriends,
    @Default([]) @JsonKey(name: 's') List<SuggestedUser> fromSchool,
    @Default([])
    @JsonKey(name: 'c', fromJson: _parseMfToValue)
    List<SuggestedUser> fromContacts,
    @Default([])
    @JsonKey(name: 'ci', fromJson: _parseMfToValue)
    List<SuggestedUser> contactsToInvite,
  }) = _FriendSuggestions;

  List<SuggestedUser> get allExceptContacts =>
      peopleYouMayKnow + friendsOfFriends + fromSchool;

  List<SuggestedUser> get all =>
      allExceptContacts + fromContacts + contactsToInvite;

  factory FriendSuggestions.fromJson(Map<String, dynamic> json) =>
      _$FriendSuggestionsFromJson(json);
}
