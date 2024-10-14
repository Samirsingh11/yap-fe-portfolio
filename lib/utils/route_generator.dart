import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/add/view/detailed_add_friends_screen.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/inbox/widgets/inbox_you_question.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/invite/widgets/invite_screen_final.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/profile/view/edit_profile_screen.dart';
import 'package:yap/features/home/profile/widgets/detailed_suggested_user.dart';
import 'package:yap/features/home/profile/widgets/friends_list_page.dart';
import 'package:yap/features/home/profile/widgets/subscription_product_page.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/view/questions_screen.dart';
import 'package:yap/features/home/questions/widget/coins_earned_page.dart';
import 'package:yap/features/home/settings/view/manage_account_screen.dart';
import 'package:yap/features/home/settings/view/settings_screen.dart';
import 'package:yap/features/home/settings/widgets/blocked_users.dart';
import 'package:yap/features/home/settings/widgets/transaction_users.dart';
import 'package:yap/features/home/shop/view/send_yap_screen.dart';
import 'package:yap/features/home/shop/view/send_yap_user_screen.dart';
import 'package:yap/features/home/shop/view/shop_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/home/waitlist/view/waitlist_view.dart';

import 'package:yap/features/onboarding/view/enter_age_screen.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';
import 'package:yap/features/onboarding/view/grant_contacts_permission_screen.dart';
import 'package:yap/features/onboarding/view/grant_location_permission_screen.dart';
import 'package:yap/features/onboarding/view/pick_institution_screen.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/onboarding_suggestion/views/onboarding_suggestions_screen.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/features/sign_up/view/add_gender_screen.dart';
import 'package:yap/features/sign_up/view/add_name_screen.dart';
import 'package:yap/features/sign_up/view/add_profile_pic.dart';
import 'package:yap/features/sign_up/view/sign_up_phone_number_screen.dart';
import 'package:yap/features/sign_up/view/sign_up_verify_otp_screen.dart';
import 'package:yap/features/splash/view/maintenance_screen.dart';
import 'package:yap/features/splash/view/permission_settings_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/features/test/test_screen.dart';
import 'package:yap/utils/bloc_cache.dart';

class _CustomRouteBuilder extends MaterialPageRoute {
  final Duration? transitionDurationOverride;

  _CustomRouteBuilder({
    required super.builder,
    super.settings,
    this.transitionDurationOverride,
  });

  @override
  Curve get barrierCurve => Curves.easeInOutCubic;

  @override
  Duration get transitionDuration =>
      transitionDurationOverride ?? const Duration(milliseconds: 500);
}

class RouteGenerator {
  static const initialRoute = SplashScreen.id;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    MaterialPageRoute routeBuilder({
      required Widget Function(BuildContext) builder,
      Duration? transitionDurationOverride,
    }) =>
        _CustomRouteBuilder(
          builder: builder,
          settings: settings,
          transitionDurationOverride: transitionDurationOverride,
        );

    final args = settings.arguments as dynamic;

    switch (settings.name) {
      case SplashScreen.id:
        return routeBuilder(
          builder: (_) => SplashScreen(
            isSignupReload: args != null ? args['isSignupReload'] : null,
            doNotLoadOnboarding:
                args != null ? args['doNotLoadOnboarding'] : null,
            toLoadIntermidiateData:
                args != null ? args['toLoadIntermidiateData'] : null,
            hardLogout: args != null ? args['hardLogout'] : null,
            callback: args != null ? args['callback'] : null,
          ),
        );
      case OnboardingFriendsSuggestion.id:
        // return routeBuilder(
        //   builder: (_) => const OnboardingFriendsSuggestion(),
        //              providers: [
        //       BlocProvider.value(
        //         value: BlocCache.getBloc<SignUpBloc>(),
        //       ),
        //     ],
        // );
        return routeBuilder(
            builder: (_) => BlocProvider.value(
                  value: BlocCache.getBloc<OnboardingSuggestionsBloc>(),
                  child: const OnboardingFriendsSuggestion(),
                ));
      case AuthScreen.id:
        return routeBuilder(
          builder: (_) => const AuthScreen(),
        );
      case TestScreen.id:
        return routeBuilder(
          builder: (_) => const TestScreen(),
        );

      case InboxQuestionView.id:
        return routeBuilder(
          builder: (_) => InboxQuestionView(
            data: args['data'],
            bgColor: args['bgColor'],
            inboxDataCache: args['inboxDataCache'],
          ),
        );
      case EmptyStateScreen.id:
        return routeBuilder(
          builder: (_) => EmptyStateScreen(
            title: args['title'],
            subtitle: args['subtitle'],
            refPageId: args['refPageId'],
            type: args['type'],
          ),
        );
      case QuestionsScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<QuestionsBloc>(),
            child: const QuestionsScreen(),
          ),
        );

      case PermissionSettingsScreen.id:
        return routeBuilder(
          builder: (_) => PermissionSettingsScreen(
            funcToExec: args['funcToExec'],
            locationStrict: args['locationStrict'],
          ),
        );

      case EnterAgeScreen.id:
        return routeBuilder(
          builder: (_) => EnterAgeScreen(
            fromInit: args['fromInit'],
          ),
        );
      case GrantLocationPermissionScreen.id:
        return routeBuilder(
          builder: (_) => GrantLocationPermissionScreen(
            canPop: args['canPop'] ?? true,
            onPermissionGrant: args['onPermissionGrant'],
          ),
        );
      case EnterGradeScreen.id:
        return routeBuilder(
          builder: (_) => EnterGradeScreen(
            latitude: args['latitude'],
            longitude: args['longitude'],
            fromEditScreen: args['fromEditScreen'],
            onChange: args['onChange'],
            fromInit: args['fromInit'],
          ),
        );
      case PickInstitutionScreen.id:
        return routeBuilder(
          builder: (_) => PickInstitutionScreen(
            latitude: args['latitude'],
            longitude: args['longitude'],
            gradeStatus: args['gradeStatus'],
            inCollege: args['inCollege'],
            fromEditScreen: args['fromEditScreen'],
            onChange: args['onChange'],
            fromInit: args['fromInit'],
          ),
        );
      case GrantContactsPermissionScreen.id:
        return routeBuilder(
            builder: (_) => BlocProvider.value(
                  value: BlocCache.getBloc<OnboardingSuggestionsBloc>(),
                  child: GrantContactsPermissionScreen(
                    onPermissionGrant: args['onPermissionGrant'],
                    instiName: args['instiName'],
                  ),
                ));
      case SignUpPhoneNumberScreen.id:
        return routeBuilder(
          builder: (_) => SignUpPhoneNumberScreen(
            type: args['type'],
            concent: args['concent'],
          ),
        );
      case MaintenanceScreen.id:
        return routeBuilder(builder: (_) => const MaintenanceScreen());
      case AddFriendScreen.id:
        return routeBuilder(builder: (_) => AddFriendScreen());
      case DetailedAddFriendsScreen.id:
        return routeBuilder(
            builder: (_) => DetailedAddFriendsScreen(
                response: args['response'], pageTitle: args['pageTitle']));
      case SignUpVerifyOtpScreen.id:
        return routeBuilder(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value: BlocCache.getBloc<SignUpBloc>(),
              ),
              BlocProvider.value(
                value: BlocCache.getBloc<OnboardingSuggestionsBloc>(),
              ),
            ],
            child: SignUpVerifyOtpScreen(
              phoneNumber: args['phoneNumber'],
              type: args['type'],
              concent: args['concent'],
            ),
          ),
        );
      case HomeScreen.id:
        return routeBuilder(
          builder: (_) => HomeScreen(
              key: HomeScreen.updateScreenKey(),
              selectedIndex: args != null ? args['selectedIndex'] : null),
        );
      case AddNameScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<SignUpBloc>(),
            child: const AddNameScreen(),
          ),
        );
      case AddGenderScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<SignUpBloc>(),
            child: const AddGenderScreen(),
          ),
        );
      case AddProfilePic.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<SignUpBloc>(),
            child: const AddProfilePic(),
          ),
        );
      case DetailedSuggestedUser.id:
        return routeBuilder(
            builder: (_) => DetailedSuggestedUser(
                  bloc: args['bloc'],
                  pageTitle: args['pageTitle'],
                  userId: args['userId'],
                ));
      case ProfileScreen.id:
        return routeBuilder(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider<ProfileRecommendationsBloc>(
                create: (context) => ProfileRecommendationsBloc(
                    ProfileSuggestionRepository.instance),
              )
            ],
            child: ProfileScreen(
              userId: args['userId'],
            ),
          ),
        );
      case ManageAccountScreen.id:
        return routeBuilder(
          builder: (_) => const ManageAccountScreen(),
        );
      case ShopScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<QuestionsBloc>(),
            child: ShopScreen(
              products: args['products'],
            ),
          ),
        );
      case SendYapScreen.id:
        return routeBuilder(
          builder: (_) => SendYapScreen(
            furtherScreensData: args['furtherScreensData'],
            type: args['type'],
            item: args['item'],
          ),
        );
      case SendYapUserScreen.id:
        return routeBuilder(
          builder: (_) => SendYapUserScreen(
            productType: args['productType'],
            questionId: args['questionId'],
            furtherScreensData: args['furtherScreensData'],
            product: args['product'],
            activityId: args['activityId'],
            funcToExec: args['funcToExec'],
            fromPage: args['fromPage'],
            prompt: args['prompt'],
          ),
        );

      case CoinsEarnedPage.id:
        return routeBuilder(
            builder: (_) => CoinsEarnedPage(coins: args['coins']));
      case InviteScreenFinal.id:
        return routeBuilder(
            builder: (_) => InviteScreenFinal(
                  alreadyInvited: args['alreadyInvited'],
                  inviteScreenDataPage: args['inviteScreenDataPage'],
                  functionOnSumbit: args['functionOnSumbit'],
                  finalBtnStr: args['finalBtnStr'],
                  showBtn: args['showBtn'],
                ));
      case EditProfileScreen.id:
        return routeBuilder(
          builder: (_) => EditProfileScreen(
            user: args['user'],
            refreshFunc: args['refreshFunc'],
          ),
        );
      case InviteScreen.id:
        return routeBuilder(
          builder: (_) => InviteScreen(
            fromScreenId: args['fromScreenId'],
            functionOnSumbit: args['functionOnSumbit'],
          ),
        );
      case WaitlistScreen.id:
        return routeBuilder(
          builder: (_) => const WaitlistScreen(),
        );

      case SettingsScreen.id:
        return routeBuilder(
          builder: (_) => const SettingsScreen(),
        );
      case BlockedUsersListView.id:
        return routeBuilder(
          builder: (_) => const BlockedUsersListView(),
        );
      case TransactionHistory.id:
        return routeBuilder(
          builder: (_) => const TransactionHistory(),
        );
      case FriendsListProfilePage.id:
        return routeBuilder(
            builder: (_) => FriendsListProfilePage(userId: args['userId']));
      case PremiumProductDetailPage.id:
        return routeBuilder(
            builder: (_) => PremiumProductDetailPage(
                  requiredHere: args['requiredHere'],
                  product: args['product'],
                  func: args['func'],
                ));
      default:
        return routeBuilder(
          builder: (context) => Scaffold(
            body: Center(
              child: Text(
                'ROUTE\n\n${settings.name}\n\nNOT FOUND',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
        );
    }
  }
}
