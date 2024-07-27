import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/questions/models/question_option.dart';

part 'question_more_options.freezed.dart';
part 'question_more_options.g.dart';

@freezed
class QuestionMoreOptions with _$QuestionMoreOptions {
  const factory QuestionMoreOptions({
    required int setNo,
    required List<QuestionOption> options,
  }) = _QuestionMoreOptions;

  factory QuestionMoreOptions.fromJson(Map<String, dynamic> json) =>
      _$QuestionMoreOptionsFromJson(json);
}
