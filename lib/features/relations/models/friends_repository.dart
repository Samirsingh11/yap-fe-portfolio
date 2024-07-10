import 'dart:convert';
import 'dart:io' show File;

import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/services/s3_upload_handler.dart';
import 'package:yap/utils/base_repository.dart';

class FriendsRepository with BaseRepository {
  FriendsRepository._internal();

  /// Singleton instance of [FriendsRepository].
  static FriendsRepository get instance => _instance;

  static final _instance = FriendsRepository._internal();

  Future<RelationsStatusEnum> relationHandler(
      int id, RelationActionTypeEnum status) async {
    final response = await dio
        .post('/relations', data: {'friend_id': id, 'action': status.value});

    return RelationsStatusEnum.fromString(
        (response.data as Map<String, dynamic>)['relation']);
  }

  Future<void> sendBunchRequest({required List<int> ids}) async {
    await dio.post('/relations/add_friends', data: {'ids': ids});
  }
}
