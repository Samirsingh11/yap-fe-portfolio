import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/onboarding/view/enter_age_screen.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';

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

    authBloc.add(const AuthInitialize());
    await authBloc.stream.firstWhere((e) => e is! AuthLoading);
    final authState = authBloc.state;

    if (!mounted) return;

    if (authState is AuthSuccess) {
      if (authState.user != null) {
        final user = authState.user!;

        // checking user access
        if (user.age == null) {
          Navigator.pushReplacementNamed(context, EnterAgeScreen.id);
        } else if (user.gradeStatus == null) {
          // TODO: set age

          Navigator.pushReplacementNamed(context, EnterGradeScreen.id);
        } else {
          Navigator.pushReplacementNamed(context, HomeScreen.id);
        }
      } else {
        Navigator.pushReplacementNamed(context, AuthScreen.id);
      }
    } else {
      // TODO: handle failure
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
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF427DFF),
                Color(0xFF2F1EF3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
