import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/utils/base_repository.dart';

class SignUpRepository with BaseRepository {
  SignUpRepository._internal();

  /// Singleton instance of [SignUpRepository].
  static SignUpRepository get instance => _instance;

  static final _instance = SignUpRepository._internal();

  Future<void> sendOtp({
    required String type,
    required String phoneNumber,
  }) async {
    return await Future.delayed(Duration(seconds: 2));

    await dio.post(
      '/verification/send_otp',
      data: {
        'type': type,
        'phone_number': phoneNumber,
      },
      options: CustomDioOptions(showErrorSnackBar: true),
    );
  }

  Future<User> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String type,
    Map? meta,
  }) async {
    await Future.delayed(Duration(seconds: 2));
    return User(id: 1);

    final data = {
      'verification_data': {
        'phone_number': phoneNumber,
        'otp': otp,
      },
      'user_signup_obj': meta,
    };

    String baseUrl;
    final options = CustomDioOptions(showErrorSnackBar: true);

    if (type == 'EDIT_PROFILE') {
      baseUrl = '/phone-number-records';
    } else {
      baseUrl = '/verification/verify';
    }

    final res = await dio.post(baseUrl, data: data, options: options);

    return User.fromJson(res.data['user']);
  }
}
