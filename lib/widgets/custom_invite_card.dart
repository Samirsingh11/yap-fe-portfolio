import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/widgets/image_handler.dart';

Widget InviteProfilePersonalCard(BuildContext context,
    {required String title,
    required String initials,
    required String subTitle,
    required String? imageUrl,
    required String imgSubtitle,
    required int initialsGradient}) {
  return MediaQuery(
      data: const MediaQueryData(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Stack(
              fit: StackFit
                  .expand, // This ensures the stack takes full width and height
              children: [
                Transform.scale(
                  scale: 5.5,
                  child: ClipRect(
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Color(000000).withOpacity(0.4),
                        BlendMode.srcATop,
                      ),
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 11, sigmaY: 11),
                        child: CustomImageHandler(
                          fontSizeFor: 200,
                          width: 200,
                          height: 200,
                          shape: BoxShape.rectangle,
                          initials: initials,
                          initialsUpPaddingMultiplier: 38.89 / 200,
                          gradientNum: initialsGradient,
                          imageUrl: imageUrl,
                          initialsTextStyle: TextStyle(
                            fontFamily: 'Kalam',
                            fontSize: 88.89,
                            fontWeight: FontWeight.w700,
                            color: context.tokens.staticWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (true)
                  Center(
                    // This centers the content vertically
                    child: Container(
                      // This ensures the content takes full width
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                                fontFamily: 'Visby Round CF',
                                fontSize: 40,
                                fontWeight: FontWeight.w600,
                                height: 40 / 48,
                                color: Color(0xffFFFFFF),
                                shadows: [
                                  BoxShadow(
                                    offset: Offset(0, 1.54),
                                    color: Color(0xff000000).withOpacity(0.25),
                                    blurRadius: 1.54,
                                    spreadRadius: 0,
                                  ),
                                ]),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16),
                          Text(
                            subTitle,
                            style: TextStyle(
                                fontFamily: 'Visby Round CF',
                                fontSize: 28,
                                fontWeight: FontWeight.w600,
                                height: 28 / 32,
                                color: Color(0xffFFFFFF),
                                shadows: [
                                  BoxShadow(
                                      offset: Offset(0, 1.54),
                                      color:
                                          Color(0xff000000).withOpacity(0.25),
                                      blurRadius: 1.54,
                                      spreadRadius: 0)
                                ]),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 48),
                          CustomImageHandler(
                            fontSizeFor: 200,
                            width: 200,
                            height: 200,
                            initials: initials,
                            gradientNum: initialsGradient,
                            initialsUpPaddingMultiplier: 50 / 200,
                            imageUrl: imageUrl,
                            initialsTextStyle: TextStyle(
                              fontFamily: 'Kalam',
                              fontSize: 88.89,
                              fontWeight: FontWeight.w700,
                              color: context.tokens.staticWhite,
                            ),
                          ),
                          SizedBox(height: 24),
                          Text(
                            imgSubtitle,
                            style: TextStyle(
                              fontFamily: 'Visby Round CF',
                              fontSize: 40,
                              color: Color(0xffFFFFFF),
                              fontWeight: FontWeight.w600,
                              height: 40 / 48,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ));
}

Widget InviteProfileQeCard(BuildContext context, {required String title}) {
  return MediaQuery(
      data: const MediaQueryData(),
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
              body: Center(
            child: Container(
                width: 386.w,
                height: 440.h,
                child: Stack(
                  children: [
                    Positioned.fill(
                        child: CustomImageHandler(
                      fontSizeFor: 31,
                      width: 386.w,
                      height: 440.h,
                      shape: BoxShape.rectangle,
                      imagePath: 'assets/images/qr.png',
                      imageUrl: Constants.qrImageLInk,
                    )),
                    Positioned(
                        bottom: 50,
                        right: 0,
                        left: 0,
                        child: Text(
                          title,
                          style: TextStyle(
                            fontFamily: 'Visby Round CF',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ))
                  ],
                )),
          ))));
}

Widget _buildOptionWithoutScale(BuildContext context,
    {required InboxQuestionOption option,
    required bool? selectedOpt,
    int imageLoadTime = 200}) {
  final isNotVisible = option.type == 'contact' ? true : false;
  return isNotVisible
      ? Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          width: 60, // Set the container width to match the height
          height: 60,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/option_hidden.png',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
        )
      : Opacity(
          opacity: selectedOpt != true ? 0.3 : 1,
          child: Container(
            width: 154,
            height: 60,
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
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                CustomImageHandler(
                  fontSizeFor: 36,
                  width: 36,
                  height: 36,
                  imageLoadTimeMilis: imageLoadTime,
                  imageUrl: option.imageUrl,
                  fullName: option.name,
                  initialsTextStyle: const TextStyle(
                      fontFamily: 'Kalam',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: Color(0xFFFFFFFF)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    option.name ?? Constants.yapUserStr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 0,
                      fontWeight: FontWeight.w500,
                      color: context.tokens.staticBlack,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
}

Widget DripScreenShareCard(BuildContext context,
    {required String imageUrl,
    required String questionPrompt,
    required List<InboxQuestionOption> options,
    int imageLoadTime = 200,
    required int selectedIdx}) {
  return MediaQuery(
    data: const MediaQueryData(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Container(
            color: Colors.black,
            child: Container(
              width: 360,
              decoration: BoxDecoration(
                color: Constants.lateInitShareDripColors[
                    Random().nextInt(Constants.lateInitShareDripColors.length)],
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24)),
              ),
              constraints: const BoxConstraints(
                minHeight: 406,
                maxWidth: 360,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    // CustomCachedNetworkImage(
                    //   url: widget.data.imageUrl,
                    //   width: 80,
                    //   height: 80,
                    // ),
                    CustomImageHandler(
                      fontSizeFor: 80,
                      width: 80,
                      imageLoadTimeMilis: imageLoadTime,
                      height: 80,
                      imageUrl: imageUrl,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      questionPrompt,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Color(0xffFFFFFF),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                            decoration: TextDecoration.none,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOptionWithoutScale(
                            context,
                            option: options[0],
                            selectedOpt: selectedIdx == 0,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildOptionWithoutScale(
                            context,
                            option: options[1],
                            selectedOpt: selectedIdx == 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOptionWithoutScale(
                            context,
                            option: options[2],
                            selectedOpt: selectedIdx == 2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildOptionWithoutScale(
                            context,
                            option: options[3],
                            selectedOpt: selectedIdx == 3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'portfolio.example.invalid',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Color(0xffFFFFFF),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.287,
                            letterSpacing: 0,
                          ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
