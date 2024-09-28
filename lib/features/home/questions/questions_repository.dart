import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_main.dart';
import 'package:yap/features/home/questions/models/question_more_options.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

class QuestionsRepository with BaseRepository {
  const QuestionsRepository._();

  static const instance = QuestionsRepository._();

  Future<QuestionMain> fetchQuestions() async {
    try {
      final response = await dio.get(
        '/polls',
        options: CustomDioOptions(showErrorSnackBar: true),
      );

      if (response.data['next_poll'] != null) {
        return QuestionMain(
            nextPoll: response.data['next_poll'],
            coinsEarned: response.data['coins_earned'] ?? 24);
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

  Future<Map<String, int?>> attemptOption(
      {required int activityId, required int? optionId}) async {
    final finalData = {'activity_id': activityId, 'option_id': optionId};
    try {
      final response = await dio.post(
        '/polls/attempt',
        data: finalData,
        options: CustomDioOptions(showErrorSnackBar: false),
      );

      return <String, int?>{
        'coins': response.data['coins'],
        'next_poll_in': response.data['next_poll_in']
      };
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }

  Future moreOptions({required int activityId}) async {
    final finalData = {'activity_id': activityId};
    try {
      final response = await dio.post(
        '/polls/options',
        data: finalData,
        options: CustomDioOptions(showErrorSnackBar: true),
      );

      final int setNo = response.data['set_no'] as int;
      final List<QuestionOption> results = (response.data['options'] as List)
          .map((e) => QuestionOption.fromJson(e))
          .toList();

      return QuestionMoreOptions(setNo: setNo, options: results);
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }

  // Future<UserRelations> findOtherUser({required int id}) async {
  //   try {
  //     final response =
  //         await dio.post('/relations/user', data: {'friend_id': id});

  //     if (response.statusCode == 200) {
  //       final userData = response.data['user'] as Map<String, dynamic>;
  //       final statusData = response.data['status'] as String?;

  //       final user = User.fromJson(userData);
  //       final status = RelationsStatusEnum.fromString(statusData);

  //       return UserRelations(user: user, status: status);
  //     } else {
  //       throw Exception('Unexpected status code: ${response.statusCode}');
  //     }
  //   } catch (e, s) {
  //     handleError(e, stackTrace: s, showSnackBar: true);
  //     rethrow;
  //   }
  // }
}
