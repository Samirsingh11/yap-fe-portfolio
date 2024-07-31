import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/shop/models/shop_questions.dart';

part 'product_questions.freezed.dart';
part 'product_questions.g.dart';

@freezed
class ProductQuestions with _$ProductQuestions {
  const factory ProductQuestions(
      {required int maxResult,
      required List<ShopQuestions> questions}) = _ProductQuestions;

  factory ProductQuestions.fromJson(Map<String, dynamic> json) =>
      _$ProductQuestionsFromJson(json);
}
