import 'package:freezed_annotation/freezed_annotation.dart';

part 'individual_invite.freezed.dart';
part 'individual_invite.g.dart';

@freezed
class IndividualInviteData with _$IndividualInviteData {
  const factory IndividualInviteData(
      {required int id,
      required String number,
      required int inviteType,
      String? inviteLink}) = _IndividualInviteData;

  factory IndividualInviteData.fromJson(Map<String, dynamic> json) =>
      _$IndividualInviteDataFromJson(json);
}
