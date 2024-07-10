import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/paginated_model.dart';

class OnboardingSuggestionRepository with BaseRepository {
  OnboardingSuggestionRepository._internal();

  /// Singleton instance of [OnboardingSuggestionRepository].
  static OnboardingSuggestionRepository get instance => _instance;

  static final _instance = OnboardingSuggestionRepository._internal();

  Future<Map<String, OnBoardingUserResponse>?> updateContacts() async {
    final res = await dio.post(
      '/contacts',
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    if (res.data) {
      return (res.data as Map<String, dynamic>).map(
        (key, value) {
          final data = value['result'] == null
              ? <SuggestedUser>[]
              : (value['result'] as List)
                  .map((e) => SuggestedUser.fromJson(e))
                  .toList()
                  .cast<SuggestedUser>();

          return MapEntry(
            key,
            OnBoardingUserResponse(results: data),
          );
        },
      );
    }
    return null;
  }
}
