import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:social_share/social_share.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/price_builder.dart';

class InboxQuestionView extends StatelessWidget {
  static const String id = 'InboxQuestionView';

  const InboxQuestionView({
    required this.data,
  });

  final InboxQuestion data;

  Widget _buildOption(BuildContext context,
      {required InboxQuestionOption option, required bool? selectedOpt}) {
    final isNotVisible = option.type == 'contact' ? true : false;
    return isNotVisible
        ? Image.asset(
            'assets/images/option_hidden.png',
            width: 154.w,
            height: 60.h,
          )
        : Opacity(
            opacity: selectedOpt != true ? 0.3 : 1,
            child: Container(
              height: 60.h,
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
                  CustomCachedNetworkImage(
                    url: option.imageUrl,
                    name: option.name,
                    padding: 0,
                    isCircle: true,
                    height: 36.h,
                    width: 36.w,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      option.name!,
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
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.amber,
        appBar: AppBar(
          toolbarHeight: 52.h,
          leading: Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              iconSize: 24.h,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
          actions: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(38),
                onTap: () async {
                  // await Share.share(
                  //   'Hey, check out my yap app!',
                  //   sharePositionOrigin: Rect.fromLTWH(0, 0, 1.sw, 0.4.sh),
                  // );
                  ShareService().share(
                    pageId: InboxQuestionView.id,
                    resourceId: data.id,
                    text: 'checkout this yap!',
                  );
                },
                child: Ink(
                  width: 97.w,
                  height: 38.h,
                  // padding: EdgeInsets.symmetric(horizontal: 16.w)
                  //     .copyWith(top: 8.h, bottom: 10.h),
                  decoration: BoxDecoration(
                    color: Color(0xFF161616),
                    borderRadius: BorderRadius.circular(38),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/share.png',
                        height: 16.h,
                        width: 16.w,
                      ),
                      SizedBox(
                        width: 6.w,
                      ),
                      Text(
                        'share',
                        style: context.textTheme.labelLarge
                            ?.copyWith(color: const Color(0xFFFFFFFF)),
                      )
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 20.w,
            )
          ],
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20.w,
          ).copyWith(
            top: 0,
          ),
          child: Column(
            children: [
              SizedBox(height: 36.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 28.h,
                    width: 28.w,
                    child: Image.asset(data.attempterGender.inboxAssetPath),
                  ),
                  SizedBox(
                    width: 8.w,
                  ),
                  Text(
                    data.title!,
                    style: context.textTheme.paragraphLarge
                        ?.copyWith(color: Colors.white),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              // Container(
              //   height: 120,
              //   width: 120,
              //   color: Colors.black,
              // ),
              // EmojiBuilder(
              //   emoji: question.emoji!,
              //   height: (Platform.isIOS ? 120 : 100).r,
              // ),
              // CustomCachedNetworkImage(url: url)
              CustomCachedNetworkImage(
                url: data.imageUrl,
                width: 120.w,
                height: 120.h,
              ),
              SizedBox(height: 32.h),
              SizedBox(
                height: 125.h,
                child: Text(
                  data.prompt,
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
                        option: data.options[0],
                        selectedOpt: data.selectedIdx == 0),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildOption(context,
                        option: data.options[1],
                        selectedOpt: data.selectedIdx == 1),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: _buildOption(context,
                        option: data.options[2],
                        selectedOpt: data.selectedIdx == 2),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildOption(context,
                        option: data.options[3],
                        selectedOpt: data.selectedIdx == 3),
                  ),
                ],
              ),
              SizedBox(height: 69.h),

              // if (selectedOpt == null) ...[
              //   Padding(
              //     padding: EdgeInsets.symmetric(horizontal: 20.w),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         GestureDetector(
              //           onTap: () => {shuffleOptions(activityId: question.id)},
              //           child: SizedBox(
              //             height: 41.h,
              //             width: 97.w,
              //             child: Image.asset('assets/images/shuffle_img.png'),
              //           ),
              //         ),
              //         SizedBox(width: 48.w),
              //         GestureDetector(
              //           onTap: () => {
              //             questionAttempted(
              //                 activityId: question.id,
              //                 callNextQuestion: true,
              //                 optionId: null)
              //           },
              //           child: SizedBox(
              //             height: 41.h,
              //             width: 97.w,
              //             child: Image.asset('assets/images/yapRewind.png'),
              //           ),
              //         )
              //       ],
              //     ),
              //   )
              // ],
              // if (selectedOpt != null && !isLastQuestion) ...[
              //   Padding(
              //     padding: EdgeInsets.symmetric(horizontal: 20.w),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         Opacity(
              //             opacity: 0.80,
              //             child: Column(
              //               children: [
              //                 CustomSvgIcon(
              //                   'assets/icons/chevron-up-double.svg',
              //                   width: 20.w,
              //                   height: 20.h,
              //                 ),
              //                 Text(
              //                   'swipe up to continue',
              //                   style: context.textTheme.labelMedium
              //                       ?.copyWith(color: context.tokens.staticWhite),
              //                 ),
              //               ],
              //             ))
              //       ],
              //     ),
              //   )
              // ],
              // if (selectedOpt != null && isLastQuestion) ...[
              //   Padding(
              //     padding: EdgeInsets.symmetric(horizontal: 20.w),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         GestureDetector(
              //             onTap: () {
              //               nextQuestion();
              //             },
              //             child: Image.asset(
              //               'assets/images/tap_to_continue.png',
              //               width: 130.w,
              //               height: 41.h,
              //             ))
              //       ],
              //     ),
              //   )
              // ]
            ],
          ),
        ),
        bottomNavigationBar: Material(
          color: Colors.black,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: InkWell(
              onTap: () {
                // questionButtomSheet(context);
              },
              borderRadius: BorderRadius.circular(200.r),
              child: Ink(
                width: 320.w,
                height: 54.h,
                decoration: BoxDecoration(
                  color: Color(0xFF333333),
                  borderRadius: BorderRadius.circular(200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/inboxLock.png',
                      height: 32.h,
                      width: 32.w,
                    ),
                    SizedBox(
                      width: 12.w,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'see who sent it',
                          style: context.textTheme.labelLarge
                              ?.copyWith(color: context.tokens.staticWhite),
                        ),
                        BlocBuilder<InventoryBloc, InventoryState>(
                            builder: (context, state) {
                          if (state is! InventoryStateLoaded ||
                              state.data[ProductMainFeaturesEnum.hint]
                                      ?.isValid !=
                                  true)
                            return SizedBox.shrink();
                          else
                            return Text(
                              '${state.data[ProductMainFeaturesEnum.hint]} hints remaining',
                              style: context.textTheme.paragraphSmall?.copyWith(
                                  color: context.tokens.staticWhite
                                      .withOpacity(0.60)),
                            );
                        })
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}

void questionButtomSheet(BuildContext context, InboxQuestion question) {
  final ProductDetailsState productState =
      (BlocProvider.of<ProductDetailsBloc>(context).state);

  if (productState is! ProductDetailsStateLoaded) {
    BlocProvider.of<ProductDetailsBloc>(context).add(ProductDetailsEventInit());
  }

  // final Product? reveal = widget.products.cast<Product?>().firstWhere(
  // (ele) => ele?.productMainCategory == ProductMainFeaturesEnum.coins,
  // orElse: () => null,
  // );

  final User user =
      (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated).user;
  final bool shouldInvite =
      (user.inviteCount ?? 0) < Constants.totalContactsInvite &&
          question.toInvite == true;
  CustomBottomSheet.show(
      context: context,
      builder: (context) {
        return BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, state) {
          if (state is! InventoryStateLoaded) {
            return const CustomLoader();
          }
          return Column(
            children: [
              if (question.hintRevealed == null) ...[
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'get hints',
                        style: context.textTheme.labelLarge?.copyWith(
                            color: context.tokens.contentPrimaryColor),
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      Text(
                        'you\'ve used all your hints for this week',
                        style: context.textTheme.paragraphMedium?.copyWith(
                            color: context.tokens.contentTertiaryColor),
                      )
                    ],
                  ),
                )
              ],
              if (question.hintRevealed != null) ...[
                SizedBox(height: 20.h),
                Container(
                    width: 84.w,
                    height: 84.h,
                    padding: const EdgeInsets.all(14),
                    decoration: ShapeDecoration(
                      color: const Color(0xFFF5F5F5),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                            width: 1, color: Color(0xFFE3E3E3)),
                        borderRadius: BorderRadius.circular(200),
                      ),
                    ),
                    child: Image.asset('assets/images/reveal_emoji.png')),
                SizedBox(height: 20.h),
                Text(
                  'the first letter in their name is...',
                  style: TextStyle(
                      fontFamily: 'Visby Round CF',
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                      height: 0.66.h),
                ),
                SizedBox(
                  height: 12.h,
                ),
                Text(
                  question.hintRevealed!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF007BFF),
                    fontSize: 70.sp,
                    fontFamily: 'Visby Round CF',
                    fontWeight: FontWeight.w700,
                    height: 1.h,
                  ),
                ),
                SizedBox(
                  height: 20.h,
                ),
                if (state.data[ProductMainFeaturesEnum.reveal]?.isValid !=
                    true) ...[
                  SizedBox(
                    height: 2.h,
                  ),
                  BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
                      builder: (productContext, productState) {
                    if (productState is! ProductDetailsStateLoaded)
                      return CustomLoader();

                    final revealProduct =
                        productState.products.cast<Product?>().firstWhere(
                              (ele) =>
                                  ele?.productMainCategory ==
                                  ProductMainFeaturesEnum.reveal,
                              orElse: () => null,
                            );
                    if (revealProduct == null) {
                      return SizedBox.shrink();
                    }
                    return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            Container(
                              width: 320.w,
                              height: 48.h,
                              padding: const EdgeInsets.only(
                                  top: 6, left: 43, right: 43, bottom: 8),
                              decoration: ShapeDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment(0.00, -1.00),
                                  end: Alignment(0, 1),
                                  colors: [
                                    Color(0xFF427DFF),
                                    Color(0xFF2F1EF3)
                                  ],
                                ),
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1, color: Color(0xFF2A5FDF)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: priceBuilder(
                                  context,
                                  revealProduct.prefixPriceText,
                                  revealProduct.price,
                                  revealProduct.discountedPrice,
                                  revealProduct.sufficPriceText),
                            ),
                            if (state.data[ProductMainFeaturesEnum.premium]
                                    ?.isValid ==
                                true) ...[
                              SizedBox(
                                height: 8.h,
                              ),
                              Text(
                                'you\'ve used all your free reveals for this week',
                                style: TextStyle(
                                    fontFamily: 'Visby Round CF',
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                    height: 0.86.h),
                              )
                            ]
                          ],
                        ));
                  })
                ],
                if (state.data[ProductMainFeaturesEnum.reveal]?.isValid ==
                        true &&
                    !shouldInvite) ...[
                  Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
                    child: Container(
                        child: Column(
                      children: [
                        Container(
                            width: 320.w,
                            height: 48.h,
                            padding: const EdgeInsets.only(
                                top: 6, left: 43, right: 43, bottom: 8),
                            decoration: ShapeDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment(0.00, -1.00),
                                end: Alignment(0, 1),
                                colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                              ),
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xFF2A5FDF)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'reveal full name',
                              style: context.textTheme.labelLarge
                                  ?.copyWith(color: context.tokens.staticWhite),
                            ))
                      ],
                    )),
                  )
                ]
              ],
              if (state.data[ProductMainFeaturesEnum.reveal]?.isValid == true &&
                  !shouldInvite) ...[
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'you have ${(state.data[ProductMainFeaturesEnum.reveal]?.count ?? 0)} ${(state.data[ProductMainFeaturesEnum.reveal]?.count ?? 0) > 1 ? 'reveals' : 'reveal'} left',
                        style: TextStyle(
                            fontFamily: 'Visby Round CF',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            height: 0.84.h),
                      ),
                      SizedBox(
                        width: 12.w,
                      ),
                      if (state
                              .data[ProductMainFeaturesEnum.premium]?.isValid !=
                          true)
                        Container(
                          width: 93,
                          height: 30,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: ShapeDecoration(
                            color: Colors.black,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(width: 0.40),
                              borderRadius: BorderRadius.circular(52),
                            ),
                          ),
                          child: GradientText(
                            'get premium',
                            gradient: const LinearGradient(
                                colors: [Color(0xFFF4D35E), Color(0xFFD68814)]),
                          ),
                        )
                    ],
                  ),
                )
              ],
              if (state.data[ProductMainFeaturesEnum.reveal]?.isValid != true &&
                  state.data[ProductMainFeaturesEnum.premium]?.isValid !=
                      true &&
                  !shouldInvite) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 16.h,
                      ),
                      Image.asset(
                        'assets/images/decorative_bar.png',
                        height: 16.h,
                      ),
                      SizedBox(
                        height: 16.h,
                      ),
                      Container(
                        width: 320.w,
                        height: 48.h,
                        padding: const EdgeInsets.only(
                            top: 6, left: 43, right: 43, bottom: 8),
                        decoration: ShapeDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment(0.00, -1.00),
                            end: Alignment(0, 1),
                            colors: [Color(0xFF222222), Colors.black],
                          ),
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                                width: 1, color: Color(0xFF484848)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: GradientText(
                          'get premium',
                          gradient: const LinearGradient(
                              colors: [Color(0xFFF4D35E), Color(0xFFD68814)]),
                        ),
                      ),
                      SizedBox(
                        height: 24.h,
                      )
                    ],
                  ),
                )
              ],
              if (shouldInvite) ...[
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Container(
                    width: 320.w,
                    height: 48.h,
                    padding: const EdgeInsets.only(
                        top: 6, left: 20, right: 20, bottom: 8),
                    decoration: ShapeDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment(0.00, -1.00),
                        end: Alignment(0, 1),
                        colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                      ),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                            width: 1, color: Color(0xFF394BF9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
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
                          'invite friends to reveal name',
                          style: context.textTheme.labelLarge
                              ?.copyWith(color: context.tokens.staticWhite),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 16.h,
                )
              ]
            ],
          );
        });
      });
}
