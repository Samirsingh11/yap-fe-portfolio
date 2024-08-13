import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/sign_up/enum/gender.dart';

part 'inbox_notification.freezed.dart';
part 'inbox_notification.g.dart';

enum InboxNotificationType {
  activity,
  notif;
}

@Freezed(unionKey: 'type')
class InboxNotification with _$InboxNotification {
  const InboxNotification._();

  const factory InboxNotification.activity({
    required int id,
    final Map<String, dynamic>? mainTextSettings,
    final List<Map<String, dynamic>>? notifTitle,
    required String? title,
    required String? subTitle,
    required String? hintText,
    @JsonKey(fromJson: Gender.fromJson) Gender? hintTextGender,
    required List<int> userIds,
    required List<String> names,
    @JsonKey(name: 'seen') @Default(false) bool seen,
    required String creationDatetime,
    @Default([]) List<String> profilePics,
    @Default([]) List<String> initials,
    String? defaultIconName,
  }) = InboxActivityNotification;

  const factory InboxNotification.notif({
    required int id,
    final Map<String, dynamic>? mainTextSettings,
    final List<Map<String, dynamic>>? notifTitle,
    required String? title,
    required String? subTitle,
    required String? hintText,
    @JsonKey(fromJson: Gender.fromJson) Gender? hintTextGender,
    required List<int> userIds,
    required List<String> names,
    @JsonKey(name: 'seen') @Default(false) bool seen,
    required String creationDatetime,
    @Default([]) List<String> profilePics,
    @Default([]) List<String> initials,
    @Default('assets/icons/school.svg') String defaultIconName,
  }) = InboxNotifNotification;

  InboxNotificationType get type => this is InboxActivityNotification
      ? InboxNotificationType.activity
      : InboxNotificationType.notif;

  factory InboxNotification.fromJson(Map<String, dynamic> json) =>
      _$InboxNotificationFromJson(json);
}
