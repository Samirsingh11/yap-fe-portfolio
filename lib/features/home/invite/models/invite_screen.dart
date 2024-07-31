import 'package:freezed_annotation/freezed_annotation.dart';

part 'invite_screen.freezed.dart';
part 'invite_screen.g.dart';

@freezed
class InviteScreenData with _$InviteScreenData {
  const factory InviteScreenData(
      {required int totalInvites,
      required String title1,
      required String pageTitle,
      required String shareText,
      @JsonKey(name: 'title_1_final_page') required String title1FinalPage,
      @JsonKey(name: 'title_2_final_page') String? title2FinalPage,
      @JsonKey(name: 'final_page_btn_txt') required String finalPageBtnTxt,
      String? title2,
      String? subtitle,
      required String profilePicEmptyStateText,
      required String searchText,
      required List<String> results}) = _InviteScreenData;

  factory InviteScreenData.fromJson(Map<String, dynamic> json) =>
      _$InviteScreenDataFromJson(json);
}
