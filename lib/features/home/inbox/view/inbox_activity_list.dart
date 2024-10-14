import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/widgets/inbox_activity_tile.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/yap_scroll_controllers.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/loading_overlay.dart';

// ignore: must_be_immutable
class InboxActivityList extends StatefulWidget {
  final Map<int, InboxQuestion> inboxDataCache;

  const InboxActivityList({super.key, required this.inboxDataCache});

  @override
  State<InboxActivityList> createState() => _InboxActivityListState();
}

class _InboxActivityListState extends State<InboxActivityList> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool _isDetailPageLoading = false;

  void _toggleLoadingState(bool value) {
    setState(() {
      _isDetailPageLoading = value;
    });
  }

  bool _loadMoreError = false;

  @override
  void initState() {
    super.initState();
    _registerListener();
  }

  void _registerListener() {
    final scrollController = YapScrollControllers.inboxActivities.controller;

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
    return BlocListener<InboxActivityBloc, InboxActivityState>(
      listener: (context, state) {
        if (state is InboxActivityFailure ||
            state is InboxActivityLoaded && state.isFromLoadMoreError) {
          if (!_loadMoreError) {
            Future.delayed(
              const Duration(milliseconds: 100),
              () => setState(() => _loadMoreError = true),
            );
          }
        }
      },
      child: BlocBuilder<InboxActivityBloc, InboxActivityState>(
        builder: (context, state) {
          final response = (state as InboxActivityLoaded).activities;

          return LoadingOverlay(
              isLoading: _isDetailPageLoading,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: YapScrollControllers.inboxActivities.controller,
                  slivers: [
                    CupertinoSliverRefreshControl(
                      onRefresh: () async {
                        final bloc = BlocCache.getBloc<InboxActivityBloc>();
                        bloc.add(const InboxActivityInitialize());

                        await bloc.stream
                            .firstWhere((ele) => ele is! InboxActivityInitial);
                      },
                      builder: (_, __, ___, ____, _____) => const CustomLoader(
                        visible: true,
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index.isOdd) {
                            return SizedBox(height: 12.h);
                          }

                          index ~/= 2;

                          if (response.hasMore && index == response.length) {
                            final times =
                                (response.length / response.itemsPerPage)
                                    .floor()
                                    .toString();
                            Globals.mixpannel?.track('loading more inbox',
                                properties: {'times': times});
                            BlocCache.getBloc<InboxActivityBloc>()
                                .add(InboxActivityLoadMore(response));

                            return const CustomLoader();
                          }

                          return InboxActivityTile(
                            activity: response[index],
                            onClick: _toggleLoadingState,
                            inboxDataCache: widget.inboxDataCache,
                          );
                        },
                        childCount: response.length * 2 -
                            1 +
                            (response.hasMore && !state.isFromLoadMoreError
                                ? 2
                                : 0),
                      ),
                    ),
                  ],
                ),
              ));
        },
      ),
    );
  }
}
