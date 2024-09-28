import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/questions/models/question.dart';

part 'question_main.freezed.dart';
part 'question_main.g.dart';

@freezed
class QuestionMain with _$QuestionMain {
  const factory QuestionMain({
    int? totalQ,
    List<Question>? result,
    int? nextPoll,
    int? coinsEarned,
  }) = _QuestionMain;

  factory QuestionMain.fromJson(Map<String, dynamic> json) =>
      _$QuestionMainFromJson(json);
}
