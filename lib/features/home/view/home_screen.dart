import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/view/inbox_screen.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/questions/view/questions_screen.dart';
import 'package:yap/features/home/settings/view/settings_screen.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/widgets/centered_tab_bar.dart';

typedef HomeScreenKeyGetter = GlobalKey<_HomeScreenState>;

class HomeScreen extends StatefulWidget {
  static const id = 'HomeScreen';

  const HomeScreen({super.key});

  static HomeScreenKeyGetter? _screenKey;

  static HomeScreenKeyGetter updateScreenKey() {
    _screenKey = GlobalKey<_HomeScreenState>();
    return _screenKey!;
  }

  static HomeScreenKeyGetter get currentScreenKey =>
      _screenKey ??= GlobalKey<_HomeScreenState>();

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  int? _selectedIndex;
  bool? _questionAttempted = true;

  void onSwitch(int index) {
    BlocProvider.of<HomeScreenBloc>(context)
        .add(HomeScreenNewPageEvent(pageId: index));
  }

  @override
  void initState() {
    _selectedIndex = (BlocProvider.of<HomeScreenBloc>(context).state
                as HomeScreenLoadedState)
            .pageIdx ??
        2;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeScreenBloc, HomeScreenState>(
        listener: (context, state) {
          if (state is HomeScreenLoadedState) {
            setState(() {
              _selectedIndex = state.pageIdx;
              _questionAttempted = state.questionsAttempted;
            });
          }
        },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 0,
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarBrightness:
                  _selectedIndex == 2 ? Brightness.dark : Brightness.light,
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  _selectedIndex == 2 ? Brightness.light : Brightness.dark,
              systemNavigationBarIconBrightness:
                  _selectedIndex == 2 ? Brightness.dark : Brightness.light,
              systemNavigationBarDividerColor: Colors.transparent,
            ),
          ),
          extendBodyBehindAppBar: true,
          body: CenteredTabBar(
            defaultSelectedIndex: _selectedIndex,
            onSwitch: onSwitch,
            children: [
              CenteredTabBarChild(
                title: 'add+',
                builder: (_) => const AddFriendScreen(),
              ),
              CenteredTabBarChild(
                title: 'inbox',
                builder: (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(
                      value: BlocCache.getBloc<InboxActivityBloc>(),
                    ),
                    BlocProvider.value(
                      value: BlocCache.getBloc<InboxNotificationBloc>(),
                    ),
                  ],
                  child: const InboxScreen(),
                ),
              ),
              CenteredTabBarChild(
                title: 'yap',
                backgroundColor:
                    _questionAttempted == true ? null : Colors.blue,
                titleSelectedColor: _questionAttempted == true
                    ? context.tokens.contentPrimaryColor
                    : context.tokens.staticWhite,
                titleUnselectedColor: _questionAttempted == true
                    ? context.tokens.contentPrimaryColor.withOpacity(0.5)
                    : context.tokens.staticWhite.withOpacity(0.5),
                builderCoversFullScreen: true,
                builder: (_) => BlocProvider.value(
                  value: BlocCache.getBloc<QuestionsBloc>(),
                  child: const QuestionsScreen(),
                ),
              ),
              CenteredTabBarChild(
                  title: 'profile',
                  builder: (_) => MultiBlocProvider(
                        providers: [
                          BlocProvider<OtherUserBloc>.value(
                            value: BlocCache.getBloc<OtherUserBloc>(),
                          ),
                          BlocProvider<AllDripsBloc>.value(
                            value: BlocCache.getBloc<AllDripsBloc>(),
                          ),
                          BlocProvider<ProfileRecommendationsBloc>.value(
                            value:
                                BlocCache.getBloc<ProfileRecommendationsBloc>(),
                          ),
                          BlocProvider<ProductDetailsBloc>.value(
                            value: BlocCache.getBloc<ProductDetailsBloc>(),
                          ),
                        ],
                        child: ProfileScreen(
                            userId: ((BlocProvider.of<AuthBloc>(context).state)
                                    as AuthAuthenticated)
                                .user
                                .id),
                      )),
              CenteredTabBarChild(
                title: 'settings',
                builder: (_) => const SettingsScreen(),
              ),
            ],
          ),
        ));
  }
}
