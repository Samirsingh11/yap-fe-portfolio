import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/enter_age_screen.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';
import 'package:yap/features/onboarding/view/grant_location_permission_screen.dart';
import 'package:yap/features/onboarding/view/pick_institution_screen.dart';
import 'package:yap/features/sign_up/view/add_gender_screen.dart';
import 'package:yap/features/sign_up/view/add_name_screen.dart';
import 'package:yap/features/sign_up/view/add_profile_pic.dart';
import 'package:yap/features/sign_up/view/sign_up_phone_number_screen.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/token_storage.dart';

class SplashScreen extends StatefulWidget {
  static const id = 'SplashScreen';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  Future<void> _initState() async {
    final authBloc = BlocProvider.of<AuthBloc>(context);
    final onBoardingBloc = BlocProvider.of<OnboardingBloc>(context);

    TokensStorage.initializeTokens();
    onBoardingBloc.add(OnboardingInitialize());
    await onBoardingBloc.stream.firstWhere((e) => e is! OnBoardingDataLoading);
    final onBoardingBlocState = onBoardingBloc.state;

    if (!mounted) return;

    if ((onBoardingBlocState is OnboardingLoaded) &&
        onBoardingBlocState.data.isNotEmpty) {
      Navigator.pushReplacementNamed(context, AuthScreen.id);
      Navigator.pushNamed(context, EnterAgeScreen.id);
      return;
    }

    authBloc.add(const AuthInitialize());
    await authBloc.stream.firstWhere((e) => e is! AuthLoading);
    final authState = authBloc.state;

    if (!mounted) return;

    if (authState is AuthAuthenticated) {
      final user = authState.user;
      // make it in without await
      ContactsService.computeDifferenceAndUpdate(
          currentUserId: user.id,
          currentUserPhoneNumber: user.phoneNumber!.number,
          forceUpdateOverride: user.hasNotSeenOnboardingScreen);
      BlocProvider.of<InventoryBloc>(context).add(InventoryEventInit());
      if (user.firstName == null ||
          user.gender == null ||
          (user.profilePic == null && user.hasNotSeenOnboardingScreen)) {
        Navigator.pushReplacementNamed(context, AddNameScreen.id);
        return;
      } else {
        Navigator.pushReplacementNamed(context, HomeScreen.id);
        return;
      }
    } else if (authState is AuthNotAuthenticated) {
      Navigator.pushReplacementNamed(context, AuthScreen.id);
      return;
    } else if (authState is AuthFailure) {
      // handle failure
    }
  }

  @override
  void initState() {
    super.initState();
    _initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarBrightness: Brightness.dark,
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: Color(0xFF2F1EF3),
            systemNavigationBarIconBrightness: Brightness.dark,
            systemNavigationBarDividerColor: Colors.transparent,
          ),
        ),
        extendBodyBehindAppBar: true,
        body: Container(
          // decoration: const BoxDecoration(
          //   gradient: LinearGradient(
          //     begin: Alignment.topCenter,
          //     end: Alignment.bottomCenter,
          //     colors: [
          //       Color(0xFF427DFF),
          //       Color(0xFF2F1EF3),
          //     ],
          //   ),
          // ),
          child: Center(
            child: Image.asset(
              'assets/images/dick_mobile.png',
              height: 160.h,
              width: 127.83.w,
            ),
          ),
        ),
      ),
    );
  }
}
