import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/auth/enum/question_flow.dart';
import 'package:yap/features/onboarding/model/phase_of_life.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required int id,
    int? age,
    int? gender,
    GradeStatus? gradeStatus,
    @JsonKey(
      readValue: _phoneNumberReadValue,
      fromJson: _phoneNumberFromJson,
    )
    PhoneNumber? phoneNumber,
    String? firstName,
    String? lastName,
    bool? isDemoAcc,
    bool? hideTopyaps,
    bool? forAppReview,
    bool? fromWaitlist,
    int? firstNameChangeCount,
    int? gradeChangeCount,
    int? instiChangeCount,
    int? inviteCount,
    int? shareCount,
    int? shareCountInbox,
    int? shareCountYaps,
    int? genderChangeCount,
    @Default(UserFlow.normalFlow) UserFlow userFlows,
    int? lastNameChangeCount,
    int? gradientNum,
    String? profilePic,
    int? freeSendYapDirectlyCount,
    @JsonKey(name: 'curr_pol') PhaseOfLife? phaseOfLife,
    @Default(0) @JsonKey(name: 'num_of_friends') int friendCount,
    @Default(0) @JsonKey(name: 'num_of_yaps') int yapCount,
    String? instaId,
    String? snapId,
    String? defaultInviteLink,
    @JsonKey(name: 'has_not_seen_onboarding_screen')
    @Default(true)
    bool hasNotSeenOnboardingScreen,
  }) = _User;

  const User._();

  String get name => '${firstName ?? ''} ${lastName ?? ''}';

  bool? get isCollege => phaseOfLife?.gradeStatus == null
      ? null
      : [
          GradeStatus.year1,
          GradeStatus.year2,
          GradeStatus.year3,
          GradeStatus.year4,
          GradeStatus.others
        ].contains(phaseOfLife!.gradeStatus)
          ? true
          : false;

  int getTotalInviteCount(int coinsCount, double sendYapDirectlyPrice) {
    return (freeSendYapDirectlyCount ?? 0) +
        ((coinsCount / sendYapDirectlyPrice).floor());
  }

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

Object? _phoneNumberReadValue(Map json, _) => json;
PhoneNumber? _phoneNumberFromJson(Map<String, dynamic> json) {
  if (json['phone_number'] == null) {
    return null;
  }
  return PhoneNumber.fromJson(json['phone_number']);
}

class PhoneNumber {
  PhoneNumber({
    required this.id,
    required this.number,
  });

  final int id;
  final String number;

  factory PhoneNumber.fromJson(Map<String, dynamic> json) => PhoneNumber(
        id: json['id'],
        number: json['number']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'number': number};
}
