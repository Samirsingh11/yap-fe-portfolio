import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/view/inbox_screen.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/questions/view/questions_screen.dart';
import 'package:yap/features/home/settings/view/settings_screen.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/widgets/centered_tab_bar.dart';

typedef HomeScreenKeyGetter = GlobalKey<_HomeScreenState>;

class HomeScreen extends StatefulWidget {
  static const id = 'HomeScreen';
  final int? selectedIndex;

  const HomeScreen({super.key, this.selectedIndex});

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
  int _selectedIndex = 2;
  bool _questionAttempted = true;

  int? lastPageProcessed;

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  void onSwitch(int index) async {
    setState(() {
      _selectedIndex = index;
    });
    BlocCache.getBloc<HomeScreenBloc>()
        .add(HomeScreenNewPageEvent(pageId: index));

    RouteObserverService.instance.currentRoute = 'homeScreen${index}';
    BlocCache.getBloc<DataEventsBloc>().add(DataEventsEventSendEvent(
        currentPageKey: 'homeScreen${index}',
        eventOriginatedAt: getUtcCurrTime()));

    await mixPannelHandler(index);
  }

  mixPannelHandler(index) async {
    if (lastPageProcessed == index) {
      return;
    }
    lastPageProcessed = index;
    final shopBlocState = BlocCache.getBloc<RedDotInboxBloc>().state;
    final inboxActivityRedDot = (shopBlocState is RedDotInboxStateLoaded)
        ? shopBlocState.data.hasData
        : false;
    final addFriendsScreenRedDot = (shopBlocState is RedDotInboxStateLoaded)
        ? shopBlocState.data.addFriendScreenRedDot
        : false;

    const list = [
      'add friend page landed',
      'inbox page landed',
      'polls page landed',
      'profile page landed',
      'settings page landed'
    ];

    try {
      final currChild = list[index];

      if (currChild == 'profile') {
        final authState = BlocCache.getBloc<AuthBloc>().state;
        Globals.mixpannel?.track('profile page landed', properties: {
          'own_profile': true,
          'profile_id':
              (authState is AuthAuthenticated) ? authState.user.id : null,
        });
      } else {
        Globals.mixpannel?.track('$currChild page landed', properties: {
          'inbox_red_dot': inboxActivityRedDot,
          'add_friend_red_dot': addFriendsScreenRedDot
        });
      }
    } catch (_) {}
  }

  SystemUiOverlayStyle _getStatusBarStyle() {
    return SystemUiOverlayStyle(
      statusBarBrightness:
          _selectedIndex == 2 ? Brightness.dark : Brightness.light,
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          _selectedIndex == 2 ? Brightness.light : Brightness.dark,
      systemNavigationBarIconBrightness:
          _selectedIndex == 2 ? Brightness.dark : Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    );
  }

  void notificationButtomSheet(BuildContext context) async {
    final context = Globals.getContext();
    final hasNotificationAccess = await Permission.notification.isGranted;
    if (context != null &&
        !hasNotificationAccess &&
        Constants.notificationPermissionDeniedBannerShow) {
      String suffix = '';
      final authBlocState = BlocCache.getBloc<AuthBloc>().state;
      if (authBlocState is AuthAuthenticated) {
        suffix = authBlocState.user.id.toString();
      }
      final canShow = HiveStorage.read<int>('notification_pop_up_$suffix');

      if (canShow != null &&
          DateTime.fromMillisecondsSinceEpoch(canShow)
                  .difference(getUtcCurrTime())
                  .inMilliseconds <
              Constants.notificationPopupDuration) {
        return;
      }

      if (Globals.notificationButomSheetOn == false) {
        Globals.notificationButomSheetOn == true;
        showNotificationButtomSheet(Globals.getContext() ?? context);
        HiveStorage.write(
            'notification_pop_up', getUtcCurrTime().millisecondsSinceEpoch);
      }
    }
  }

  void updateButtomSheet(BuildContext context) {
    final context = Globals.getContext();

    if (context != null &&
        BlocCache.getBloc<AuthBloc>().state is AuthAuthenticated &&
        Constants.showUpdatePopup) {
      ShowUpdateButtomSheet(context);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.selectedIndex != null) {
      setState(() {
        _selectedIndex = widget.selectedIndex!;
      });
    }
    BlocCache.getBloc<ProductDetailsBloc>().add(ProductDetailsEventInit());
    BlocCache.getBloc<InventoryBloc>().add(InventoryEventInit());
    _selectedIndex =
        (BlocCache.getBloc<HomeScreenBloc>().state as HomeScreenLoadedState)
                .pageIdx ??
            2;
    BlocProvider.of<RedDotInboxBloc>(context).add(RedDotInboxEventIntialise());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      notificationButtomSheet(context);
      updateButtomSheet(context);
    });

    mixPannelHandler(_selectedIndex);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<HomeScreenBloc, HomeScreenState>(
          listener: (context, state) {
            if (state is HomeScreenLoadedState) {
              setState(() {
                _selectedIndex = state.pageIdx ?? _selectedIndex;
                _questionAttempted = state.questionsAttempted ?? false;
              });
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthNotAuthenticated) {
              Navigator.pushReplacementNamed(context, AuthScreen.id);
              BlocCache.getBloc<HomeScreenBloc>()
                  .add(HomeScreenNewPageEvent(pageId: 2));
            } else if (state is AuthAuthenticated) {
              Constants.AuthUserId = state.user.id;
            }
          },
        )
      ],
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          systemOverlayStyle: _getStatusBarStyle(),
        ),
        extendBodyBehindAppBar: true,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return CenteredTabBar(
              defaultSelectedIndex: _selectedIndex,
              onSwitch: onSwitch,
              children: [
                CenteredTabBarChild(
                  title: 'add+',
                  builder: (_) => AddFriendScreen(),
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
                      BlocProvider<ProfileRecommendationsBloc>.value(
                        value: BlocCache.getBloc<ProfileRecommendationsBloc>(),
                      ),
                    ],
                    child: ProfileScreen(
                      userId: ((BlocCache.getBloc<AuthBloc>().state)
                              as AuthAuthenticated)
                          .user
                          .id,
                    ),
                  ),
                ),
                CenteredTabBarChild(
                  title: 'settings',
                  builder: (_) => const SettingsScreen(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
