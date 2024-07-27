import 'dart:convert';
import 'dart:io' show File;

import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/user_relations.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/services/s3_upload_handler.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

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

  Future<UserRelations> findOtherUser({required int id}) async {
    try {
      final response =
          await dio.post('/relations/user', data: {'friend_id': id});

      final userData = response.data['user'] as Map<String, dynamic>;
      final statusData = response.data['status'] as String?;

      final user = User.fromJson(userData);
      final status = RelationsStatusEnum.fromString(statusData);

      return UserRelations(user: user, status: status);
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      rethrow;
    }
  }
}
