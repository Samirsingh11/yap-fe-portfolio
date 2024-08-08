import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';

class WaitlistScreen extends StatefulWidget {
  const WaitlistScreen({super.key});

  static const id = 'WaitlistScreen';
  @override
  State<WaitlistScreen> createState() => _WaitlistScreeState();
}

class _WaitlistScreeState extends State<WaitlistScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0.h)
                .copyWith(bottom: 52.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  Constants.lateInitWaitlistScreenTitle,
                  style: GoogleFonts.instrumentSerif().copyWith(
                      fontSize: 36.sp,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.50,
                      height: 1.h),
                ),
                if (Constants.lateInitWaitlistScreenSubTitle != null)
                  Text(
                    Constants.lateInitWaitlistScreenSubTitle!,
                    style: GoogleFonts.instrumentSerif().copyWith(
                      fontSize: 36.sp,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.50,
                    ),
                  ),
                SizedBox(
                  height: 32.h,
                ),
                Container(
                  height: 147.28.h,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      if (Constants.lateInitWaitlistScreenImg != null)
                        SizedBox(
                          width: 320.w,
                          height: 123.28.h,
                          child: CustomCachedNetworkImage(
                            url: Constants.lateInitWaitlistScreenImg,
                          ),
                        )
                      else
                        Image.asset(
                          'assets/images/waitlist_screen_title_img.png',
                          width: 320.w,
                          height: 123.28.h,
                        ),
                      Positioned(
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.only(
                                top: 4, left: 12, right: 12, bottom: 6),
                            decoration: ShapeDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment(0.00, -1.00),
                                end: Alignment(0, 1),
                                colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(200),
                              ),
                            ),
                            child: Text(
                              'you are not alone, ${Constants.lateInitWaitlistScreenNumber}+ people have already joined',
                              style: context.textTheme.labelSmall
                                  ?.copyWith(color: context.tokens.staticWhite),
                            ),
                          ))
                    ],
                  ),
                ),
                SizedBox(
                  height: 190.31.h,
                ),
              ],
            ),
          ),
          Expanded(
              child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Image.asset(
                'assets/images/waitlist_bg_img.png',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: -5,
                    child: Image.asset(
                      'assets/images/waitlist_text_bg_img.png',
                      height: 69.5.h,
                      width: 349.72.w,
                    ),
                  ),
                  Positioned(
                      top: 5,
                      child: Container(
                          width: 320.w,
                          child: BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                            if (state is! AuthAuthenticated) {
                              return Text(
                                'YAP will be launched in your institution. invite friends 🫂 for an early launch 🚀',
                                style: context.textTheme.labelMedium?.copyWith(
                                    color: context.tokens.contentPrimaryColor),
                                textAlign: TextAlign.center,
                              );
                            }
                            final User user = state.user;
                            return Text(
                              'YAP will be launched in ${user.phaseOfLife?.institution?.name ?? 'your institution'} shortly. invite friends 🫂 for an early launch 🚀',
                              style: context.textTheme.labelMedium?.copyWith(
                                  color: context.tokens.contentPrimaryColor),
                              textAlign: TextAlign.center,
                            );
                          })))
                ],
              ),

              // Positioned(
              //   bottom: 60,
              //   child:
              // ),
              Positioned(
                  top: 100,
                  child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, InviteScreen.id,
                            arguments: {
                              'fromScreenId': WaitlistScreen.id,
                              'functionOnSumbit': () {}
                            });
                      },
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
                          child: Center(
                            child: Text(
                              'invite your friends',
                              style: context.textTheme.labelLarge
                                  ?.copyWith(color: context.tokens.staticWhite),
                              textAlign: TextAlign.center,
                            ),
                          )))),
            ],
          )),
        ],
      ),
    );
  }
}
