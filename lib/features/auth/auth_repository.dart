import 'package:dio/dio.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/services/token_storage.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

class AuthRepository with BaseRepository {
  const AuthRepository._();

  static const instance = AuthRepository._();

  // Future<User?> getUser() async {
  //   await Future.delayed(const Duration(seconds: 2));
  //   return const User(id: 1);
  // }

  Future<User?> getUser() async {
    if (TokensStorage.accessToken == null) return null;

    try {
      final res = await dio.get('/user');

      return User.fromJson(res.data);
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 403) {
        await TokensStorage.deleteTokens();
        return null;
      } else {
        rethrow;
      }
    }
  }

  Future deleteAccount() async {
    await dio.get('/user/delete_acc');
  }

  Future deactivateAccount() async {
    await dio.get('/user/deactivate_acc');
  }

  Future<void> updateFcmToken({
    String? fcmToken,
  }) async {
    try {
      await dio.post('fcm_handler', data: {'token': fcmToken});
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
    }
  }

  Future<void> updateCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
  }

  Future<void> reportUser(int reportId, String reason) async {
    await Future.delayed(const Duration(seconds: 2));
  }
}
