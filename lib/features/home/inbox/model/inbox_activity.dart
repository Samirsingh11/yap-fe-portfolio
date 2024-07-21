import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/sign_up/enum/gender.dart';

part 'inbox_activity.freezed.dart';
part 'inbox_activity.g.dart';

@freezed
class InboxActivity with _$InboxActivity {
  const InboxActivity._();

  factory InboxActivity({
    required int id,
    @JsonKey(fromJson: Gender.fromJson) required Gender gender,
    required String creationDatetime,
    required String title,
    @Default(false) bool seen,
  }) = _InboxActivity;

  factory InboxActivity.fromJson(Map<String, dynamic> json) =>
      _$InboxActivityFromJson(json);
}
