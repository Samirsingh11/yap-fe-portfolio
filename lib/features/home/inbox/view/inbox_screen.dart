import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/view/inbox_activity_list.dart';
import 'package:yap/features/home/inbox/view/inbox_notification_list.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_loader.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen>
    with AutomaticKeepAliveClientMixin<InboxScreen>, TickerProviderStateMixin {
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

    BlocProvider.of<InboxActivityBloc>(
      context,
      listen: false,
    ).add(const InboxActivityInitialize(onlyIfInitialState: true));

    BlocProvider.of<InboxNotificationBloc>(
      context,
      listen: false,
    ).add(const InboxNotificationInitialize(onlyIfInitialState: true));
  }

  void _tabListener() {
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
      padding: const EdgeInsets.symmetric(vertical: 20),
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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            labelPadding: const EdgeInsets.only(left: 0, right: 8),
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
          const SizedBox(height: 20),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                BlocBuilder<InboxActivityBloc, InboxActivityState>(
                  builder: (context, state) {
                    if (state is InboxActivityFailure) {
                      return const Center(child: Text('Failure'));
                    }

                    if (state is! InboxActivityLoaded) {
                      return const CustomLoader();
                    }

                    return const InboxActivityList();
                  },
                ),
                BlocBuilder<InboxNotificationBloc, InboxNotificationState>(
                  builder: (context, state) {
                    if (state is InboxNotificationFailure) {
                      return const Center(child: Text('Failure'));
                    }

                    if (state is! InboxNotificationLoaded) {
                      return const CustomLoader();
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
        padding: const EdgeInsets.symmetric(horizontal: 16)
            .copyWith(top: 6, bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(500),
          color: selected
              ? context.tokens.surfacePrimaryInvertedColor
              : context.tokens.surfaceSecondaryColor,
        ),
        child: Text(
          text,
          style: context.textTheme.labelLarge?.copyWith(
            color: selected
                ? context.tokens.contentPrimaryInvertedColor
                : context.tokens.contentTertiaryColor,
          ),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
