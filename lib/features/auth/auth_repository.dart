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
    } catch (e, s) {
      handleError(e, stackTrace: s);
    }
  }

  Future deleteAccount(int? reason) async {
    await dio.get('/user/delete_acc',
        queryParameters: {'reason': reason.toString()});
  }

  Future deactivateAccount(int? reason) async {
    await dio.get('/user/deactivate_acc',
        queryParameters: {'reason': reason.toString()});
  }

  Future<void> updateFcmToken({
    String? fcmToken,
  }) async {
    try {
      if (fcmToken != null) {
        await dio.post('/fcm_handler', data: {'token': fcmToken});
      }
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
    }
  }

  Future<Map<String, dynamic>> getConstants() async {
    try {
      final data = await dio.get(
        '/os/configs',
      );

      return data.data;
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }

  Future<void> updateEvent(
      {required String currentPage,
      required DateTime eventTIme,
      dynamic meta}) async {
    try {
      await dio.post('/os/events', data: {
        'datetime': eventTIme.toIso8601String(),
        'current_page': currentPage,
        'meta': meta,
      });
    } catch (e, s) {
      handleError(e, stackTrace: s);
    }
  }

  Future<void> updateCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      await dio.post('/user/loc', data: {'lat': latitude, 'long': longitude});
    } catch (e, s) {
      handleError(e, stackTrace: s);
    }
  }

  Future<void> reportUser(int reportId, String reason) async {
    try {
      await dio.post('/report', data: {'id': reportId, 'reason': reason});
    } catch (e, s) {
      handleError(e, stackTrace: s);
    }
  }
}
