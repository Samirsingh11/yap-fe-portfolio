import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/utils/generics.dart';

part 'inbox_question.freezed.dart';
part 'inbox_question.g.dart';

@freezed
class InboxQuestion with _$InboxQuestion {
  const factory InboxQuestion({
    required int id,
    required String prompt,
    String? imageUrl,
    @JsonKey(fromJson: Gender.fromJson) required Gender attempterGender,
    String? emoji,
    String? title,
    required List<InboxQuestionOption> options,
    required int selectedIdx,
    String? hintRevealed,
    bool? toInvite,
    bool? toShare,
    int? nameRevealed,
    bool? attempterNotActive,
    bool? fromAnon,
  }) = _InboxQuestion;

  factory InboxQuestion.fromJson(Map<String, dynamic> json) =>
      _$InboxQuestionFromJson(json);
}
