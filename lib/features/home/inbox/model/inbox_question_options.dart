import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';

part 'inbox_question_options.freezed.dart';
part 'inbox_question_options.g.dart';

@freezed
class InboxQuestionOption with _$InboxQuestionOption {
  const factory InboxQuestionOption(
      {required int id,
      required String type,
      String? name,
      String? initials,
      @JsonKey(name: 'img_url') String? imageUrl,
      @Uint8ListConverter() Uint8List? localImg}) = _InboxQuestionOption;

  factory InboxQuestionOption.fromJson(Map<String, dynamic> json) =>
      _$InboxQuestionOptionFromJson(json);
}
