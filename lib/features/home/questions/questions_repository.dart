import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/utils/base_repository.dart';

class QuestionsRepository with BaseRepository {
  const QuestionsRepository._();

  static const instance = QuestionsRepository._();

  Future<List<Question>> getQuestions() async {
    await Future.delayed(const Duration(seconds: 2));
    return [];
  }
}
