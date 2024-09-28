import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/features/home/inbox/widgets/inbox_notification_tile.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/home/yap_scroll_controllers.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_loader.dart';

class InboxNotificationList extends StatefulWidget {
  const InboxNotificationList({super.key});

  @override
  State<InboxNotificationList> createState() => _InboxNotificationListState();
}

class _InboxNotificationListState extends State<InboxNotificationList> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool _loadMoreError = false;

  @override
  void initState() {
    super.initState();
    _registerListener();
  }

  void _registerListener() {
    final scrollController = YapScrollControllers.inboxNotifications.controller;

    scrollController.addListener(() {
      final pos = scrollController.position;

      if (pos.userScrollDirection == ScrollDirection.reverse &&
          pos.pixels > pos.maxScrollExtent &&
          _loadMoreError) {
        setState(() => _loadMoreError = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: BlocListener<InboxNotificationBloc, InboxNotificationState>(
        listener: (context, state) {
          if (state is InboxNotificationFailure ||
              state is InboxNotificationLoaded && state.isFromLoadMoreError) {
            if (!_loadMoreError) {
              Future.delayed(
                const Duration(milliseconds: 100),
                () => setState(() => _loadMoreError = true),
              );
            }
          }
        },
        child: BlocBuilder<InboxNotificationBloc, InboxNotificationState>(
          builder: (context, state) {
            final response = (state as InboxNotificationLoaded).notifications;
            return CustomScrollView(
              controller: YapScrollControllers.inboxNotifications.controller,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () async {
                    final bloc = BlocCache.getBloc<InboxNotificationBloc>();
                    bloc.add(const InboxNotificationInitialize());
                  },
                  builder: (_, __, ___, ____, _____) => const CustomLoader(),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index.isOdd) {
                        return SizedBox(height: 12.h);
                      }

                      index ~/= 2;

                      if (response.hasMore && index == response.length) {
                        final times = (response.length / response.itemsPerPage)
                            .floor()
                            .toString();
                        Globals.mixpannel?.track('loading more activity',
                            properties: {'times': times});
                        BlocCache.getBloc<InboxNotificationBloc>()
                            .add(InboxNotificationLoadMore(response));

                        return const CustomLoader();
                      }

                      return buildNotificationTile(context, response[index]);
                    },
                    childCount: response.length * 2 -
                        1 +
                        (response.hasMore && !state.isFromLoadMoreError
                            ? 2
                            : 0),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget buildNotificationTile(
    BuildContext context,
    InboxNotification inbox,
  ) {
    return switch (inbox.type) {
      InboxNotificationType.activity => InboxActivityNotificationTile(
          notification: inbox as InboxActivityNotification,
        ),
      InboxNotificationType.notif => InboxNotifNotificationTile(
          notification: inbox as InboxNotifNotification,
          onTap: () {
            if (inbox.seen) return;

            BlocCache.getBloc<InboxNotificationBloc>()
                .add(InboxNotificationMarkRead(inbox.id));

            HomeScreen.currentScreenKey.currentState?.onSwitch(0);
          },
        ),
    };
  }
}
