import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/local_storage.dart';
import 'package:yap/theme/app_theme.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/utils/route_generator.dart';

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
  runApp(const _MainApp());
}

class _MainApp extends StatelessWidget {
  const _MainApp();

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
            BlocProvider(
              create: (_) => AuthBloc(AuthRepository.instance),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            initialRoute: RouteGenerator.initialRoute,
            onGenerateRoute: RouteGenerator.onGenerateRoute,
            themeMode: ThemeMode.light,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            navigatorKey: Globals.navigatorKey,
            scaffoldMessengerKey: Globals.scaffoldMessengerKey,
          ),
        ),
      ),
    );
  }
}
