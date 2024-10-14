import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/view/inbox_activity_list.dart';
import 'package:yap/features/home/inbox/view/inbox_notification_list.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_loader.dart';

class InboxScreen extends StatefulWidget {
  static final GlobalKey<_InboxScreenState> globalKey =
      GlobalKey<_InboxScreenState>();
  InboxScreen({Key? key}) : super(key: globalKey);

  static const id = 'InboxScreen';

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen>
    with AutomaticKeepAliveClientMixin<InboxScreen> {
  Map<int, InboxQuestion> inboxDataCache = {};

  bool onInbox = true;

  late final PageController pageController;
  int _currentPage = Globals.inboxInitPage ?? 0;
  int _oldPage = Globals.inboxInitPage ?? 0;

  final CenteredTabBarGetter _centeredTabBarKey = CenteredTabBar.globalKey;

  @override
  void initState() {
    super.initState();

    pageController = PageController();
    pageController.addListener(_pageListener);

    BlocCache.getBloc<InboxActivityBloc>()
        .add(const InboxActivityInitialize(onlyIfInitialState: true));

    BlocCache.getBloc<InboxNotificationBloc>()
        .add(const InboxNotificationInitialize(onlyIfInitialState: true));
  }

  void _pageListener() {
    final newPage = pageController.page?.round() ?? 0;
    if (_currentPage == 0 && pageController.offset < -40.w ||
        _currentPage == 1 && pageController.offset > 480.w) {
      _centeredTabBarKey.currentState?.goToPage(
          pageController.offset < 0 ? 0 : 2,
          duration: const Duration(milliseconds: 50));
    }

    if (newPage != _currentPage) {
      setState(() {
        _oldPage = _currentPage;
        _currentPage = newPage;
        onInbox = _currentPage == 0;
      });
      _handlePageChange();
    }
  }

  void changePage(int pageIndex) {
    if (pageIndex != _currentPage && (pageIndex == 0 || pageIndex == 1)) {
      pageController.animateToPage(
        pageIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handlePageChange() {
    RouteObserverService.instance.currentRoute =
        'homeScreen1${pageController.page?.round()}';
    BlocCache.getBloc<DataEventsBloc>().add(DataEventsEventSendEvent(
        currentPageKey: 'homeScreen1${pageController.page?.round()}',
        eventOriginatedAt: getUtcCurrTime()));

    const list = [
      'add friend page landed',
      'inbox page landed',
      'polls page landed',
      'profile page landed',
      'settings page landed'
    ];

    final page = onInbox ? list[1] : 'activity page landed';
    Globals.mixpannel?.track(page);

    if (_currentPage == 0 && pageController.page! < 0) {
      _centeredTabBarKey.currentState
          ?.goToPage(_centeredTabBarKey.currentState!.selectedIdx - 1);
    } else if (_currentPage == 1 && pageController.page! > 1) {
      _centeredTabBarKey.currentState
          ?.goToPage(_centeredTabBarKey.currentState!.selectedIdx + 1);
    }
  }

  @override
  void dispose() {
    pageController.removeListener(_pageListener);
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabs(context),
          SizedBox(height: 20.h),
          Expanded(
            child: PageView(
              controller: pageController,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _buildActivityTab(),
                _buildNotificationTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          _buildTab(context, 'you',
              selected: _currentPage == 0,
              onTap: () => pageController.animateToPage(0,
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut)),
          SizedBox(width: 8.w),
          _buildTab(context, 'friends',
              selected: _currentPage == 1,
              onTap: () => pageController.animateToPage(1,
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut)),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String text, {
    bool selected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w)
            .copyWith(top: 6.h, bottom: 8.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(500.r),
          color: selected
              ? context.tokens.surfacePrimaryInvertedColor
              : context.tokens.surfaceSecondaryColor,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              text,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected
                    ? context.tokens.contentPrimaryInvertedColor
                    : context.tokens.contentTertiaryColor,
              ),
            ),
            BlocBuilder<RedDotInboxBloc, RedDotInboxState>(
                builder: (context, state) {
              final isInbox = text == 'you';
              if (state is RedDotInboxStateLoaded &&
                  (isInbox ? state.data.inbox > 0 : state.data.activity > 0)) {
                final count = isInbox ? state.data.inbox : state.data.activity;
                final countStr = count > 9 ? '9+' : count.toString();

                return Padding(
                  padding: EdgeInsets.only(top: 3.h, left: 4.w),
                  child: Container(
                    width: 17.w,
                    height: 15.h,
                    decoration: ShapeDecoration(
                      color: selected
                          ? Colors.white
                          : context.tokens.surfaceTertiaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(200),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        countStr,
                        style: context.textTheme.labelXSmall?.copyWith(
                          color: selected
                              ? context.tokens.contentPrimaryColor
                              : context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                  ),
                );
              }
              return SizedBox.shrink();
            })
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTab() {
    return BlocBuilder<InboxActivityBloc, InboxActivityState>(
      builder: (context, state) {
        if (state is InboxActivityFailure) {
          return const EmptyStateScreen(
            title: 'uh oh! looks like something broke',
            subtitle: 'try again shortly',
            type: 'error',
            refPageId: 'inboxYouScreen',
          );
        }

        if (state is! InboxActivityLoaded) {
          return const CustomLoader();
        }

        if (state.activities.data.isEmpty) {
          return EmptyStateScreen(
            title: 'no activity',
            subtitle: 'start yapping to get it flowing',
            type: 'empty',
            refPageId: 'inboxYouScreen',
            onRefresh: () {
              BlocCache.getBloc<InboxActivityBloc>()
                  .add(const InboxActivityInitialize());
            },
          );
        }

        return InboxActivityList(
          inboxDataCache: inboxDataCache,
        );
      },
    );
  }

  Widget _buildNotificationTab() {
    return BlocBuilder<InboxNotificationBloc, InboxNotificationState>(
      builder: (context, state) {
        if (state is InboxNotificationFailure) {
          return EmptyStateScreen(
            title: 'uh oh! looks like something broke',
            subtitle: 'try again shortly',
            type: 'error',
            refPageId: 'inboxFriendsScreen',
            onRefresh: () {
              BlocCache.getBloc<InboxNotificationBloc>()
                  .add(const InboxNotificationInitialize());
            },
          );
        }

        if (state is! InboxNotificationLoaded) {
          return const CustomLoader();
        }

        if (state.notifications.data.isEmpty) {
          return EmptyStateScreen(
            title: 'no activity',
            subtitle: 'start yapping to get it flowing',
            type: 'empty',
            refPageId: 'inboxFriendsScreen',
            onRefresh: () {
              BlocCache.getBloc<InboxNotificationBloc>()
                  .add(const InboxNotificationInitialize());
            },
          );
        }

        return const InboxNotificationList();
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
