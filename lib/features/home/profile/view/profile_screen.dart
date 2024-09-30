import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/drip.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/model/profile_suggestion.dart';
import 'package:yap/features/home/profile/view/constants/profile_screen_constant.dart';
import 'package:yap/features/home/profile/view/edit_profile_screen.dart';
import 'package:yap/features/home/profile/widgets/detailed_suggested_user.dart';
import 'package:yap/features/home/profile/widgets/friends_list_page.dart';
import 'package:yap/features/home/profile/widgets/micro_product_builder.dart';
import 'package:yap/features/home/profile/widgets/product_card_builder.dart';
import 'package:yap/features/home/profile/widgets/suggested_user_tile.dart';
import 'package:yap/features/home/profile/widgets/suggested_user_tile_see_all.dart';
import 'package:yap/features/home/shop/view/shop_screen.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/user_relations.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_shimmer.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/expandable_widget.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/utils/generate_name.dart';
import 'package:yap/widgets/image_handler.dart'; // Adjust the path if needed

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
  bool _isFailed = false;
  bool _isSelfUser = true;
  bool _loadMoreError = false;

  String? _reportReason;
  int? _reportReasonId;

  User? authUser;

  final ScrollController _scrollController = ScrollController();

  String padCoins(int num, int desiredLength) {
    final toPad = num.toString();
    return toPad.toString().padLeft(desiredLength, '0');
  }

  void _registerListener() {
    _scrollController.addListener(() {
      final pos = _scrollController.position;

      if (pos.userScrollDirection == ScrollDirection.reverse &&
          pos.pixels > pos.maxScrollExtent &&
          _loadMoreError) {
        setState(() => _loadMoreError = false);
      }
    });
  }

  Future<void> _init({bool? forceRefresh, bool? fromInit}) async {
    final authBloc = BlocCache.getBloc<AuthBloc>();
    if (authBloc.state is! AuthAuthenticated) {
      await authBloc.stream.firstWhere((ele) => ele is AuthAuthenticated);
    }

    user = (authBloc.state as AuthAuthenticated).user;
    _isSelfUser =
        (widget.userId == (authBloc.state as AuthAuthenticated).user.id);
    if (_isSelfUser) {
      if (forceRefresh == true) {
        authBloc.add(AuthRefetchUser());
        await authBloc.stream.firstWhere((e) => e is! AuthLoading);
        user = (authBloc.state is AuthAuthenticated)
            ? (authBloc.state as AuthAuthenticated).user
            : user;

        BlocCache.getBloc<AllDripsBloc>()
            .add(GetDripsOfUserAllDripsEvent(userId: widget.userId));
        BlocCache.getBloc<InventoryBloc>().add(InventoryEventInit());
        BlocCache.getBloc<ProfileRecommendationsBloc>().add(
            ProfileRecommendationsEventLoad(
                userId: widget.userId, refresh: true));
      }

      setState(() {
        user = user;
        _isSelfUser = _isSelfUser;
        _isLoading = false;
        _isFailed = false;
      });
    } else {
      final Map<int, UserRelations> usersMap =
          (BlocCache.getBloc<OtherUserMapBloc>().state
                  as OtherUserMapLoadedState)
              .userMap;

      if (usersMap[widget.userId] == null ||
          usersMap[widget.userId]?.refreshUser == true ||
          forceRefresh == true) {
        BlocCache.getBloc<OtherUserMapBloc>().add(OtherUserMapAddUserEvent(
            userId: widget.userId, forceTrue: forceRefresh));
      } else {
        setState(() {
          _isLoading = false;
          _isFailed = false;
          user = usersMap[widget.userId]!.user;
          _isSelfUser = false;
        });
      }
    }

    if (!_isSelfUser && fromInit == true) {
      Globals.mixpannel?.track('profile page landed', properties: {
        'own_profile': _isSelfUser,
        'profile_id': widget.userId,
      });
    }
  }

  void reportUser(int reportId) async {
    await AuthRepository.instance.reportUser(reportId, _reportReason ?? '');
    Globals.mixpannel?.track('has reported profile');
  }

  @override
  void initState() {
    _registerListener();
    BlocCache.getBloc<AllDripsBloc>()
        .add(GetDripsOfUserAllDripsEvent(userId: widget.userId));
    BlocCache.getBloc<ProfileRecommendationsBloc>()
        .add(ProfileRecommendationsEventLoad(userId: widget.userId));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init(fromInit: true);
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    context = Globals.getContext() ?? context;

    return BlocListener<OtherUserMapBloc, OtherUserMapState>(
        listener: (context, state) {
          if (state is OtherUserMapLoadedState &&
              widget.userId != Constants.AuthUserId) {
            final oldRelation =
                BlocCache.getBloc<RelationsBloc>().state as RelationLoaded;

            setState(() {
              user = state.userMap[widget.userId]?.user;
              _isLoading = state.userMap[widget.userId]?.isLoading == true;
              _isFailed = state.userMap[widget.userId]?.isFailed == true;
            });
            if (_isFailed == true && !_isSelfUser) {
              Navigator.pop(context);
              return;
            }
            BlocCache.getBloc<RelationsBloc>().add(RelationUpdateOnlyStatus(
                id: widget.userId,
                status: state.userMap[widget.userId]?.status ??
                    oldRelation.data[widget.userId] ??
                    RelationsStatusEnum.none));
          }
        },
        child: Scaffold(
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
                          Globals.mixpannel?.track('profile screen three dot');
                          CustomBottomSheet.show(
                            context: context,
                            builder: (context) {
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w)
                                    .copyWith(bottom: 30.h),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    InkWell(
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
                                            style: context
                                                .textTheme.paragraphLarge
                                                ?.copyWith(
                                                    color: context.tokens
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
                                    BlocBuilder<RelationsBloc, RelationsState>(
                                        builder: (context, state) {
                                      if (state is RelationLoaded) {
                                        if (state.data[user!.id] ==
                                            RelationsStatusEnum.hasBlocked) {
                                          return InkWell(
                                              onTap: () {
                                                BlocCache.getBloc<
                                                        RelationsBloc>()
                                                    .add(RelationUpdateEvent(
                                                        id: user!.id,
                                                        action:
                                                            RelationActionTypeEnum
                                                                .unblock,
                                                        newStatus:
                                                            RelationsStatusEnum
                                                                .none));

                                                Navigator.of(context).pop();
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
                                                    style: context.textTheme
                                                        .paragraphLarge
                                                        ?.copyWith(
                                                            color: context
                                                                .tokens
                                                                .contentPrimaryColor)),
                                              ]));
                                        }
                                        return GestureDetector(
                                            onTap: () {
                                              BlocCache.getBloc<RelationsBloc>()
                                                  .add(RelationUpdateEvent(
                                                      id: user!.id,
                                                      action:
                                                          RelationActionTypeEnum
                                                              .block,
                                                      newStatus:
                                                          RelationsStatusEnum
                                                              .hasBlocked));

                                              Navigator.of(context).pop();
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
                                                      .textTheme.paragraphLarge
                                                      ?.copyWith(
                                                          color: const Color(
                                                              0xFFDC2626))),
                                            ]));
                                      }
                                      return const Scaffold();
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
            // body: BlocBuilder<InventoryBloc, InventoryState>(
            //     builder: (context, state) {
            //   bool isLoading = false;
            //   if (state is InventoryStateLoading) {
            //     isLoading = true;
            //   }
            //   return LoadingOverlay(
            //       isLoading: isLoading,
            //       child: );
            // })
            body: _isFailed
                ? EmptyStateScreen(
                    title: Constants.profileScreenErrorMessageTitle,
                    subtitle: Constants.profileScreenErrorMessageSubtitle,
                    type: 'error',
                    refPageId: ProfileScreen.id,
                  )
                : _isLoading
                    ? const CustomLoader()
                    : CustomRefreshIndicator(
                        onRefresh: () async {
                          await _init(forceRefresh: true);
                        },
                        builder: (
                          BuildContext context,
                          Widget child,
                          IndicatorController controller,
                        ) {
                          return Stack(
                            alignment: Alignment.topCenter,
                            children: <Widget>[
                              if (!controller.isIdle)
                                Positioned(
                                  top: 50.0 * controller.value,
                                  child: SizedBox(
                                      height: 30.h,
                                      width: 30.w,
                                      child: const CustomLoader()),
                                ),
                              Transform.translate(
                                offset: Offset(0, 100.0 * controller.value),
                                child: child,
                              ),
                            ],
                          );
                        },
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              sliver: _isLoading
                                  ? const SliverToBoxAdapter(
                                      child: CustomLoader())
                                  : SliverList(
                                      delegate: SliverChildListDelegate([
                                        buildProfile(context, user!),
                                        buildSuggestedUsers(),
                                        _isSelfUser &&
                                                user!.forAppReview != true
                                            ? buildProductDetails(context)
                                            : const SizedBox.shrink(),
                                        buildDrips(context),
                                      ]),
                                    ),
                            ),
                          ],
                        ),
                      )));
  }

  Widget buildProfile(BuildContext context, User user) {
    Widget buildHeader(BuildContext context, User user) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w)
            .copyWith(top: 12.h, bottom: 8.h),
        child: Row(
          children: [
            BlocBuilder<InventoryBloc, InventoryState>(
                builder: (context, state) {
              if ((state is! InventoryStateLoaded ||
                      state.data[ProductMainFeaturesEnum.premium]?.isValid !=
                          true) ||
                  _isSelfUser != true) {
                return CustomImageHandler(
                  height: 64.h,
                  width: 64.w,
                  fontSizeFor: 64,
                  imageUrl: user.profilePic,
                  fullName: user.name,
                  initialsTextStyle: context.textTheme.kalam64?.copyWith(
                    color: context.tokens.staticWhite,
                  ),
                  gradientNum: user.gradientNum ?? 1,
                );
              }

              return Stack(
                children: [
                  CustomImageHandler(
                      height: 64.h,
                      width: 64.w,
                      fontSizeFor: 64,
                      imageUrl: user.profilePic,
                      fullName: user.name,
                      initialsTextStyle: context.textTheme.kalam64?.copyWith(
                        color: context.tokens.staticWhite,
                      ),
                      gradientNum: user.gradientNum ?? 1),
                  Positioned(
                    bottom: 0,
                    right: 5,
                    child: Container(
                        width: 54.w,
                        height: 18.h,
                        // padding:
                        // EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF394BF9),
                          borderRadius: BorderRadius.circular(68.79),
                        ),
                        child: Center(
                          child: Text(
                            'PREMIUM',
                            style: TextStyle(
                                fontFamily: 'Visby Round CF',
                                fontSize: 8.sp,
                                color: context.tokens.staticWhite,
                                fontWeight: FontWeight.w700),
                          ),
                        )),
                  ),
                ],
              );
            }),
            SizedBox(width: 16.w),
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
                SizedBox(height: 8.h),
                Row(
                  children: [
                    BlocBuilder<RelationsBloc, RelationsState>(
                        builder: (relContext, relState) {
                      return GestureDetector(
                          onTap: () {
                            if (relState is RelationLoaded) {
                              if (Constants.friendsPageVisible &&
                                  (_isSelfUser
                                      ? true
                                      : (Constants.relationCheck
                                          ? Constants.relationsStatusChecks
                                              .contains(
                                                  relState.data[widget.userId])
                                          : true))) {
                                Navigator.pushNamed(
                                    context, FriendsListProfilePage.id,
                                    arguments: {'userId': widget.userId});
                              }
                            }
                          },
                          child: Container(
                            width: 105.w,
                            height: 33.h,
                            alignment: Alignment.center,
                            // padding:
                            // EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: context.tokens.surfaceSecondaryColor,
                              borderRadius: BorderRadius.circular(120.r),
                            ),
                            child: Text(
                              'friends | ${padCoins(user.friendCount, 3)}',
                              style: context.textTheme.labelMedium?.copyWith(
                                color: context.tokens.contentTertiaryColor,
                              ),
                            ),
                          ));
                    }),
                    SizedBox(width: 8.w),
                    Container(
                      width: 105.w,
                      height: 33.h,
                      alignment: Alignment.center,
                      // padding:
                      //     EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(120.r),
                      ),
                      child: Text(
                        'YAPs | ${padCoins(user.yapCount, 3)}',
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
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: CustomSvgIcon(
                    'assets/icons/education-college.svg',
                    height: 16.h,
                    width: 16.w,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    user.phaseOfLife!.institution!.fullName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentTertiaryColor,
                    ),
                  ),
                )
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: CustomSvgIcon(
                    'assets/icons/grade.svg',
                    height: 16.h,
                    width: 16.w,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  user.phaseOfLife!.gradeStatus!.displayName,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                )
              ],
            ),
            SizedBox(width: 8.h),
            if (user.snapId != null) ...[
              GestureDetector(
                onTap: () {
                  final url = '${Constants.snapchatDefaultUrl}${user.snapId}';
                  launchUrl(
                    Uri.parse(url),
                    mode: Constants.inAppWebView
                        ? LaunchMode.platformDefault
                        : LaunchMode.externalApplication,
                  );
                },
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: CustomSvgIcon(
                        'assets/icons/snapchat.svg',
                        height: 16.h,
                        width: 16.w,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      user.snapId!,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentTagColor,
                      ),
                    )
                  ],
                ),
              )
            ]
          ],
        ),
      );
    }

    Widget buildFooter(BuildContext context) {
      return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
          builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0.h)
              .copyWith(bottom: 0.h),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      // child: GradientButton.compactAndRounded(
                      //   text: 'edit profile',
                      //   edgeInsets:
                      //       EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
                      //   prefixIcon: CustomSvgIcon(
                      //     'assets/icons/edit-user.svg',
                      //     height: 16.h,
                      //     width: 16.w,
                      //   ),
                      //   onTap: () {
                      //     Navigator.pushNamed(context, EditProfileScreen.id,
                      //         arguments: {'user': user});
                      //   },
                      //   applyGradient: false,
                      // ),

                      child: GestureDetector(onTap: () {
                    if (state is! ProductDetailsStateLoaded) {
                      return showSuccessSnackBar('loading..');
                    }
                    Navigator.pushNamed(context, ShopScreen.id,
                        arguments: {'products': state.products});
                  }, child: BlocBuilder<InventoryBloc, InventoryState>(
                          builder: (inventoryContext, invetoryState) {
                    final coins = invetoryState is InventoryStateLoaded
                        ? invetoryState
                                .data[ProductMainFeaturesEnum.coins]?.count ??
                            0
                        : 0;

                    bool isCoinsLoading = false;

                    if (invetoryState is! InventoryStateLoaded ||
                        invetoryState.data[ProductMainFeaturesEnum.coins]
                                ?.isLoadingOrFailed ==
                            true) {
                      isCoinsLoading = true;
                    }
                    final contents = Container(
                      width: 134.w,
                      height: 38.h,
                      decoration: ShapeDecoration(
                          color: const Color(0xFFF7F7F7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(120),
                          )),
                      // padding: EdgeInsets.symmetric(horizontal: 12.w)
                      //     .copyWith(top: 8.h, bottom: 10.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/profile_coins.png',
                            height: 20.h,
                            width: 20.w,
                          ),
                          SizedBox(
                            width: 4.w,
                          ),
                          Text(
                            padCoins(coins, 5),
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.tokens.contentTertiaryColor
                                  .withOpacity(0.7),
                            ),
                          ),
                          // BlocBuilder<InventoryBloc, InventoryState>(
                          //   builder: (context, state) {
                          //     if (state is! InventoryStateLoaded) {
                          //       return CustomShimmer(
                          //           baseColor:
                          //               context.tokens.contentTertiaryColor,
                          //           highlightColor: Colors.red,
                          //           child: Text(
                          //             padCoins(0, 5),
                          //             style: context.textTheme.labelMedium
                          //                 ?.copyWith(
                          //               color: context
                          //                   .tokens.contentTertiaryColor
                          //                   .withOpacity(0.7),
                          //             ),
                          //           ));
                          //     }

                          //   },
                          // ),
                          SizedBox(
                            width: 4.w,
                          ),
                          Text(
                            'shop',
                            style: context.textTheme.labelMedium?.copyWith(
                                color: context.tokens.contentTertiaryColor),
                          ),
                        ],
                      ),
                    );

                    return CustomShimmer(
                      isLoading: isCoinsLoading,
                      child: contents,
                    );
                  }))),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, EditProfileScreen.id,
                          arguments: {'user': user, 'refreshFunc': _init});
                    },
                    child: Container(
                      width: 134.w,
                      height: 38.h,
                      decoration: ShapeDecoration(
                          color: const Color(0xFFF7F7F7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(120),
                          )),
                      padding: EdgeInsets.symmetric(horizontal: 12.w)
                          .copyWith(top: 8.h, bottom: 10.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomSvgIcon(
                            'assets/icons/edit-user.svg',
                            height: 16.h,
                            width: 16.w,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Text(
                            'edit profile',
                            style: context.textTheme.labelMedium?.copyWith(
                                color: context.tokens.contentTertiaryColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: GradientButton.compactAndRounded(
                  //     text: 'edit profile',
                  //     gradientColors: [Colors.red, Colors.red],
                  //     edgeInsets:
                  //         EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
                  //     prefixIcon: CustomSvgIcon(
                  //       'assets/icons/edit-user.svg',
                  //       height: 16.h,
                  //       width: 16.w,
                  //     ),
                  //     size: Size(134.w, 38.h),
                  //     onTap: () {
                  //       Navigator.pushNamed(context, EditProfileScreen.id,
                  //           arguments: {'user': user});
                  //     },
                  //     // applyGradient: false,
                  //   ),
                  // ),
                  SizedBox(width: 8.w),
                  IconButton(
                    onPressed: () async {
                      final shareResponse = await ShareService().share(
                        pageId: ProfileScreen.id,
                        resourceId: widget.userId,
                        text: Constants.profileScreenSameProfileShareText,
                      );
                      if (shareResponse.inventoryUpdate?.isNotEmpty == true &&
                          mounted) {
                        BlocCache.getBloc<InventoryBloc>().add(
                            InventoryEventUpdate(
                                data: shareResponse.inventoryUpdate!,
                                toAdd: true));
                      }

                      Globals.mixpannel
                          ?.track('share action taken', properties: {
                        'medium': shareResponse.shareServiceResponse.raw,
                        'status': shareResponse.shareServiceResponse.status
                            .toString(),
                      });
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: context.tokens.surfaceSecondaryColor,
                    ),
                    icon: CustomSvgIcon(
                      'assets/icons/share-2.svg',
                      height: 16.h,
                      width: 16.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 8.h,
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {},
                  // child: GradientButton.compactAndRounded(
                  //   text: 'invite friends',
                  //   prefixIcon: CustomSvgIcon(
                  //     'assets/icons/invite.svg',
                  //     height: 14.h,
                  //     width: 14.w,
                  //   ),
                  //   edgeInsets:
                  //       EdgeInsets.symmetric(vertical: 0.h, horizontal: 12.w),
                  //   size: Size(320.w, 34.h),
                  //   defRadius: 120,
                  //   onTap: () {
                  //     Navigator.pushNamed(context, InviteScreen.id, arguments: {
                  //       'fromScreenId': ProfileScreen.id,
                  //       'functionOnSumbit': () {}
                  //     });
                  //   },
                  // ),
                  child: CustomButton(
                    borderRadius: 120.r,
                    width: 320.w,
                    height: 36.h,
                    ontap: () {
                      Navigator.pushNamed(context, InviteScreen.id, arguments: {
                        'fromScreenId': ProfileScreen.id,
                        'functionOnSumbit': () {}
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomImageHandler(
                          imagePath: 'assets/icons/invite.svg',
                          width: 14.w,
                          height: 14.h,
                          fontSizeFor: 14,
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Text(
                          'invite friends',
                          style: context.textTheme.labelMedium
                              ?.copyWith(color: context.tokens.staticWhite),
                        )
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      });
    }

    Widget buildOtherUserFooter(BuildContext context) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h)
            .copyWith(bottom: 0.h),
        child: Row(
          children: [
            Expanded(
              child: FriendsButton(
                pageId: ProfileScreen.id,
                recipient: Recipient.user(user),
                coverFullSpace: true,
                id: user.id,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: GradientButton.compactAndRounded(
                text: 'share profile',
                prefixIcon: CustomSvgIcon(
                  'assets/icons/share-01.svg',
                  height: 16.h,
                  width: 16.w,
                ),
                edgeInsets:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                size: Size(double.infinity, 36.h),
                onTap: () async {
                  final shareResponse = await ShareService().share(
                      pageId: ProfileScreen.id,
                      resourceId: widget.userId,
                      text: Constants().profileScreenOtherProfileShareTextFunc(
                          name: user.firstName ?? ''));
                  if (shareResponse.inventoryUpdate?.isNotEmpty == true &&
                      mounted) {
                    BlocCache.getBloc<InventoryBloc>().add(InventoryEventUpdate(
                        data: shareResponse.inventoryUpdate!, toAdd: true));
                  }

                  Globals.mixpannel?.track('share action taken', properties: {
                    'medium': shareResponse.shareServiceResponse.raw,
                    'status':
                        shareResponse.shareServiceResponse.status.toString(),
                  });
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
    return BlocBuilder<ProfileRecommendationsBloc, ProfileRecommendationsState>(
        builder: (context, state) {
      late ProfileSuggestionResponse? data;
      if (state is ProfileRecommendationsStateInitial) {
        return const SizedBox.shrink();
      }

      if (state is ProfileRecommendationsStateLoaded) {
        data = state.data[widget.userId];

        if (data == null ||
            (data.notShowingUntil != null) ||
            data.results.isEmpty) {
          return const SizedBox.shrink();
        }

        for (var r in data.results.data) {
          BlocCache.getBloc<RelationsBloc>().add(RelationUpdateOnlyStatus(
              id: r.id, status: r.status ?? RelationsStatusEnum.none));
        }
      }

      return ExpandableWidget(
          isExpanded: true,
          child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isSelfUser)
                      DefaultTabController(
                          length: 1,
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  alignment: Alignment.centerRight,
                                  children: [
                                    TabBar(
                                      labelPadding: EdgeInsets.only(left: 20.w),
                                      tabAlignment: TabAlignment.start,
                                      isScrollable: true,
                                      dividerColor:
                                          context.tokens.surfaceSecondaryColor,
                                      labelStyle: context.textTheme.labelLarge
                                          ?.copyWith(
                                        color:
                                            context.tokens.contentPrimaryColor,
                                      ),
                                      indicatorColor:
                                          context.tokens.contentPrimaryColor,
                                      splashFactory: NoSplash.splashFactory,
                                      tabs: const [Tab(text: 'suggestions')],
                                    ),
                                    if (_isSelfUser &&
                                        data!.notShowingUntil == null) ...[
                                      GestureDetector(
                                        onTap: () {},
                                        child: Padding(
                                          padding: EdgeInsets.only(right: 20.w),
                                          child: IconButton(
                                            icon: Icon(Icons.close,
                                                color: context.tokens
                                                    .contentPrimaryColor),
                                            onPressed: () {
                                              BlocCache.getBloc<
                                                      ProfileRecommendationsBloc>()
                                                  .add(
                                                      ProfileRecommendationsEventCross(
                                                          userId:
                                                              widget.userId));
                                            },
                                          ),
                                        ),
                                      )
                                    ]
                                  ],
                                ),
                                SizedBox(
                                  height: 20.h,
                                ),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      SizedBox(width: 20.w),
                                      for (int i = 0;
                                          i < data!.resultsLength;
                                          i++) ...{
                                        SuggestedUserTile(
                                          user: data.results.data[i],
                                          fromPageId: ProfileScreen.id,
                                          selfUserId: Constants.AuthUserId!,
                                        ),
                                        SizedBox(width: 12.w),
                                      },
                                      if (data.results.data.length >
                                          data.maxResults) ...[
                                        InkWell(
                                          onTap: () {
                                            Navigator.pushNamed(context,
                                                DetailedSuggestedUser.id,
                                                arguments: {
                                                  'pageTitle': 'suggestions',
                                                  'bloc': BlocCache.getBloc<
                                                      ProfileRecommendationsBloc>(),
                                                  'userId': widget.userId,
                                                });
                                          },
                                          child:
                                              const SuggestedUserTileSeeAll(),
                                        )
                                      ],
                                      SizedBox(width: 8.w),
                                    ],
                                  ),
                                )
                              ]))
                    else
                      Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                SizedBox(width: 20.w),
                                for (int i = 0;
                                    i < data!.resultsLength;
                                    i++) ...{
                                  SuggestedUserTile(
                                    user: data.results.data[i],
                                    fromPageId: ProfileScreen.id,
                                    selfUserId: user!.id,
                                  ),
                                  SizedBox(width: 12.w),
                                },
                                if (data.results.hasMore) ...[
                                  InkWell(
                                    onTap: () {
                                      Navigator.pushNamed(
                                          context, DetailedSuggestedUser.id,
                                          arguments: {
                                            'pageTitle': 'suggestions',
                                            'bloc': BlocCache.getBloc<
                                                ProfileRecommendationsBloc>(),
                                            'userId': widget.userId,
                                          });
                                    },
                                    child: const SuggestedUserTileSeeAll(),
                                  )
                                ],
                                SizedBox(width: 8.w),
                              ],
                            ),
                          ))
                  ])));
    });
  }

  Widget buildProductDetails(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
      late List<Product> products;

      if (state is! ProductDetailsStateLoaded) {
        return const SizedBox.shrink();
      }
      products = state.products;

      return DefaultTabController(
          length: 1,
          child: Column(children: [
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
              tabs: const [Tab(text: 'premium')],
            ),
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 20.h)
                      .copyWith(bottom: 8.h),
                  child: Row(children: [
                    const SizedBox(width: 20),
                    for (int i = 0; i < products.length; i++) ...{
                      if (products[i].type ==
                              ProductTypeEnum.microTransaction &&
                          products[i].isMainScreen) ...[
                        MicroProductBuilder(product: products[i]),
                        SizedBox(width: 8.w),
                      ]
                    },
                  ]),
                )),
            for (int i = 0; i < products.length; i++) ...{
              if (products[i].isMainScreen == true) ...[
                BlocBuilder<InventoryBloc, InventoryState>(
                    builder: (context, state) {
                  if (products[i].type == ProductTypeEnum.planTransaction) {
                    if (state is! InventoryStateLoaded) {
                      return Column(
                        children: [
                          ProductCardBuilder(product: products[i]),
                          SizedBox(height: 8.h),
                        ],
                      );
                    }

                    if (state.data[ProductMainFeaturesEnum.premium]?.isValid !=
                        true) {
                      return Column(
                        children: [
                          ProductCardBuilder(product: products[i]),
                          SizedBox(height: 8.h),
                        ],
                      );
                    }

                    return const SizedBox.shrink();
                  }
                  return const SizedBox.shrink();
                })
              ]
            }
          ]));
    });
  }

  Widget buildDrips(BuildContext context) {
    return BlocBuilder<AllDripsBloc, AllDripsState>(builder: (context, state) {
      List<Drip>? drips = [];
      if (state is AllDripsStateLoaded) {
        _isLoading = false;
        _isFailed = state.dripsMap[widget.userId]?.isFailed == true;
        drips = state.dripsMap[widget.userId]?.drips ?? [];
      }
      if (state is AllDripsStateLoading) {
        return const SizedBox.shrink();
      }
      return _isLoading == true || _isFailed == true || drips.isEmpty
          ? const SizedBox.shrink()
          : Padding(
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
                          overlayColor:
                              WidgetStateProperty.all(Colors.transparent),
                          tabs: const [Tab(text: 'top YAPs')],
                        ),
                        SizedBox(
                          height: 20.h,
                        ),
                        ...drips.expand(
                          (element) {
                            return [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w)
                                    .copyWith(bottom: 12.h),
                                child: Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: context.tokens.surfaceSecondaryColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        element.emoji!,
                                        style: context.textTheme.labelMedium
                                            ?.copyWith(
                                          color: context
                                              .tokens.contentPrimaryColor,
                                          fontSize: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          element.prompt,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(
                                            color: context
                                                .tokens.contentPrimaryColor,
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              )
                            ];
                          },
                        )
                      ],
                    ),
                  ),
                ],
              ),
            );
    });
  }

  buildReport(BuildContext context, User user) {
    Globals.mixpannel?.track('report sheet opened');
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
                            if (entry.key != reportDict.length) const Divider(),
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
    Globals.mixpannel?.track('final report text field opened');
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
                      // GradientButton.compactAndRounded(
                      //     text: 'submit',
                      //     edgeInsets: EdgeInsets.symmetric(horizontal: 20.w)
                      //         .copyWith(bottom: 8.h, top: 6.h),
                      //     size: Size(320.w, 48.h),
                      //     defRadius: 8,
                      //     onTap: () {
                      //       reportUser(reportId);
                      //       Navigator.of(context).pop();
                      //     }),
                      CustomButton(
                          ontap: () {
                            reportUser(reportId);
                            Navigator.of(context).pop();
                          },
                          width: 320.w,
                          height: 48.h,
                          child: Text('submit',
                              style: context.textTheme.labelLarge?.copyWith(
                                  color: context.tokens.staticWhite))),
                      SizedBox(
                        height: 8.h,
                      ),
                      CustomButton(
                          ontap: () {
                            Navigator.of(context).pop();
                          },
                          width: 320.w,
                          height: 48.h,
                          child: Text('cancel',
                              style: context.textTheme.labelLarge?.copyWith(
                                  color: context.tokens.staticWhite))),
                      // GradientButton.compactAndRounded(
                      //     text: 'cancel',
                      //     textColor: context.tokens.contentPrimaryColor,
                      //     applyGradient: false,
                      //     edgeInsets: EdgeInsets.symmetric(horizontal: 20.w)
                      //         .copyWith(bottom: 8.h, top: 6.h),
                      //     size: Size(320.w, 48.h),
                      //     defRadius: 8,
                      //     onTap: () {
                      //       Navigator.of(context).pop();
                      //     })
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
      style: context.textTheme.labelMedium
          ?.copyWith(color: context.tokens.contentPrimaryColor),
      decoration: InputDecoration(
        helperStyle: context.textTheme.labelMedium
            ?.copyWith(color: context.tokens.contentPrimaryColor),
        hintText: 'Report reason',
        hintStyle: context.textTheme.labelMedium
            ?.copyWith(color: const Color(0xFFACACAC)),
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r), // Add border radius
          borderSide: const BorderSide(
            width: 0, // Set to 0 for no border
            color: Colors.transparent,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r), // Add border radius
          borderSide: const BorderSide(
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
// MicroProductBuilder(product: widget.),
// const SizedBox(width: 8),
// Container(
//   width: 156,
//   padding: const EdgeInsets.all(12),
//   decoration: BoxDecoration(
//     borderRadius: BorderRadius.circular(10),
//     border: Border.all(color: context.tokens.borderPrimary),
//   ),
//   child: Row(
//     children: [
//       GradientButton.icon(
//         icon: const SizedBox(
//           height: 30,
//           width: 30.16,
//           child: Stack(
//             children: [
//               Positioned(
//                 top: 7,
//                 left: -7,
//                 child: CustomSvgIcon(
//                   'assets/icons/unlock_dm.svg',
//                   height: 30,
//                   width: 30.16,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         onTap: () {},
//       ),
//       const SizedBox(width: 10),
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'unlock DMs',
//             style: context.textTheme.labelMedium?.copyWith(
//               color: context.tokens.contentPrimaryColor,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             '10 left',
//             style: context.textTheme.labelSmall?.copyWith(
//               color: context.tokens.contentTertiaryColor,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     ],
//   ),
// ),
