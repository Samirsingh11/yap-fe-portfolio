import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/enter_age_screen.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';
import 'package:yap/features/onboarding/view/grant_contacts_permission_screen.dart';
import 'package:yap/features/onboarding/view/grant_location_permission_screen.dart';
import 'package:yap/features/onboarding/view/pick_institution_screen.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/features/sign_up/view/add_gender_screen.dart';
import 'package:yap/features/sign_up/view/add_name_screen.dart';
import 'package:yap/features/sign_up/view/add_profile_pic.dart';
import 'package:yap/features/sign_up/view/sign_up_phone_number_screen.dart';
import 'package:yap/features/sign_up/view/sign_up_verify_otp_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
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
          builder: (_) => const SplashScreen(),
        );
      case AuthScreen.id:
        return routeBuilder(
          builder: (_) => const AuthScreen(),
        );
      case EnterAgeScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<OnboardingBloc>(),
            child: const EnterAgeScreen(),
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
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<OnboardingBloc>(),
            child: EnterGradeScreen(
              latitude: args['latitude'],
              longitude: args['longitude'],
            ),
          ),
        );
      case PickInstitutionScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<OnboardingBloc>(),
            child: PickInstitutionScreen(
              latitude: args['latitude'],
              longitude: args['longitude'],
              gradeStatus: args['gradeStatus'],
            ),
          ),
        );
      case GrantContactsPermissionScreen.id:
        return routeBuilder(
          builder: (_) => GrantContactsPermissionScreen(
            onPermissionGrant: args['onPermissionGrant'],
          ),
        );
      case SignUpPhoneNumberScreen.id:
        return routeBuilder(
          builder: (_) => const SignUpPhoneNumberScreen(),
        );
      case SignUpVerifyOtpScreen.id:
        return routeBuilder(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value: BlocCache.getBloc<OnboardingBloc>(),
              ),
              BlocProvider.value(
                value: BlocCache.getBloc<SignUpBloc>(),
              ),
            ],
            child: SignUpVerifyOtpScreen(
              phoneNumber: args['phoneNumber'],
            ),
          ),
        );
      case HomeScreen.id:
        return routeBuilder(
          builder: (_) => HomeScreen(
            key: HomeScreen.updateScreenKey(),
          ),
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
      case ProfileScreen.id:
        return routeBuilder(
          builder: (_) => BlocProvider.value(
            value: BlocCache.getBloc<SignUpBloc>(),
            child: const ProfileScreen(),
          ),
        );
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
