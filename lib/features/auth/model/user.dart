import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/enum/grade_status.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    int? age,
    GradeStatus? gradeStatus,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
