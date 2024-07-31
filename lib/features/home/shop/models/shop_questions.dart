import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/utils/generics.dart';

part 'shop_questions.freezed.dart';
part 'shop_questions.g.dart';

@freezed
class ShopQuestions with _$ShopQuestions {
  const factory ShopQuestions({
    required int id,
    @JsonKey(name: 'prompt') required String text,
    String? emoji,
    String? imgUrl,
  }) = _ShopQuestions;

  factory ShopQuestions.fromJson(Map<String, dynamic> json) =>
      _$ShopQuestionsFromJson(json);
}
