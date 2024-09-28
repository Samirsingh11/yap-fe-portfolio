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
import 'package:yap/widgets/custom_loader.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen>
    with AutomaticKeepAliveClientMixin<InboxScreen>, TickerProviderStateMixin {
  Map<int, InboxQuestion> inboxDataCache = {};

  bool onInbox = true;

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_tabListener);

    BlocCache.getBloc<InboxActivityBloc>()
        .add(const InboxActivityInitialize(onlyIfInitialState: true));

    BlocCache.getBloc<InboxNotificationBloc>()
        .add(const InboxNotificationInitialize(onlyIfInitialState: true));
  }

  void _tabListener() {
    onInbox = !onInbox;
    final idx = onInbox ? 0 : 1;
    RouteObserverService.instance.currentRoute = 'homeScreen1${idx}';
    BlocCache.getBloc<DataEventsBloc>().add(DataEventsEventSendEvent(
        currentPageKey: 'homeScreen1${idx}',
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
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.removeListener(_tabListener);
    _tabController.dispose();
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
          TabBar(
            controller: _tabController,
            tabAlignment: TabAlignment.start,
            isScrollable: true,
            dividerHeight: 0,
            indicator: const BoxDecoration(),
            splashFactory: NoSplash.splashFactory,
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            labelPadding: EdgeInsets.only(left: 0.w, right: 8.w),
            tabs: [
              buildTab(
                context,
                'you',
                selected: _tabController.index == 0,
                onTap: () => _tabController.index = 0,
              ),
              buildTab(
                context,
                'friends',
                selected: _tabController.index == 1,
                onTap: () => _tabController.index = 1,
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                BlocBuilder<InboxActivityBloc, InboxActivityState>(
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
                ),
                BlocBuilder<InboxNotificationBloc, InboxNotificationState>(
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTab(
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
              final isInbox = text == 'you' ? true : false;
              if (state is RedDotInboxStateLoaded &&
                  (isInbox ? state.data.inbox > 0 : state.data.activity > 0)) {
                final count = isInbox ? state.data.inbox : state.data.activity;
                final cointStr = count > 9 ? '9+' : count.toString();

                return Padding(
                    padding: EdgeInsets.only(top: 3.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 4.h,
                        ),
                        Container(
                          width: 17.w,
                          height: 15.h,
                          // padding: const EdgeInsets.symmetric(
                          //     horizontal: 3, vertical: 8),
                          clipBehavior: Clip.antiAlias,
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
                            cointStr,
                            style: context.textTheme.labelXSmall?.copyWith(
                                color: selected
                                    ? context.tokens.contentPrimaryColor
                                    : context.tokens.contentTertiaryColor),
                          )),
                        )
                      ],
                    ));
              }
              return SizedBox.shrink();
            })
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
