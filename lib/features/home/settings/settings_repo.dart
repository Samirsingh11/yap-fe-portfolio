import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_main.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

class SettingsRepository with BaseRepository {
  const SettingsRepository._();

  static const instance = SettingsRepository._();

  Future<QuestionMain> deleteAccount() async {
    try {
      final response = await dio.get(
        '/polls',
        options: CustomDioOptions(showErrorSnackBar: true),
      );

      if (response.data['next_poll'] != null) {
        return QuestionMain(nextPoll: response.data['next_poll']);
      }

      final questions = (response.data['result'] as List).map((r) {
        return Question.fromJson(r);
      }).toList();
      final totalQ = response.data['total_q'] as int;

      return QuestionMain(totalQ: totalQ, result: questions);
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }

  Future<void> deactivateAccount(
      {required int activityId, required int? optionId}) async {
    final finalData = {'activity_id': activityId, 'option_id': optionId};
    try {
      await dio.post(
        '/polls/attempt',
        data: finalData,
        options: CustomDioOptions(showErrorSnackBar: true),
      );
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }
}
