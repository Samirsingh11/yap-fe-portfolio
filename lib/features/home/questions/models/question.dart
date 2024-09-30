import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/utils/generics.dart';

part 'question.freezed.dart';
part 'question.g.dart';

@freezed
class Question with _$Question {
  const factory Question({
    required int id,
    @JsonKey(name: 'prompt') required String text,
    String? emoji,
    String? imgUrl,
    required int totalOptions,
    bool? usedRewindAlready,
    @JsonKey(name: 'set_no') required int setNumber,
    @JsonKey(fromJson: colorFromHex, toJson: colorToHex) required Color color,
    @JsonKey(fromJson: colorFromHexOrNull, toJson: colorToHexOrNull)
    required Color? colorTitle,
    required List<QuestionOption> options,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
}

extension QuestionExtension on Question {
  Question setOptions(List<QuestionOption> newOptions) {
    return copyWith(options: newOptions);
  }
}
