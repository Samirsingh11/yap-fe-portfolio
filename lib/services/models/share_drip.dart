import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';

part 'share_drip.freezed.dart';
part 'share_drip.g.dart';

@freezed
class ShareDripData with _$ShareDripData {
  const ShareDripData._();

  factory ShareDripData(
      {required List<InboxQuestionOption> options,
      required String prompt,
      String? emoji,
      String? imgUrl}) = _ShareDripData;

  factory ShareDripData.fromJson(Map<String, dynamic> json) =>
      _$ShareDripDataFromJson(json);
}
