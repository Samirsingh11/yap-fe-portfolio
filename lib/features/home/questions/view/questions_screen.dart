import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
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
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/globals.dart';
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

      Globals.currQuestionIndex = (Globals.currQuestionIndex ?? 0) + 1;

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
                      .add(Duration(minutes: 2)));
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
                    : question.isEmpty
                        ? _questionAllAttempted(context)
                        : BlocBuilder<InventoryBloc, InventoryState>(
                            builder: (context, inventoryState) {
                            final isLoading = inventoryState
                                    is InventoryStateLoaded
                                ? (inventoryState
                                            .data[
                                                ProductMainFeaturesEnum.rewind]
                                            ?.isLoadingOrFailed ==
                                        true ||
                                    inventoryState
                                            .data[
                                                ProductMainFeaturesEnum.premium]
                                            ?.isLoadingOrFailed ==
                                        true)
                                : true;

                            return LoadingOverlay(
                                isLoading: _questionLoading || isLoading,
                                child: Scaffold(
                                  backgroundColor: Colors.transparent,
                                  body: PageView.builder(
                                    controller: _contentPageController,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    scrollDirection: Axis.vertical,
                                    itemBuilder: (context, index) =>
                                        _QuestionView(
                                            loadingToggle: toggleLoading,
                                            question: question[index],
                                            switchDuration: _switchDuration,
                                            curve: _curve,
                                            currQuestionNumber: index +
                                                1 +
                                                (totalQuestions -
                                                    question.length),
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
                            return SizedBox.shrink();
                          }
                          final User user = state.user;
                          if ((user.inviteCount ?? 0) >=
                              Constants.lateInitTotalContactsInvite) {
                            return SizedBox.shrink();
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                                color:
                                                    context.tokens.staticWhite),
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

  @override
  Widget build(BuildContext context) {
    final productDetailsBloc = BlocCache.getBloc<ProductDetailsBloc>().state;
    Product? sendYapToSomeoneProduct;

    if (productDetailsBloc is! ProductDetailsStateLoaded) {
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
          productDetailsBloc.products.cast<Product?>().firstWhere(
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
                                child:
                                    Image.asset('assets/images/yapRewind.png'),
                              ),
                            )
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
              if (Constants.sendYapToSomeoneQuestionScreen)
                Positioned(
                  top: 130,
                  right: 30,
                  child: GestureDetector(
                    onTap: () async {
                      if (sendYapToSomeoneProduct == null) {
                        loadingToggle.call(true);
                        final bloc = BlocCache.getBloc<ProductDetailsBloc>();
                        await bloc.stream.firstWhere(
                            (ele) => ele is ProductDetailsStateLoaded);

                        sendYapToSomeoneProduct ??= (bloc.state
                                as ProductDetailsStateLoaded)
                            .products
                            .cast<Product?>()
                            .firstWhere(
                              (ele) =>
                                  ele?.id == Constants.sendYapDirectlyProductId,
                              orElse: () => null,
                            );

                        loadingToggle.call(false);
                      }
                      if (sendYapToSomeoneProduct != null) {
                        Navigator.pushNamed(Globals.getContext() ?? context,
                            SendYapUserScreen.id,
                            arguments: {
                              'activityId': question.id,
                              'funcToExec': () {
                                questionAttempted(
                                    activityId: question.id,
                                    callNextQuestion: true,
                                    optionId: null);
                              },
                              'fromPage': QuestionsScreen.id,
                              'productType':
                                  ProductTypeEnum.coinTransaction.toString(),
                              'product': sendYapToSomeoneProduct,
                              'furtherScreensData': ShopScreenProductDataPage(
                                  quePage: ShopScreenProductDataDetails(
                                    btnText: Constants
                                        .questionScreenToSendYapBtnText,
                                    searchFieldPage: Constants
                                        .questionScreenToSendYapsearchFieldPage,
                                    subtitle: Constants
                                        .questionScreenToSendYapsubtitle,
                                    title:
                                        Constants.questionScreenToSendYaptitle,
                                  ),
                                  friendsPage: ShopScreenProductDataDetails(
                                    btnText: Constants
                                        .questionScreenToSendYapBtnText,
                                    searchFieldPage: Constants
                                        .questionScreenToSendYapsearchFieldPage,
                                    subtitle: Constants
                                        .questionScreenToSendYapsubtitle,
                                    title:
                                        Constants.questionScreenToSendYaptitle,
                                  )),
                            });
                      }
                    },
                    child: CustomImageHandler(
                      fontSizeFor: 31,
                      imagePath: 'assets/images/send_drip_to_someone.png',
                      width: 40.w,
                      height: 40.h,
                    ),
                  ),
                ),
            ],
          ),
        ));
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
