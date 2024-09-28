import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yap/features/home/invite/models/invite_screen.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/image_handler.dart';

class InviteScreenFinal extends StatefulWidget {
  InviteScreenFinal(
      {super.key,
      required this.functionOnSumbit,
      required this.alreadyInvited,
      this.finalBtnStr,
      required this.inviteScreenDataPage});

  static const id = 'InviteScreenFinal';

  final VoidCallback functionOnSumbit;
  final String? finalBtnStr;
  final List<YapContact> alreadyInvited;
  final InviteScreenData inviteScreenDataPage;

  @override
  State<InviteScreenFinal> createState() => _InviteScreenFinalState();
}

class _InviteScreenFinalState extends State<InviteScreenFinal> {
  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(Globals.getContext()!).tokens.staticWhite,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor:
            Theme.of(Globals.getContext()!).tokens.staticWhite,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    Globals.mixpannel?.track(
      'invite final page landed',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: context.tokens.staticBlack,
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarBrightness: Brightness.dark,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: context.tokens.staticBlack,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          centerTitle: false,
          title: Text(
            widget.inviteScreenDataPage.pageTitle,
            style: context.textTheme.labelXLarge?.copyWith(
              color: context.tokens.staticWhite,
            ),
          ),
          leading: BackButton(color: context.tokens.staticWhite),
          shape: const UnderlineInputBorder(
            borderSide: BorderSide(width: 1, color: Color(0xFF333333)),
          ),
          titleSpacing: 0,
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
                child: Column(
                  children: [
                    GradientText(
                      widget.inviteScreenDataPage.title1FinalPage,
                      style: GoogleFonts.instrumentSerif().copyWith(
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.50,
                          height: 1.h),
                      alignCenter: true,
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFF4D35E),
                          Color(0xFFFF7B07),
                        ],
                      ),
                    ),
                    if (widget.inviteScreenDataPage.title2FinalPage != null)
                      GradientText(
                        widget.inviteScreenDataPage.title2FinalPage!,
                        style: GoogleFonts.instrumentSerif().copyWith(
                          fontSize: 36.sp,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.50,
                        ),
                        alignCenter: true,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF7B07), Color(0xFFF4D35E)],
                        ),
                      ),
                  ],
                )),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    widget.inviteScreenDataPage.totalInvites,
                    (index) => Row(
                          children: [
                            Container(
                              width: 76.w,
                              height: 119.h,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  if (index < widget.alreadyInvited.length) ...[
                                    CustomImageHandler(
                                      fontSizeFor: 76,
                                      width: 76.w,
                                      height: 76.h,
                                      fullName: widget
                                          .alreadyInvited[index].displayName,
                                      imageBuffer:
                                          widget.alreadyInvited[index].photo,
                                    ),
                                  ] else ...[
                                    CustomSvgIcon(
                                      'assets/icons/invite_friends.svg',
                                      height: 76.h,
                                      width: 76.w,
                                    )
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    index < widget.alreadyInvited.length
                                        ? widget
                                            .alreadyInvited[index].displayName
                                        : 'no friends\ninvited yet',
                                    style: context.textTheme.paragraphSmall
                                        ?.copyWith(
                                      color: const Color(0xFFD4D4D4),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            if (index != widget.alreadyInvited.length - 1)
                              SizedBox(
                                width: 24.w,
                              )
                          ],
                        )
                    //  Row(
                    //       mainAxisAlignment: MainAxisAlignment.center,
                    //       crossAxisAlignment: CrossAxisAlignment.center,
                    //       children: [
                    //         Column(
                    //           mainAxisAlignment: MainAxisAlignment.center,
                    //           children: [
                    //             if (index < widget.alreadyInvited.length) ...[
                    //               CustomImageHandler(
                    //                 fontSizeFor: 76,
                    //                 width: 76.w,
                    //                 height: 76.h,
                    //                 fullName: widget
                    //                     .alreadyInvited[index].displayName,
                    //                 imageBuffer:
                    //                     widget.alreadyInvited[index].photo,
                    //               ),
                    //               //   Image(
                    //               //     image: MemoryImage(widget
                    //               //         .alreadyInvited[index].photo!),
                    //               //     height: 76.h,
                    //               //     width: 76.w,
                    //               //   )
                    //               // else
                    //               //   CustomCachedNetworkImage(
                    //               //     url: null,
                    //               //     name: widget
                    //               //         .alreadyInvited[index].displayName,
                    //               //     isCircle: true,
                    //               //     padding: 2,
                    //               //     height: 76.h,
                    //               //     width: 76.w,
                    //               //   )
                    //             ] else ...[
                    //               CustomSvgIcon(
                    //                 'assets/icons/invite_friends.svg',
                    //                 height: 76.h,
                    //                 width: 76.w,
                    //               )
                    //             ],
                    //             const SizedBox(height: 6),
                    //             Text(
                    //               index < widget.alreadyInvited.length
                    //                   ? widget.alreadyInvited[index].displayName
                    //                   : 'no friends\ninvited yet',
                    //               style: context.textTheme.paragraphSmall
                    //                   ?.copyWith(
                    //                 color: const Color(0xFFD4D4D4),
                    //               ),
                    //             )
                    //           ],
                    //         ),
                    //         SizedBox(
                    //             // width: 24.w,
                    //             )
                    //       ],
                    //     )
                    ),
              ),
            )
          ],
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(vertical: 25.h, horizontal: 20.w),
          // child: GradientButton.compactAndRounded(
          //   text: widget.finalBtnStr ??
          //       widget.inviteScreenDataPage.finalPageBtnTxt,
          //   onTap: () async {
          //     widget.functionOnSumbit.call();
          //     Navigator.pop(context);
          //     if (Navigator.canPop(context)) {
          //       Navigator.pop(context);
          //     }
          //   },
          //   size: Size(320.w, 48.h),
          //   defRadius: 8,
          //   applyGradient: true,
          // ),
          child: CustomButton(
            ontap: () {
              widget.functionOnSumbit.call();
              Navigator.pop(context);
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            width: 320.w,
            height: 48.h,
            child: Text(
              widget.finalBtnStr ?? widget.inviteScreenDataPage.finalPageBtnTxt,
              style: context.textTheme.labelLarge
                  ?.copyWith(color: context.tokens.staticWhite),
            ),
          ),
        ));
  }
}
