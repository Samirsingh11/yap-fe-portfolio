import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/profile/bloc/other_user_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/view/constants/profile_screen_constant.dart';
import 'package:yap/features/home/profile/view/edit_profile_screen.dart';
import 'package:yap/features/home/profile/widgets/suggested_user_tile.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/utils/generate_name.dart'; // Adjust the path if needed
import 'package:share_plus/share_plus.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.userId});

  static const id = 'ProfileScreen';
  final int userId;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin<ProfileScreen> {
  User? user;

  bool _isLoading = true;
  bool _isFailed = true;
  bool _isSelfUser = true;

  String? _reportReason;
  int? _reportReasonId;

  void _init() {
    _isSelfUser = (widget.userId ==
        (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated)
            .user
            .id);

    if (_isSelfUser) {
      user =
          (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated).user;

      setState(() {
        user = user;
        _isSelfUser = _isSelfUser;
        _isLoading = false;
        _isFailed = false;
      });
    } else {
      final Map<int, User> usersMap =
          (BlocProvider.of<OtherUserMapBloc>(context).state
                  as OtherUserMapLoadedState)
              .userMap;
      if (usersMap[widget.userId] == null) {
        BlocProvider.of<OtherUserBloc>(context)
            .add(OtherUserInitializeEvent(userId: widget.userId));
      } else {
        setState(() {
          _isLoading = false;
          _isFailed = false;
          user = usersMap[widget.userId];
          _isSelfUser = false;
        });
      }
    }
  }

  void reportUser(int reportId) async {
    await AuthRepository.instance.reportUser(reportId, _reportReason ?? '');
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
    super.initState();
  }

  // @override
  // void dispose() {
  //   debouncer.dispose();
  //   _scrollController.dispose();
  //   _searchController.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocListener<OtherUserBloc, OtherUserState>(
        listener: (context, state) {
          if (state is OtherUserStateLoaded) {
            final oldRelation =
                BlocProvider.of<RelationsBloc>(context).state as RelationLoaded;
            setState(() {
              user = state.user.user;
              _isLoading = false;
              _isFailed = false;
            });
            BlocProvider.of<RelationsBloc>(context).add(
                RelationUpdateOnlyStatus(
                    id: state.user.user.id,
                    status: oldRelation.data[state.user.user.id] ??
                        RelationsStatusEnum.none));
          } else if (state is OtherUserStateLoading) {
            _isLoading = true;
            _isFailed = false;
          } else if (state is OtherUserStateFailed) {
            _isLoading = false;
            _isFailed = true;
          } else if (state is OtherUserStateInitial) {
            _isLoading = true;
            _isFailed = false;
          }
        },
        child: _isFailed
            ? CustomLoader()
            : _isLoading
                ? CustomLoader()
                : Scaffold(
                    appBar: _isSelfUser
                        ? null
                        : AppBar(
                            toolbarHeight: 52.h,
                            leading: IconButton(
                              icon: const Icon(Icons.arrow_back),
                              iconSize: 24.h,
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            ),
                            actions: [
                              IconButton(
                                icon: const Icon(Icons.more_vert),
                                iconSize: 24.h,
                                onPressed: () {
                                  CustomBottomSheet.show(
                                    context: context,
                                    builder: (context) {
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                                horizontal: 20.w)
                                            .copyWith(bottom: 30.h),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              height: 8.h,
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.of(context).pop();
                                                buildReport(context, user!);
                                              },
                                              child: Row(children: [
                                                Image.asset(
                                                  'assets/images/flag.png',
                                                  width: 20.w,
                                                  height: 20.h,
                                                ),
                                                SizedBox(
                                                  width: 12.w,
                                                ),
                                                Text('report user',
                                                    style: context.textTheme
                                                        .paragraphLarge
                                                        ?.copyWith(
                                                            color: context
                                                                .tokens
                                                                .contentPrimaryColor)),
                                              ]),
                                            ),
                                            SizedBox(
                                              height: 8.h,
                                            ),
                                            const Divider(),
                                            SizedBox(
                                              height: 8.h,
                                            ),
                                            BlocBuilder<RelationsBloc,
                                                    RelationsState>(
                                                builder: (context, state) {
                                              if (state is RelationLoaded) {
                                                if (state.data[user!.id] ==
                                                    RelationsStatusEnum
                                                        .hasBlocked) {
                                                  return GestureDetector(
                                                      onTap: () {
                                                        BlocProvider.of<
                                                                    RelationsBloc>(
                                                                context)
                                                            .add(RelationUpdateEvent(
                                                                id: user!.id,
                                                                action:
                                                                    RelationActionTypeEnum
                                                                        .unblock,
                                                                newStatus:
                                                                    RelationsStatusEnum
                                                                        .none));

                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      child: Row(children: [
                                                        Image.asset(
                                                          'assets/images/cancel.png',
                                                          width: 20.w,
                                                          height: 20.h,
                                                          color: context.tokens
                                                              .contentPrimaryColor,
                                                        ),
                                                        SizedBox(
                                                          width: 12.w,
                                                        ),
                                                        Text('unblock user',
                                                            style: context
                                                                .textTheme
                                                                .paragraphLarge
                                                                ?.copyWith(
                                                                    color: context
                                                                        .tokens
                                                                        .contentPrimaryColor)),
                                                      ]));
                                                }
                                                return GestureDetector(
                                                    onTap: () {
                                                      BlocProvider.of<
                                                                  RelationsBloc>(
                                                              context)
                                                          .add(RelationUpdateEvent(
                                                              id: user!.id,
                                                              action:
                                                                  RelationActionTypeEnum
                                                                      .block,
                                                              newStatus:
                                                                  RelationsStatusEnum
                                                                      .hasBlocked));

                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    child: Row(children: [
                                                      Image.asset(
                                                        'assets/images/cancel.png',
                                                        width: 20.w,
                                                        height: 20.h,
                                                      ),
                                                      SizedBox(
                                                        width: 12.w,
                                                      ),
                                                      Text('block user',
                                                          style: context
                                                              .textTheme
                                                              .paragraphLarge
                                                              ?.copyWith(
                                                                  color: const Color(
                                                                      0xFFDC2626))),
                                                    ]));
                                              }
                                              return Scaffold();
                                            })
                                          ],
                                        ),
                                      );
                                    },
                                    backgroundColor: Colors.white,
                                    showCrossButton: false,
                                    showSheetGlobalLoader: false,
                                    wrapWithBottomSheet: true,
                                    isScrollControlled: false,
                                    enableDrag: false,
                                    isDismissible: true,
                                  );
                                },
                              ),
                            ],
                          ),
                    body: CustomScrollView(
                      slivers: [
                        CupertinoSliverRefreshControl(
                          onRefresh: () async {
                            _init();
                          },
                          builder: (context,
                              refreshState,
                              pulledExtent,
                              refreshTriggerPullDistance,
                              refreshIndicatorExtent) {
                            return const Center(
                              child: CustomLoader(),
                            );
                          },
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          sliver: _isLoading
                              ? SliverToBoxAdapter(child: const CustomLoader())
                              : SliverList(
                                  delegate: SliverChildListDelegate([
                                    buildProfile(context, user!),
                                    // buildSuggestedUsers(),
                                    // buildProductDetails(context),
                                    buildDrips(context),
                                  ]),
                                ),
                        ),
                      ],
                    )));
  }

  Widget buildProfile(BuildContext context, User user) {
    Widget buildHeader(BuildContext context, User user) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20)
            .copyWith(top: 12, bottom: 8),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: CustomCachedNetworkImage(
                url: null,
                name: NameGenerator.formatEditUpdate(
                    user.firstName!, user.lastName),
                isCircle: true,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  NameGenerator.formatEditUpdate(
                      user.firstName!, user.lastName),
                  style: context.textTheme.headlineSmall?.copyWith(
                    letterSpacing: 0,
                    color: context.tokens.contentPrimaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(120),
                      ),
                      child: Text(
                        'friends | ${user.friendCount}',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(120),
                      ),
                      child: Text(
                        'DRIPs | ${user.yapCount}',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget buildBody(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: CustomSvgIcon(
                    'assets/icons/education-college.svg',
                    height: 16,
                    width: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${user.phaseOfLife!.institution!.name}, ${user.phaseOfLife!.institution!.address}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentTertiaryColor,
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: CustomSvgIcon(
                    'assets/icons/grade.svg',
                    height: 16,
                    width: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  user.phaseOfLife!.gradeStatus!.displayName,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                )
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (user.instaId != null) ...[
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: CustomSvgIcon(
                      'assets/icons/instagram.svg',
                      height: 16,
                      width: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    user.instaId!,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentTagColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (user.snapId != null) ...[
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: CustomSvgIcon(
                      'assets/icons/snapchat.svg',
                      height: 16,
                      width: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    user.snapId!,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentTagColor,
                    ),
                  )
                ]
              ],
            )
          ],
        ),
      );
    }

    Widget buildFooter(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
                child: GradientButton.compactAndRounded(
              text: 'invite friends',
              prefixIcon: const CustomSvgIcon(
                'assets/icons/invite.svg',
                height: 14,
                width: 14,
              ),
              onTap: () {
                BlocProvider.of<HomeScreenBloc>(context)
                    .add(HomeScreenNewPageEvent(pageId: 2));
              },
            )),
            const SizedBox(width: 8),
            // Expanded(
            //   child: GradientButton.compactAndRounded(
            //     text: 'edit profile',
            //     prefixIcon: const CustomSvgIcon(
            //       'assets/icons/edit-user.svg',
            //       height: 16,
            //       width: 16,
            //     ),
            //     onTap: () {
            //       Navigator.pushNamed(context, EditProfileScreen.id,
            //           arguments: {'user': user});
            //     },
            //     applyGradient: false,
            //   ),
            // ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () async {
                await Share.share(
                  'Hey, check out my yap profile!',
                  sharePositionOrigin: Rect.fromLTWH(0, 0, 1.sw, 0.4.sh),
                );
              },
              style: IconButton.styleFrom(
                backgroundColor: context.tokens.surfaceSecondaryColor,
              ),
              icon: const CustomSvgIcon('assets/icons/share-2.svg'),
            ),
          ],
        ),
      );
    }

    Widget buildOtherUserFooter(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: FriendsButton(
                coverFullSpace: true,
                id: user.id,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GradientButton.compactAndRounded(
                text: 'share profile',
                prefixIcon: const CustomSvgIcon(
                  'assets/icons/share-01.svg',
                  height: 16,
                  width: 16,
                ),
                edgeInsets:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                size: const Size(double.infinity, 36),
                onTap: () async {
                  await Share.share(
                    'Hey, check out this yap profile!',
                    sharePositionOrigin: Rect.fromLTWH(0, 0, 1.sw, 0.4.sh),
                  );
                },
                applyGradient: false,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        buildHeader(context, user),
        buildBody(context),
        _isSelfUser ? buildFooter(context) : buildOtherUserFooter(context)
      ],
    );
  }

  Widget buildSuggestedUsers() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const SizedBox(width: 20),
            for (int i = 0; i < 5; i++) ...{
              const SuggestedUserTile(),
              const SizedBox(width: 12),
            },
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget buildProductDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20).copyWith(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.tokens.borderPrimary),
            ),
            child: Row(
              children: [
                GradientButton.icon(
                  icon: const Padding(
                    padding: EdgeInsets.all(9.0),
                    child: CustomSvgIcon(
                      'assets/icons/star-1.svg',
                      height: 16,
                      width: 16,
                    ),
                  ),
                  onTap: () {},
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'reveal',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '10 left',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.tokens.contentTertiaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.tokens.borderPrimary),
            ),
            child: Row(
              children: [
                GradientButton.icon(
                  icon: const SizedBox(
                    height: 30,
                    width: 30.16,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 7,
                          left: -7,
                          child: CustomSvgIcon(
                            'assets/icons/unlock_dm.svg',
                            height: 30,
                            width: 30.16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  onTap: () {},
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'unlock DMs',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '10 left',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.tokens.contentTertiaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Padding buildDrips(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTabController(
            length: 1,
            child: Column(
              children: [
                TabBar(
                  labelPadding: const EdgeInsets.only(left: 20),
                  tabAlignment: TabAlignment.start,
                  isScrollable: true,
                  dividerColor: context.tokens.surfaceSecondaryColor,
                  labelStyle: context.textTheme.labelLarge?.copyWith(
                    color: context.tokens.contentPrimaryColor,
                  ),
                  indicatorColor: context.tokens.contentPrimaryColor,
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  tabs: const [Tab(text: 'top YAPs')],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.tokens.surfaceSecondaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '🧭',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.tokens.contentPrimaryColor,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'always wanted to be friends with them',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  buildReport(BuildContext context, User user) {
    CustomBottomSheet.show(
      context: context,
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'report ${user.firstName}?',
                  style: context.textTheme.labelLarge
                      ?.copyWith(color: context.tokens.contentPrimaryColor),
                ),
                SizedBox(height: 12.h),
                Text(
                  'your report is anonymous & the Yap moderation team will be immediately notified',
                  textAlign: TextAlign.center,
                  style: context.textTheme.paragraphMedium
                      ?.copyWith(color: context.tokens.contentTertiaryColor),
                ),
                SizedBox(height: 20.h),
                ...reportDict.entries
                    .map((entry) => Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).pop();
                                reportFinalBuilder(context, user, entry.key);
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                child: Text(
                                  entry.value,
                                  style: context.textTheme.paragraphLarge
                                      ?.copyWith(
                                    color: context.tokens.contentPrimaryColor,
                                  ),
                                ),
                              ),
                            ),
                            if (entry.key != reportDict.length) Divider(),
                          ],
                        ))
                    .toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  reportFinalBuilder(BuildContext context, User user, int reportId) {
    CustomBottomSheet.show(
        context: context,
        builder: (context) {
          return Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 0.w).copyWith(bottom: 30.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          'report ${user.firstName}?',
                          style: context.textTheme.labelLarge?.copyWith(
                              color: context.tokens.contentPrimaryColor),
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        Text(
                          'please share as much information as possible.',
                          style: context.textTheme.paragraphMedium?.copyWith(
                              color: context.tokens.contentTertiaryColor),
                        ),
                      ]),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
                  child: reportTextField(context, (v) {
                    setState(() {
                      _reportReason = v;
                    });
                  }),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
                  child: Column(
                    children: [
                      GradientButton.compactAndRounded(
                          text: 'submit',
                          edgeInsets: EdgeInsets.symmetric(horizontal: 20.w)
                              .copyWith(bottom: 8.h, top: 6.h),
                          size: Size(320.w, 48.h),
                          defRadius: 8,
                          onTap: () {
                            reportUser(reportId);
                            Navigator.of(context).pop();
                          }),
                      SizedBox(
                        height: 8.h,
                      ),
                      GradientButton.compactAndRounded(
                          text: 'cancel',
                          textColor: context.tokens.contentPrimaryColor,
                          applyGradient: false,
                          edgeInsets: EdgeInsets.symmetric(horizontal: 20.w)
                              .copyWith(bottom: 8.h, top: 6.h),
                          size: Size(320.w, 48.h),
                          defRadius: 8,
                          onTap: () {
                            Navigator.of(context).pop();
                          })
                    ],
                  ),
                )
              ],
            ),
          );
        });
  }

  Widget reportTextField(BuildContext context, onChanged) {
    return TextFormField(
      onChanged: onChanged,
      textAlign: TextAlign.start,
      autofocus: true,
      maxLines: 4,
      maxLength: 220,
      style: TextStyle(
        letterSpacing: 0,
        fontSize: 14.sp,
        color: context.tokens.contentPrimaryColor,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: 'Report reason',
        hintStyle:
            context.textTheme.labelMedium?.copyWith(color: Color(0xFFACACAC)),
        filled: true,
        fillColor: Color(0xFFF7F7F7),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r), // Add border radius
          borderSide: BorderSide(
            width: 0, // Set to 0 for no border
            color: Colors.transparent,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r), // Add border radius
          borderSide: BorderSide(
            width: 0,
            color: Color(0xFFF7F7F7),
          ),
        ),
        // Add this to ensure consistent border radius when the field is neither enabled nor focused
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
