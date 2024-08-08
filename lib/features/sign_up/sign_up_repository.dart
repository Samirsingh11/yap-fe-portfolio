import 'dart:convert';
import 'dart:io' show File;

import 'package:dio/dio.dart';
import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/services/s3_upload_handler.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

class SignUpRepository with BaseRepository {
  SignUpRepository._internal();

  /// Singleton instance of [SignUpRepository].
  static SignUpRepository get instance => _instance;

  static final _instance = SignUpRepository._internal();

  Future<void> sendOtp({
    required OtpType type,
    required String phoneNumber,
  }) async {
    await dio.post(
      '/auth/req_otp',
      data: {
        'type': type.name,
        'phone_number': int.parse(phoneNumber),
      },
      options: CustomDioOptions(showErrorSnackBar: true),
    );
  }

  Future<User> verifyOtp({
    required String phoneNumber,
    required String otp,
    required OtpType type,
    Map<String, dynamic>? meta,
  }) async {
    final Map data = {
      'verification_data': {
        'type': type.name,
        'phone_number': int.parse(phoneNumber),
        'otp': otp,
        'meta': meta
      },
    };

    if (type == OtpType.SIGNUP) {
      data['user_signup_obj'] = meta;
    }

    String baseUrl;
    final options = CustomDioOptions(showErrorSnackBar: true);

    baseUrl = '/auth/verification';

    try {
      final res = await dio.post(baseUrl, data: data, options: options);
      return User.fromJson(res.data['user']);
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }

  Future<void> updateOtherDetails({
    required String firstName,
    String? lastName,
    required Gender gender,
    File? profilePic,
  }) async {
    String? imageUrl;

    if (profilePic != null) {
      // imageUrl = await S3UploadHandler.instance.uploadFile(profilePic);
    }

    await dio.post(
      '/user/details/update',
      data: {
        'first_name': firstName,
        if (lastName != null) 'last_mame': lastName,
        'gender': gender.apiString,
        if (profilePic != null) 'profile_pic': imageUrl,
      },
    );
  }
}
