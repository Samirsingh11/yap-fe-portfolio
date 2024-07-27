import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_option.freezed.dart';
part 'question_option.g.dart';

@freezed
class QuestionOption with _$QuestionOption {
  const factory QuestionOption({
    required int id,
    required String type,
    required String name,
    required String? initials,
    @JsonKey(name: 'img_url') String? imageUrl,
  }) = _QuestionOption;

  factory QuestionOption.fromJson(Map<String, dynamic> json) =>
      _$QuestionOptionFromJson(json);
}
