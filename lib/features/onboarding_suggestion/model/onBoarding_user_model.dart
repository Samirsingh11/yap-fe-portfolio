import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/utils/paginated_model.dart';

part 'onBoarding_user_model.freezed.dart';
part 'onBoarding_user_model.g.dart';

@freezed
class OnBoardingUserResponse with _$OnBoardingUserResponse {
  const OnBoardingUserResponse._();

  factory OnBoardingUserResponse({
    required List<SuggestedUser> results,
  }) = _OnBoardingUserResponse;

  factory OnBoardingUserResponse.fromJson(Map<String, dynamic> json) =>
      _$OnBoardingUserResponseFromJson(json);
}
