import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/onboarding/onboarding_repository.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/firebase_options.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/local_storage.dart';
import 'package:yap/theme/app_theme.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/utils/route_generator.dart';
import 'package:yap/widgets/bottom_sheet/bloc/bottom_sheet_bloc.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]),
    HiveStorage.initialize(),
    LocalStorage.initialize(),
  ]);

  Bloc.observer = CustomBlocObserver();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const _MainApp());
}

class _MainApp extends StatefulWidget {
  const _MainApp();

  @override
  State<_MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<_MainApp> {
  @override
  void initState() {
    CustomCachedNetworkImage.initializeLogLevel();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: FGBGNotifier(
        onEvent: (event) {
          Globals.isAppInForeground = event == FGBGType.foreground;
          log<_MainApp>(msg: 'App is now in ${event.name}!');
        },
        child: MultiBlocProvider(
            providers: [
              BlocProvider<BottomSheetBloc>(
                create: (_) => BottomSheetBloc(),
              ),
              BlocProvider(
                create: (_) => AuthBloc(AuthRepository.instance),
              ),
              BlocProvider(
                create: (_) => OnboardingBloc(),
              ),
              BlocProvider(
                create: (_) => RelationsBloc(),
              ),
              BlocProvider(
                create: (_) => UsersBloc(),
              ),
              BlocProvider(
                create: (_) => OtherUserMapBloc(),
              ),
              BlocProvider(
                create: (_) => OtherUserBloc(FriendsRepository.instance),
              ),
              BlocProvider(
                create: (_) => HomeScreenBloc(),
              ),
              BlocProvider(
                create: (_) => InventoryBloc(ProductRepository.instance),
              )
            ],
            child: ScreenUtilInit(
              designSize: const Size(360, 800),
              minTextAdapt: true,
              splitScreenMode: true,
              // fontSizeResolver: (fontSize, instance) {
              //   final scaleWidth = instance.scaleWidth.clamp(1, 1.3);
              //   return (fontSize * scaleWidth).round().toDouble();
              // },
              builder: (context, _) => MaterialApp(
                debugShowCheckedModeBanner: false,
                initialRoute: RouteGenerator.initialRoute,
                onGenerateRoute: RouteGenerator.onGenerateRoute,
                themeMode: ThemeMode.light,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                navigatorKey: Globals.navigatorKey,
                scaffoldMessengerKey: Globals.scaffoldMessengerKey,
              ),
            )),
      ),
    );
  }
}
