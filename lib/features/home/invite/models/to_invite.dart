import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/invite/models/individual_invite.dart';

part 'to_invite.freezed.dart';
part 'to_invite.g.dart';

@freezed
class ToInviteData with _$ToInviteData {
  const factory ToInviteData(
      {required int totalResult,
      @JsonKey(name: 'results')
      required List<IndividualInviteData>? data}) = _ToInviteData;

  factory ToInviteData.fromJson(Map<String, dynamic> json) =>
      _$ToInviteDataFromJson(json);
}
