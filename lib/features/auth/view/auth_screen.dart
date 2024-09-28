import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/onboarding/view/enter_age_screen.dart';
import 'package:yap/features/sign_up/view/sign_up_phone_number_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/test_snackbar.dart';

class AuthScreen extends StatelessWidget {
  static const id = 'AuthScreen';

  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // stateless screen
    Globals.mixpannel?.track('landing page landed');

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60.h,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  child: Text('Log in',
                      style: context.textTheme.labelXLarge!
                          .copyWith(color: context.tokens.contentPrimaryColor)),
                  onTap: () => Navigator.pushNamed(
                      context, SignUpPhoneNumberScreen.id,
                      arguments: {'type': OtpType.LOGIN}),
                )),
          ),
        ],
      ),
      // body: Center(
      //     child: Column(
      //   mainAxisAlignment: MainAxisAlignment.start,
      //   crossAxisAlignment: CrossAxisAlignment.center,
      //   mainAxisSize: MainAxisSize.max,
      //   children: [
      //     const SizedBox(
      //       height: 57,
      //     ),
      //     Expanded(
      //         child: Column(
      //       mainAxisAlignment: MainAxisAlignment.start,
      //       crossAxisAlignment: CrossAxisAlignment.center,
      //       mainAxisSize: MainAxisSize.max,
      //       children: [
      //         const Text(
      //           'yap',
      //           style: TextStyle(
      //             color: Colors.black,
      //             fontSize: 89.85,
      //             fontFamily: 'Visby Round CF',
      //             fontWeight: FontWeight.w900,
      //             height: 0.01,
      //             letterSpacing: -6.29,
      //           ),
      //         ),
      //         const SizedBox(height: 295),
      //         Padding(
      //           padding: const EdgeInsets.all(20),
      //           child: GradientButton(
      //             text: 'continue',
      //             onTap: () {
      //               Navigator.pushNamed(context, EnterAgeScreen.id);
      //             },
      //           ),
      //         ),
      //       ],
      //     ))
      //   ],
      // )),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              height: 140.h,
            ),
            Image.asset(
              'assets/images/duck_mobile.png',
              height: 220.h,
              width: 176.41.w,
            ),
            SizedBox(
              height: 16.h,
            ),
            Text(
              'see who’s yapping around',
              style: context.textTheme.headingMedium
                  ?.copyWith(color: Color(0xff404040)),
            ),
            SizedBox(
              height: 97.h,
            ),
            // CustomButton(
            //     ontap: () {
            //       CustomSnackBar
            //     },
            //     child: Text(
            //       'continue',
            //       style: context.textTheme.labelLarge
            //           ?.copyWith(color: context.tokens.staticWhite),
            //     )),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: CustomButton(
                  width: 320.w,
                  height: 48.h,
                  ontap: () {
                    Navigator.pushNamed(context, EnterAgeScreen.id,
                        arguments: {'fromInit': false});
                  },
                  child: Text(
                    'continue',
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.staticWhite),
                  )),
            )
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20).copyWith(
          bottom: MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/lock.png',
              height: 28,
              width: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'By signing up, you agree to our ',
                      style: context.textTheme.paragraphMedium
                          ?.copyWith(color: context.tokens.contentPrimaryColor),
                    ),
                    TextSpan(
                      text: 'Terms',
                      recognizer: isNullOrBlank(Constants.tncLink)
                          ? null
                          : (TapGestureRecognizer()
                            ..onTap = () => launchUrl(
                                  Uri.parse(Constants.tncLink),
                                  mode: Constants.inAppWebView
                                      ? LaunchMode.platformDefault
                                      : LaunchMode.externalApplication,
                                )),
                      style: context.textTheme.paragraphMedium?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                          decoration: TextDecoration.underline),
                    ),
                    TextSpan(
                      text: ' and ',
                      style: context.textTheme.paragraphMedium
                          ?.copyWith(color: context.tokens.contentPrimaryColor),
                    ),
                    TextSpan(
                      text: 'Privacy Policy',
                      recognizer: isNullOrBlank(Constants.privacyPolicyLink)
                          ? null
                          : (TapGestureRecognizer()
                            ..onTap = () => launchUrl(
                                  Uri.parse(Constants.privacyPolicyLink),
                                  mode: Constants.inAppWebView
                                      ? LaunchMode.platformDefault
                                      : LaunchMode.externalApplication,
                                )),
                      style: context.textTheme.paragraphMedium?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                          decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
