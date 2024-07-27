import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:social_share/social_share.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';

class InboxQuestionView extends StatelessWidget {
  static const String id = 'InboxQuestionView';

  const InboxQuestionView({
    required this.data,
  });

  final InboxQuestion data;

  Widget _buildOption(BuildContext context,
      {required InboxQuestionOption option, required int? selectedOpt}) {
    final isNotVisible = option.type == 'contact' ? true : false;
    return isNotVisible
        ? Image.asset(
            'assets/images/option_hidden.png',
            width: 154.w,
            height: 60.h,
          )
        : Opacity(
            opacity: 1,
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
                  await Share.share(
                    'Hey, check out my yap app!',
                    sharePositionOrigin: Rect.fromLTWH(0, 0, 1.sw, 0.4.sh),
                  );
                },
                child: Ink(
                  width: 97.w,
                  height: 37.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w)
                      .copyWith(top: 8.h, bottom: 10.h),
                  decoration: BoxDecoration(
                    color: Color(0xFF161616),
                    borderRadius: BorderRadius.circular(38),
                  ),
                  child: Row(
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
                        style: context.textTheme.paragraphMedium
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
              SizedBox(height: 37.h),
              Text(
                data.title!,
                style: context.textTheme.headlineMedium
                    ?.copyWith(color: Color(0xFFFFFFFF)),
              ),
              SizedBox(height: 17.h),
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
                isCircle: false,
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
                        option: data.options[0], selectedOpt: data.selectedIdx),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildOption(context,
                        option: data.options[1], selectedOpt: data.selectedIdx),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: _buildOption(context,
                        option: data.options[2], selectedOpt: data.selectedIdx),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildOption(context,
                        option: data.options[3], selectedOpt: data.selectedIdx),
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
                // print('dd');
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
                        // Text(
                        //   '5 hints remaining',
                        //   style: context.textTheme.paragraphSmall?.copyWith(
                        //       color:
                        //           context.tokens.staticWhite.withOpacity(0.60)),
                        // ),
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
