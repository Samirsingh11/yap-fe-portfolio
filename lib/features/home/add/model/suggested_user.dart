import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';

part 'suggested_user.freezed.dart';
part 'suggested_user.g.dart';

/// A model for a suggested user to be a friend.
@freezed
class SuggestedUser with _$SuggestedUser {
  const SuggestedUser._();

  factory SuggestedUser(
      {required int id,
      String? firstName,
      String? lastName,
      String? profilePic,
      @Default(null) String? subtitle,
      String? title,
      String? initials,
      @Uint8ListConverter() Uint8List? photoBuff,
      @Default(1) int? gradientNum,
      String? number,
      @Default(false) bool? isTick,
      @JsonKey(fromJson: RelationsStatusEnum.fromString)
      @Default(RelationsStatusEnum.none)
      RelationsStatusEnum? status,
      @Default(false) bool isCrossable,
      int? inviteType,
      String? defaultInviteLink}) = _SuggestedUser;

  String get name => title ?? '${firstName ?? ''} ${lastName ?? ''}';

  factory SuggestedUser.fromJson(Map<String, dynamic> json) =>
      _$SuggestedUserFromJson(json);

  SuggestedUser setTick(bool value) => copyWith(isTick: value);
}

class Uint8ListConverter implements JsonConverter<Uint8List?, String?> {
  const Uint8ListConverter();

  @override
  Uint8List? fromJson(String? json) {
    if (json == null) return null;
    return Uint8List.fromList(json.codeUnits);
  }

  @override
  String? toJson(Uint8List? object) {
    if (object == null) return null;
    return String.fromCharCodes(object);
  }
}
