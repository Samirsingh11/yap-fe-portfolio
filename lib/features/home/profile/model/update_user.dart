import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/sign_up/enum/gender.dart';

part 'update_user.freezed.dart';
part 'update_user.g.dart';

@freezed
class UpdateUser with _$UpdateUser {
  const UpdateUser._();

  factory UpdateUser(
      {String? first_name,
      String? last_name,
      int? gender,
      bool? topYaps,
      String? snapchat,
      GradeStatus? grade_status,
      int? insti_id,
      String? profile_pic}) = _UpdateUser;

  factory UpdateUser.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserFromJson(json);
}
