import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_corner/smooth_corner.dart';
import 'package:super_tooltip/super_tooltip.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/enum/question_flow.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/widgets/product_card_builder.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_more_options.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/features/home/questions/questions_repository.dart';
import 'package:yap/features/home/questions/widget/coins_earned_page.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_detail.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/view/send_yap_user_screen.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/services/custom_invite_card_service.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/generate_name.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/price_builder.dart';

final toolTipQuestionScreenController = SuperTooltipController();

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  static const id = 'QuestionsScreen';

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen>
    with AutomaticKeepAliveClientMixin<QuestionsScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  Timer? _timer;

  final ValueNotifier<Duration> _timeLeftNotifier =
      ValueNotifier<Duration>(Duration.zero);

  void _onAllQuestionAttempted(DateTime timeUntilUnlock) {
    Duration timeLeft = timeUntilUnlock.difference(DateTime.now());
    _timeLeftNotifier.value =
        timeLeft > Duration.zero ? timeLeft : Duration.zero;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_timeLeftNotifier.value.inSeconds > 0) {
          _timeLeftNotifier.value =
              _timeLeftNotifier.value - const Duration(seconds: 1);
        } else {
          BlocCache.getBloc<QuestionsBloc>().add(QuestionsInitial());
          timer.cancel();
          _timer = null;
        }
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours.remainder(60));
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours.remainder(60) > 0) {
      return "$hours:$minutes:${seconds}s";
    }
    return "$minutes:${seconds}s";
  }

  int _coinsEarned = 24;
  bool _isLoading = false;
  bool _questionLoading = false;
  int? _nextPollTime = null;
  bool _isFailed = false;
  int? selectedOpt;
  bool attempted = false;
  bool _showCoinsEarnedScreen = false;

  static const _switchDuration = Duration(milliseconds: 750);
  static const _curve = Curves.easeInOutCubic;

  int totalQuestions = 12;

  List<Question> question = [];

  late final PageController _contentPageController;

  bool callTooltip = false;

  void questionAttempt(
      {int? optionId,
      required int activityId,
      bool callNextQuestion = false,
      int shuffleCount = 0}) async {
    if (attempted) {
      return;
    }

    setState(() {
      _questionLoading = true;
    });

    if (optionId == null) {
      Globals.consecutiveSkip += 1;
    } else {
      Globals.consecutiveSkip = 0;
    }

    if (Globals.consecutiveSkip >=
        Constants.questionScreenTollTipAfterConsicutiveSkip) {
      callTooltip = true;
    } else {
      callTooltip = false;
    }

    try {
      final Map<String, int?> data = await QuestionsRepository.instance
          .attemptOption(activityId: activityId, optionId: optionId);

      if (mounted) {
        setState(() {
          selectedOpt = optionId;
          attempted = true;
          _questionLoading = false;
          _nextPollTime = data['next_poll_in'];
          _coinsEarned = data['coins'] ?? 24;
        });
        if (callNextQuestion) {
          _nextQuestion();
        }
      }
      Globals.mixpannel?.track('Question Attempted', properties: {
        'attempt': optionId != null,
      });
    } catch (e) {
      setState(() {
        _questionLoading = false;
      });
    }
  }

  void _closeCoinsEarned(bool open) {
    setState(() {
      _showCoinsEarnedScreen = open;
      question = [];
      _isLoading = false;
      _isFailed = false;
    });
  }

  void _shuffleOptions({
    required int activityId,
  }) async {
    try {
      final index = question.indexWhere((r) => r.id == activityId);
      if (question[index].setNumber == 3) {
        final invetoryState = BlocCache.getBloc<InventoryBloc>().state;
        if (invetoryState is InventoryStateLoaded &&
            invetoryState.data[ProductMainFeaturesEnum.rewind]?.isValid !=
                true) {
          rewindbottomSheet(context);
          return;
        } else {
          if (question[index].usedRewindAlready != true) {
            BlocCache.getBloc<InventoryBloc>().add(
                InventoryEventConsumer(data: ProductMainFeaturesEnum.rewind));
            question = [...question];
            final updatedQuestion =
                question[index].copyWith(usedRewindAlready: true);
            question[index] = updatedQuestion;
          }
        }
      }
      setState(() {
        _questionLoading = true;
      });
      final QuestionMoreOptions newOptions = await QuestionsRepository.instance
          .moreOptions(activityId: activityId);

      Globals.mixpannel?.track(
        'Question Shuffled',
      );

      if (index != -1) {
        question = [...question];
        final updatedQuestion = question[index].copyWith(
          options: newOptions.options,
          setNumber: newOptions.setNo,
        );
        question[index] = updatedQuestion;
      }

      setState(() {
        _questionLoading = false;
      });
    } catch (e) {
      setState(() {
        _questionLoading = false;
      });
    }
  }

  void _nextQuestion() async {
    if (attempted) {
      final nextPage = _contentPageController.page!.round() + 1;

      if (((totalQuestions - question.length) + nextPage) == totalQuestions) {
        BlocCache.getBloc<HomeScreenBloc>()
            .add(HomeScreenQuestionAttemptedEvent(attempted: true));
        setState(() {
          _isLoading = false;
          _isFailed = false;
        });

        BlocCache.getBloc<InventoryBloc>().add(InventoryEventUpdate(
            data: <ProductMainFeaturesEnum, Inventory>{
              ProductMainFeaturesEnum.coins:
                  Inventory(count: _coinsEarned, expiry: null)
            },
            toAdd: true));

        if (_nextPollTime != null) {
          BlocCache.getBloc<QuestionsBloc>()
              .add(QuestionsCompleted(nextPollTime: _nextPollTime!));
        } else {
          BlocCache.getBloc<QuestionsBloc>().add(QuestionsInitial());
        }

        Navigator.pushNamed(context, CoinsEarnedPage.id,
            arguments: {'coins': _coinsEarned});

        Globals.currQuestionIndex = null;

        return;
      }

      await _contentPageController.animateToPage(
        nextPage,
        duration: _switchDuration,
        curve: _curve,
      );

      Globals.currQuestionIndex = nextPage;

      if (callTooltip) {
        toolTipQuestionScreenController.showTooltip();
      }

      setState(() {
        attempted = false;
        selectedOpt = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _contentPageController = PageController();
    BlocCache.getBloc<QuestionsBloc>().add(QuestionsInitial());
  }

  @override
  void dispose() {
    _timeLeftNotifier.dispose();
    _contentPageController.dispose();
    super.dispose();
  }

  void toggleLoading(bool val) {
    setState(() {
      _questionLoading = val;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<QuestionsBloc, QuestionsState>(
        listener: (context, state) {
          if (state is QuestionsLoaded) {
            if (state.nextPollIn != null) {
              _coinsEarned = state.coinsEarned ?? 24;
              BlocCache.getBloc<HomeScreenBloc>()
                  .add(HomeScreenQuestionAttemptedEvent(attempted: true));
              setState(() {
                question = [];
                _isLoading = false;
                _isFailed = false;
              });
              _onAllQuestionAttempted(
                  DateTime.fromMillisecondsSinceEpoch(state.nextPollIn!)
                      .add(const Duration(minutes: 2)));
            } else if (state.questions != null && state.questions!.isNotEmpty) {
              BlocCache.getBloc<HomeScreenBloc>()
                  .add(HomeScreenQuestionAttemptedEvent(attempted: false));
              setState(() {
                question = state.questions!;
                _isLoading = false;
                _isFailed = false;
              });
            }
          } else if (state is QuestionFailed) {
            BlocCache.getBloc<HomeScreenBloc>()
                .add(HomeScreenQuestionAttemptedEvent(attempted: true));
            setState(() {
              _isFailed = true;
              _isLoading = false;
            });
          } else if (state is QuestionLoading) {
            BlocCache.getBloc<HomeScreenBloc>()
                .add(HomeScreenQuestionAttemptedEvent(attempted: true));
            setState(() {
              _isFailed = false;
              _isLoading = true;
            });
          }
        },
        child: _isFailed
            ? EmptyStateScreen(
                title: 'uh oh! looks like something broke',
                subtitle: 'try again shortly',
                type: 'error',
                refPageId: QuestionsScreen.id,
                onRefresh: () {
                  BlocCache.getBloc<QuestionsBloc>().add(QuestionsInitial());
                },
              )
            : _isLoading
                ? const CustomLoader()
                : _showCoinsEarnedScreen
                    ? _CoinsEarned(
                        closeCoinsEarned: _closeCoinsEarned,
                        coins: _coinsEarned)
                    : BlocBuilder<InventoryBloc, InventoryState>(
                        builder: (context, inventoryState) {
                        final isLoading = inventoryState is InventoryStateLoaded
                            ? (inventoryState
                                        .data[ProductMainFeaturesEnum.rewind]
                                        ?.isLoadingOrFailed ==
                                    true ||
                                inventoryState
                                        .data[ProductMainFeaturesEnum.premium]
                                        ?.isLoadingOrFailed ==
                                    true)
                            : true;

                        if (question.isEmpty) {
                          return LoadingOverlay(
                            isLoading: _questionLoading || isLoading,
                            child: _questionAllAttempted(context),
                          );
                        }

                        return LoadingOverlay(
                            isLoading: _questionLoading || isLoading,
                            child: Scaffold(
                              backgroundColor: Colors.transparent,
                              body: PageView.builder(
                                controller: _contentPageController,
                                physics: const NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.vertical,
                                itemBuilder: (context, index) => _QuestionView(
                                    loadingToggle: toggleLoading,
                                    question: question[index],
                                    switchDuration: _switchDuration,
                                    curve: _curve,
                                    currQuestionNumber: index +
                                        1 +
                                        (totalQuestions - question.length),
                                    totalQuestionsCount: totalQuestions,
                                    nextQuestion: _nextQuestion,
                                    questionAttempted: questionAttempt,
                                    shuffleOptions: _shuffleOptions,
                                    selectedOpt: selectedOpt,
                                    isLastQuestion: (index +
                                            1 +
                                            (totalQuestions -
                                                question.length)) ==
                                        totalQuestions),
                                itemCount: totalQuestions,
                              ),
                            ));
                      }));
  }

  Widget _questionAllAttempted(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: _timeLeftNotifier,
        builder: (context, value, child) => value == null
            ? const SizedBox.shrink()
            : Scaffold(
                body: Center(
                child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/questions_lock.png',
                          height: 120.h,
                          width: 120.w,
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                        Text(
                          'play again!',
                          style: context.textTheme.headlineLarge?.copyWith(
                              color: context.tokens.contentPrimaryColor),
                        ),
                        SizedBox(height: 16.h),
                        Text('new poll starts in ${_formatDuration(value)}',
                            style: context.textTheme.labelLarge?.copyWith(
                                color: context.tokens.contentTertiaryColor)),
                        SizedBox(
                          height: 32.h,
                        ),
                        BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                          if (state is! AuthAuthenticated) {
                            return const SizedBox.shrink();
                          }
                          final User user = state.user;
                          if (Constants.instagramInstalled != true) {
                            Constants.questionEmptyShareInstagram = false;
                          }

                          if (Constants.questionEmptyShareInstagram != true) {
                            if ((user.inviteCount ?? 0) >=
                                Constants.lateInitTotalContactsInvite) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              children: [
                                Image.asset(
                                  'assets/images/decorative_bar.png',
                                  width: 264.w,
                                  height: 16.h,
                                ),
                                SizedBox(
                                  height: 32.h,
                                ),
                                // GradientButton.compactAndRounded(
                                //     text: 'invite friends',
                                //     prefixIcon: Image.asset(
                                //       'assets/images/iMessage.png',
                                //       height: 20.h,
                                //       width: 20.w,
                                //     ),
                                //     size: Size(320.w, 48.h),
                                //     defRadius: 8,
                                //     edgeInsets:
                                //         EdgeInsets.symmetric(horizontal: 20.w)
                                //             .copyWith(top: 2.h, bottom: 8.h),
                                //     onTap: () {
                                //       Navigator.pushNamed(
                                //           context, InviteScreen.id);
                                //     })
                                CustomButton(
                                    width: 320.w,
                                    height: 48.h,
                                    ontap: () {
                                      Navigator.pushNamed(
                                          context, InviteScreen.id,
                                          arguments: {
                                            'fromScreenId': QuestionsScreen.id,
                                            'functionOnSumbit': () {
                                              BlocProvider.of<QuestionsBloc>(
                                                      context)
                                                  .add(QuestionsInitial());
                                            }
                                          });
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          'assets/images/iMessage.png',
                                          height: 20.h,
                                          width: 20.w,
                                        ),
                                        SizedBox(
                                          width: 8.w,
                                        ),
                                        Text(
                                          'invite friends',
                                          style: context.textTheme.labelLarge
                                              ?.copyWith(
                                                  color: context
                                                      .tokens.staticWhite),
                                        )
                                      ],
                                    )),
                                SizedBox(
                                  height: 26.h,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Image.asset(
                                      'assets/images/toSkipWait.png',
                                      height: 32.h,
                                    )
                                  ],
                                )
                              ],
                            );
                          } else {
                            if ((user.shareCountYaps ?? 0) >=
                                Constants.yapShareCount) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              children: [
                                Image.asset(
                                  'assets/images/decorative_bar.png',
                                  width: 264.w,
                                  height: 16.h,
                                ),
                                SizedBox(
                                  height: 32.h,
                                ),
                                // GradientButton.compactAndRounded(
                                //     text: 'invite friends',
                                //     prefixIcon: Image.asset(
                                //       'assets/images/iMessage.png',
                                //       height: 20.h,
                                //       width: 20.w,
                                //     ),
                                //     size: Size(320.w, 48.h),
                                //     defRadius: 8,
                                //     edgeInsets:
                                //         EdgeInsets.symmetric(horizontal: 20.w)
                                //             .copyWith(top: 2.h, bottom: 8.h),
                                //     onTap: () {
                                //       Navigator.pushNamed(
                                //           context, InviteScreen.id);
                                //     })
                                CustomButton(
                                    width: 320.w,
                                    height: 48.h,
                                    ontap: () async {
                                      try {
                                        setState(() {
                                          _questionLoading = true;
                                        });
                                        final shareText = shareTextHandler(
                                            Random().nextInt(3) + 1,
                                            user!.phaseOfLife?.institution
                                                    ?.name ??
                                                Constants.yapInstiName);

                                        final inviteLinkCreated =
                                            await getInviteCardLink(
                                                Globals.getContext() ?? context,
                                                toUserShareName: '',
                                                userSharingName: user!.name,
                                                shareText: Constants
                                                    .embeddedTitleDeeplink,
                                                forNumberId: user.phoneNumber
                                                        .toString() +
                                                    Random.secure().toString(),
                                                cardType: Random().nextInt(3),
                                                initials: InitialsGenerator
                                                    .generateInitials(
                                                        user!.firstName!,
                                                        user!.lastName),
                                                gradientNum: user!.gradientNum,
                                                firstUserImage: null,
                                                secondUsrImageUrl:
                                                    user!.profilePic);

                                        final shareResponse =
                                            await ShareService().share(
                                                pageId:
                                                    'share-purpose_${QuestionsScreen.id}',
                                                resourceId: 01,
                                                text:
                                                    '$shareText\n$inviteLinkCreated',
                                                shareOnInstagramChat: true);

                                        Globals.mixpannel?.track(
                                            'share action taken',
                                            properties: {
                                              'from_screen': QuestionsScreen.id,
                                              'medium': shareResponse
                                                  .shareServiceResponse.raw,
                                              'status': shareResponse
                                                  .shareServiceResponse.status
                                                  .toString(),
                                              'sub_title': shareText
                                            });

                                        if (shareResponse.inventoryUpdate
                                                    ?.isNotEmpty ==
                                                true &&
                                            mounted) {
                                          BlocCache.getBloc<InventoryBloc>()
                                              .add(InventoryEventUpdate(
                                                  data: shareResponse
                                                      .inventoryUpdate!,
                                                  toAdd: true));
                                        }

                                        Future.delayed(
                                            Duration(
                                                milliseconds: Constants
                                                    .shareInstaQuestionLoadAfter),
                                            () {
                                          BlocProvider.of<QuestionsBloc>(
                                                  context)
                                              .add(QuestionsInitial());
                                        });
                                      } catch (_) {}
                                      setState(() {
                                        _questionLoading = false;
                                      });
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // Image.asset(
                                        //   'assets/images/insta_white_logo.png',
                                        //   height: 20.h,
                                        //   width: 20.w,
                                        // ),
                                        CustomImageHandler(
                                          fontSizeFor: 31,
                                          height: 20.h,
                                          width: 20.w,
                                          shape: BoxShape.rectangle,
                                          borderRadius: 0,
                                          imagePath:
                                              'assets/images/insta_white_trans_logo.png',
                                        ),
                                        SizedBox(
                                          width: 8.w,
                                        ),
                                        Text(
                                          Constants.bringYourFriendsTxt,
                                          style: context.textTheme.labelLarge
                                              ?.copyWith(
                                                  color: context
                                                      .tokens.staticWhite),
                                        )
                                      ],
                                    )),
                                SizedBox(
                                  height: 26.h,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Image.asset(
                                      'assets/images/toSkipWait.png',
                                      height: 32.h,
                                    )
                                  ],
                                )
                              ],
                            );
                          }
                        }),
                      ],
                    )),
              )));
  }

  @override
  bool get wantKeepAlive => true;
}

class _QuestionView extends StatelessWidget {
  const _QuestionView(
      {required this.question,
      required this.switchDuration,
      required this.curve,
      required this.currQuestionNumber,
      required this.totalQuestionsCount,
      required this.nextQuestion,
      required this.selectedOpt,
      required this.questionAttempted,
      required this.loadingToggle,
      required this.shuffleOptions,
      required this.isLastQuestion});

  final Question question;
  final Function(bool val) loadingToggle;
  final Duration switchDuration;
  final Curve curve;
  final int currQuestionNumber;
  final int totalQuestionsCount;
  final int? selectedOpt;
  final bool isLastQuestion;

  final void Function() nextQuestion;
  final void Function(
      {int? optionId,
      required int activityId,
      bool callNextQuestion}) questionAttempted;

  final void Function({required int activityId}) shuffleOptions;

  Widget _buildOption(BuildContext context,
      {required QuestionOption option, required int? selectedOpt}) {
    return GestureDetector(
        onTap: () =>
            questionAttempted(optionId: option.id, activityId: question.id),
        child: Opacity(
          opacity: selectedOpt != null
              ? option.id != selectedOpt
                  ? 0.3
                  : 1
              : 1,
          child: Container(
            height: 62.h,
            decoration: BoxDecoration(
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFFDADADA),
                  offset: Offset(0, 4),
                  blurRadius: 0,
                  spreadRadius: 0,
                  blurStyle: BlurStyle.inner,
                ),
              ],
              color: context.tokens.staticWhite,
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                // CustomCachedNetworkImage(
                //   url: option.imageUrl,
                //   name: option.name,
                //   padding: 0,
                //   isCircle: true,
                //   height: 36.h,
                //   width: 36.w,
                // ),
                CustomImageHandler(
                  fontSizeFor: 36,
                  width: 36.w,
                  height: 36.h,
                  imageUrl: option.imageUrl,
                  fullName: option.name,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    option.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      height: 0.h,
                      fontWeight: FontWeight.w500,
                      color: context.tokens.staticBlack,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  void sendYapDirectly(BuildContext context,
      {Product? sendYapToSomeoneProduct, String? questionPrompt}) async {
    if (sendYapToSomeoneProduct == null) {
      loadingToggle.call(true);
      final bloc = BlocCache.getBloc<ProductDetailsBloc>();

      if (bloc.state is ProductDetailsStateLoading) {
        await bloc.stream
            .firstWhere((ele) => ele is! ProductDetailsStateLoading);
      }

      sendYapToSomeoneProduct ??= (bloc.state as ProductDetailsStateLoaded)
          .products
          .cast<Product?>()
          .firstWhere(
            (ele) => ele?.id == Constants.sendYapDirectlyProductId,
            orElse: () => null,
          );

      loadingToggle.call(false);
    }

    if (sendYapToSomeoneProduct != null) {
      Navigator.pushNamed(Globals.getContext() ?? context, SendYapUserScreen.id,
          arguments: {
            'activityId': question.id,
            'funcToExec': () {
              questionAttempted(
                  activityId: question.id,
                  callNextQuestion: true,
                  optionId: null);
            },
            'fromPage': QuestionsScreen.id,
            'productType': ProductTypeEnum.coinTransaction.toString(),
            'product': sendYapToSomeoneProduct,
            'furtherScreensData': ShopScreenProductDataPage(
                quePage: ShopScreenProductDataDetails(
                  btnText: Constants.questionScreenToSendYapBtnText,
                  searchFieldPage:
                      Constants.questionScreenToSendYapsearchFieldPage,
                  subtitle: Constants.questionScreenToSendYapsubtitle,
                  title: Constants.questionScreenToSendYaptitle,
                ),
                friendsPage: ShopScreenProductDataDetails(
                  btnText: Constants.questionScreenToSendYapBtnText,
                  searchFieldPage:
                      Constants.questionScreenToSendYapsearchFieldPage,
                  subtitle: Constants.questionScreenToSendYapsubtitle,
                  title: Constants.questionScreenToSendYaptitle,
                )),
            'prompt': questionPrompt
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool shouldShowTooltip = Globals.consecutiveSkip >
            Constants.questionScreenTollTipAfterConsicutiveSkip &&
        Globals.maxToolTipShownTimes < Constants.maxToolTipShownTimes;

    if (shouldShowTooltip) {
      Globals.maxToolTipShownTimes += 1;
    }

    final productDetailsState = BlocCache.getBloc<ProductDetailsBloc>().state;
    Product? sendYapToSomeoneProduct;

    if (productDetailsState is! ProductDetailsStateLoaded) {
      (() async {
        final bloc = BlocCache.getBloc<ProductDetailsBloc>();
        await bloc.stream.firstWhere((ele) => ele is ProductDetailsStateLoaded);

        sendYapToSomeoneProduct ??= (bloc.state as ProductDetailsStateLoaded)
            .products
            .cast<Product?>()
            .firstWhere(
              (ele) => ele?.id == Constants.sendYapDirectlyProductId,
              orElse: () => null,
            );
      })();
    } else {
      sendYapToSomeoneProduct ??=
          productDetailsState.products.cast<Product?>().firstWhere(
                (ele) => ele?.id == Constants.sendYapDirectlyProductId,
                orElse: () => null,
              );
    }
    return GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.velocity.pixelsPerSecond.dy < 0) {
            Globals.mixpannel?.track('question screen swiped up');
            nextQuestion();
          }
        },
        child: Scaffold(
          backgroundColor: question.color,
          body: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                ).copyWith(
                  top: CenteredTabBar.getTopPadding(context),
                ),
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      backgroundColor:
                          context.tokens.staticWhite.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation(
                        context.tokens.staticWhite,
                      ),
                      value: currQuestionNumber / totalQuestionsCount,
                      borderRadius: BorderRadius.circular(99.r),
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      decoration: BoxDecoration(
                        color: context.tokens.staticWhite,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFFDADADA),
                            offset: Offset(0, 2),
                            blurRadius: 0,
                            spreadRadius: 0,
                            blurStyle: BlurStyle.inner,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                        ).copyWith(top: 2.h, bottom: 4.h),
                        child: Text(
                          '${currQuestionNumber.toString().padLeft(2, '0')}/${totalQuestionsCount.toString().padLeft(2, '0')}',
                          textAlign: TextAlign.center,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.tokens.staticBlack,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 56.h),
                    // Container(
                    //   height: 120,
                    //   width: 120,
                    //   color: Colors.black,
                    // ),
                    if (question.emoji != null)
                      Text(
                        question.emoji!,
                        style: const TextStyle(fontSize: 100),
                      ),

                    // CustomCachedNetworkImage(url: url)
                    if (question.imgUrl != null)
                      CustomImageHandler(
                        fontSizeFor: 120,
                        imageUrl: question.imgUrl,
                        width: 120,
                        height: 120,
                        shape: BoxShape.rectangle,
                      ),
                    // CustomCachedNetworkImage(
                    //   url: question.imgUrl,
                    //   isCircle: false,
                    //   width: 120,
                    //   height: 120,
                    // ),
                    SizedBox(height: 32.h),
                    SizedBox(
                      height: 125.h,
                      child: Text(
                        question.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineLarge?.copyWith(
                          color: context.tokens.staticWhite,
                        ),
                      ),
                    ),

                    // add padding until 420 px diff current screen size
                    // SizedBox(height: question.text.length > 32 ? 36.h : 68.h),
                    // SizedBox(
                    //   height: (420 - MediaQuery.of(context).size.height.h)
                    //       .clamp(0, 100), // Adjust 100 to your needs
                    // ),

                    Row(
                      children: [
                        Expanded(
                          child: _buildOption(context,
                              option: question.options[0],
                              selectedOpt: selectedOpt),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildOption(context,
                              option: question.options[1],
                              selectedOpt: selectedOpt),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOption(context,
                              option: question.options[2],
                              selectedOpt: selectedOpt),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildOption(context,
                              option: question.options[3],
                              selectedOpt: selectedOpt),
                        ),
                      ],
                    ),
                    SizedBox(height: 40.h),
                    if (selectedOpt == null) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (Constants.questionFlow ==
                                QuestionFlow.flow1) ...[
                              GestureDetector(
                                onTap: () =>
                                    {shuffleOptions(activityId: question.id)},
                                child: question.setNumber == 3
                                    ? SizedBox(
                                        height: 41.h,
                                        width: 97.w,
                                        child: Image.asset(
                                            'assets/images/yap_rewind_btn.png'),
                                      )
                                    : SizedBox(
                                        height: 41.h,
                                        width: 97.w,
                                        child: Image.asset(
                                            'assets/images/shuffle_img.png'),
                                      ),
                              ),
                              SizedBox(width: 48.w),
                              GestureDetector(
                                onTap: () => {
                                  questionAttempted(
                                      activityId: question.id,
                                      callNextQuestion: true,
                                      optionId: null)
                                },
                                child: SizedBox(
                                  height: 41.h,
                                  width: 97.w,
                                  child: Image.asset(
                                      'assets/images/yapRewind.png'),
                                ),
                              )
                            ] else if (Constants.questionFlow ==
                                QuestionFlow.flow2) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: () => {
                                      shuffleOptions(activityId: question.id)
                                    },
                                    child: question.setNumber == 3
                                        ? SizedBox(
                                            height: 41.h,
                                            width: 97.w,
                                            child: Image.asset(
                                                'assets/images/yap_rewind_btn.png'),
                                          )
                                        : SizedBox(
                                            height: 41.h,
                                            width: 97.w,
                                            child: Image.asset(
                                                'assets/images/shuffle_img.png'),
                                          ),
                                  ),
                                  SizedBox(width: 48.w),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      GestureDetector(
                                          onTap: () => {
                                                questionAttempted(
                                                    activityId: question.id,
                                                    callNextQuestion: true,
                                                    optionId: null)
                                              },
                                          child: SizedBox(
                                            height: 40.h,
                                            width: 40.w,
                                            child: Image.asset(
                                                'assets/images/skip_img.png'),
                                          )),
                                      SizedBox(
                                        width: 12.w,
                                      ),
                                      sendYapDirectlyIconWidget(context,
                                          sendYapToSomeoneProduct:
                                              sendYapToSomeoneProduct,
                                          questionPrompt: question.text),
                                    ],
                                  )
                                ],
                              )
                            ] else ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: () => {
                                      shuffleOptions(activityId: question.id)
                                    },
                                    child: question.setNumber == 3
                                        ? SizedBox(
                                            height: 41.h,
                                            width: 97.w,
                                            child: Image.asset(
                                                'assets/images/yap_rewind_btn.png'),
                                          )
                                        : SizedBox(
                                            height: 41.h,
                                            width: 97.w,
                                            child: Image.asset(
                                                'assets/images/shuffle_img.png'),
                                          ),
                                  ),
                                  SizedBox(width: 24.w),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      GestureDetector(
                                          onTap: () => {
                                                questionAttempted(
                                                    activityId: question.id,
                                                    callNextQuestion: true,
                                                    optionId: null)
                                              },
                                          child: SizedBox(
                                            height: 41.h,
                                            width: 97.w,
                                            child: Image.asset(
                                                'assets/images/yapRewind.png'),
                                          )),
                                      SizedBox(
                                        width: 12.w,
                                      ),
                                      sendYapDirectlyIconWidget(context,
                                          sendYapToSomeoneProduct:
                                              sendYapToSomeoneProduct,
                                          questionPrompt: question.text),
                                    ],
                                  )
                                ],
                              )
                            ]
                          ],
                        ),
                      )
                    ],
                    if (selectedOpt != null && !isLastQuestion) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Opacity(
                                opacity: 0.80,
                                child: Column(
                                  children: [
                                    CustomSvgIcon(
                                      'assets/icons/chevron-up-double.svg',
                                      width: 20.w,
                                      height: 20.h,
                                    ),
                                    Text(
                                      'swipe up to continue',
                                      style: context.textTheme.labelMedium
                                          ?.copyWith(
                                              color:
                                                  context.tokens.staticWhite),
                                    ),
                                  ],
                                ))
                          ],
                        ),
                      )
                    ],
                    if (selectedOpt != null && isLastQuestion) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  nextQuestion();
                                },
                                child: Image.asset(
                                  'assets/images/tap_to_continue.png',
                                  width: 130.w,
                                  height: 41.h,
                                ))
                          ],
                        ),
                      )
                    ]
                  ],
                ),
              ),
              if (Constants.sendYapToSomeoneQuestionScreen &&
                  Constants.questionFlow == QuestionFlow.flow1) ...[
                Positioned(
                  top: 130,
                  right: 30,
                  child: sendYapDirectlyIconWidget(context,
                      sendYapToSomeoneProduct: sendYapToSomeoneProduct,
                      questionPrompt: question.text),
                ),
                // if (shouldShowTooltip) ...[
                //   Positioned(
                //       top: 180.h,
                //       right: 30,
                //       child: Tooltip(
                //         padding: EdgeInsets.symmetric(
                //             horizontal: 8.w, vertical: 8.h),
                //         child: Text(Constants.toolTipStr,
                //             style: context.textTheme.labelSmall
                //                 ?.copyWith(color: const Color(0xff262626))),
                //       ))
                // ]
              ] else if (Constants.questionFlow == QuestionFlow.flow2) ...[
                // if (shouldShowTooltip) ...[
                //   Positioned(
                //       top: 380.h,
                //       right: 30,
                //       child: )
                // ]
              ]
            ],
          ),
        ));
  }

  BlocBuilder<dynamic, dynamic> sendYapDirectlyIconWidget(BuildContext context,
      {Product? sendYapToSomeoneProduct, String? questionPrompt}) {
    final productDetailsBloc = BlocCache.getBloc<ProductDetailsBloc>();

    double sendYapDirectlyPrice = Constants.SendYapDirectlyPrice;

    if (productDetailsBloc.state is! ProductDetailsStateLoaded) {
      (() async {
        await productDetailsBloc.stream
            .firstWhere((r) => r is ProductDetailsStateLoaded);
      })();
    } else {
      final sendYapDirectlyProduct =
          (productDetailsBloc.state as ProductDetailsStateLoaded)
              .products
              .cast<Product?>()
              .firstWhere(
                (ele) => ele?.id == Constants.sendYapToUserProductId,
                orElse: () => null,
              );
      sendYapDirectlyPrice =
          sendYapDirectlyProduct?.price ?? Constants.SendYapDirectlyPrice;
    }

    return BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
      return BlocBuilder<AuthBloc, AuthState>(
          builder: (authContext, authState) {
        if (state is! InventoryStateLoaded) {
          return const CustomLoader();
        }
        if ((state.data[ProductMainFeaturesEnum.coins]?.isLoadingOrFailed ==
            true)) {
          return const CustomLoader();
        }

        if (authState is! AuthAuthenticated) {
          return const CustomLoader();
        }

        final count = (authState.user.getTotalInviteCount(
            (state.data[ProductMainFeaturesEnum.coins]?.count ?? 0),
            sendYapDirectlyPrice));

        return SuperTooltip(
          controller: toolTipQuestionScreenController,
          arrowTipDistance: 30,
          content:
              Text(Constants.toolTipStr, style: context.textTheme.labelSmall),
          arrowLength: 8,
          borderColor: Colors.transparent,
          shadowColor: Colors.transparent,
          popupDirection: TooltipDirection.down,
          // barrierColor: Colors.transparent,
          hasShadow: false,
          showBarrier: false,
          showDropBoxFilter: false,
          hideTooltipOnTap: true,
          onShow: () {
            Future.delayed(
                Duration(milliseconds: Constants.toolTipDurationMilis), () {
              toolTipQuestionScreenController.hideTooltip();
            });
          },
          // hideTooltipOnBarrierTap: true,
          // hideTooltipOnTap: true,
          child: GestureDetector(
              onTap: () {
                sendYapDirectly(context,
                    sendYapToSomeoneProduct: sendYapToSomeoneProduct,
                    questionPrompt: questionPrompt);
              },
              onLongPress: () {
                toolTipQuestionScreenController.showTooltip();
              },
              child: Stack(
                children: [
                  SizedBox(
                    height: 50,
                    width: 50,
                    child: CustomImageHandler(
                      fontSizeFor: 31,
                      imagePath: 'assets/images/send_drip_to_someone.png',
                      width: 40.w,
                      height: 40.h,
                    ),
                  ),
                  if (count > 0)
                    Positioned(
                      bottom: -.5,
                      right: -0.5,
                      child: Container(
                        constraints: BoxConstraints(
                          minWidth: 14.w,
                          minHeight: 14.h,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xffDC2626),
                          shape: BoxShape.circle,
                          // borderRadius: BorderRadius.circular(120),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Center(
                            child: Text(
                              count.toString(),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: context
                                        .tokens.contentPrimaryInvertedColor,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    )
                ],
              )),
        );
      });
    });
  }
}

class _CoinsEarned extends StatelessWidget {
  _CoinsEarned({this.coins, required this.closeCoinsEarned});

  final int? coins;
  final void Function(bool open) closeCoinsEarned;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: CustomSvgIcon(
              'assets/icons/x-close.svg',
              height: 24.h,
              width: 24.w,
            ),
            onPressed: () {
              closeCoinsEarned(false);
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              height: 136.h,
            ),
            Image.asset(
              'assets/images/coins.png',
              height: 120.h,
              width: 120.w,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Text(
                'congratulations 🥳\nyou earned ${coins ?? 24} coins',
                style: context.textTheme.headlineLarge
                    ?.copyWith(color: context.tokens.contentPrimaryColor),
                textAlign: TextAlign.center, // Align text to center
              ),
            ),
            Text(
              'checkout the shop in your profile to cash out these coins.',
              style: context.textTheme.labelLarge
                  ?.copyWith(color: context.tokens.contentTertiaryColor),
              textAlign: TextAlign.center, // Align text to center
            ),
            SizedBox(height: 32.h),
            GradientButton.compactAndRounded(
                text: 'continue',
                size: Size(320.w, 48.h),
                defRadius: 8,
                edgeInsets: EdgeInsets.symmetric(horizontal: 20.w)
                    .copyWith(top: 2.h, bottom: 8.h),
                onTap: () {
                  closeCoinsEarned(false);
                })
          ],
        ),
      ),
    );
  }
}

void rewindbottomSheet(BuildContext context) {
  Globals.mixpannel?.track(
    'rewind bottom sheet opened',
  );
  final productState = BlocCache.getBloc<ProductDetailsBloc>().state;
  if (productState is! ProductDetailsStateLoaded) {
    return;
  }
  final Product? rewind = (productState as ProductDetailsStateLoaded)
      .products
      .cast<Product?>()
      .firstWhere(
        (ele) => ele?.productMainCategory == ProductMainFeaturesEnum.rewind,
        orElse: () => null,
      );

  final Product? premium = (productState as ProductDetailsStateLoaded)
      .products
      .cast<Product?>()
      .firstWhere(
        (ele) => ele?.productMainCategory == ProductMainFeaturesEnum.premium,
        orElse: () => null,
      );
  return CustomBottomSheet.show(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 362.81.h,
          child: Center(
            child: Column(
              children: [
                CustomImageHandler(
                  fontSizeFor: 31,
                  width: 134.w,
                  height: 113.h,
                  imagePath: 'assets/images/rewind_indi.png',
                ),
                Padding(
                  padding: EdgeInsets.symmetric(),
                  child: Column(
                    children: [
                      Text(
                        'get rewinds',
                        style: context.textTheme.labelLarge?.copyWith(
                            color: context.tokens.contentPrimaryColor),
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      Text(
                        'rewind is a premium feature',
                        style: context.textTheme.paragraphMedium?.copyWith(
                            color: context.tokens.contentTertiaryColor),
                      )
                    ],
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                    children: [
                      CustomButton(
                          width: 320.w,
                          height: 48.h,
                          ontap: () {
                            PurchaseService.instance.buyProduct(
                                PurchaseService
                                    .instance.productMap[rewind.refProductId]!,
                                rewind.productMainCategory);
                            Navigator.pop(context);
                          },
                          child: priceBuilder(
                              context,
                              rewind!.prefixPriceText,
                              rewind.price,
                              rewind.discountedPrice,
                              rewind.sufficPriceText,
                              context.textTheme.labelLarge?.copyWith(
                                  color: context.tokens.staticWhite))),
                      BlocBuilder<InventoryBloc, InventoryState>(
                          builder: (context, state) {
                        if (state is InventoryStateLoaded &&
                            state.data[ProductMainFeaturesEnum.premium]
                                    ?.isLoadingOrFailed !=
                                true) {
                          return Column(
                            children: [
                              SizedBox(
                                height: 16.h,
                              ),
                              CustomImageHandler(
                                fontSizeFor: 32,
                                imagePath: 'assets/images/decorative_bar.png',
                                width: 264.w,
                                height: 16.h,
                              ),
                              SizedBox(
                                height: 16.h,
                              ),
                              // InkWell(
                              //     onTap: () {
                              //       // buyProduct(premium!);
                              //       PurchaseService.instance.buyProduct(
                              //           PurchaseService.instance
                              //               .productMap[premium!.refProductId]!,
                              //           premium.productMainCategory);
                              //       Navigator.pop(context);
                              //     },
                              //     child: Container(
                              //       width: 93.w,
                              //       height: 32.h,
                              //       padding: const EdgeInsets.symmetric(
                              //           horizontal: 10, vertical: 8),
                              //       decoration: ShapeDecoration(
                              //         color: Colors.black,
                              //         shape: RoundedRectangleBorder(
                              //           side: BorderSide(width: 0.40),
                              //           borderRadius: BorderRadius.circular(52),
                              //         ),
                              //       ),
                              //       child: Center(
                              //           child: ),
                              //     )),

                              CustomButton(
                                  ontap: () {
                                    premiumExplanerPopup(
                                        context, premium!, false,
                                        func: () async {
                                      PurchaseService.instance.buyProduct(
                                          PurchaseService.instance.productMap[
                                              premium!.refProductId]!,
                                          premium.productMainCategory);
                                      Navigator.pop(context);
                                    });
                                  },
                                  width: 320.w,
                                  height: 48.h,
                                  gradientColors: [
                                    Color(0xff222222),
                                    Color(0xff000000)
                                  ],
                                  child: GradientText(
                                    'get premium',
                                    gradient: const LinearGradient(colors: [
                                      Color(0xFFF4D35E),
                                      Color(0xFFD68814)
                                    ]),
                                    style: context.textTheme.labelXLarge,
                                  )),
                            ],
                          );
                        }
                        return SizedBox.shrink();
                      })
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      });
}
