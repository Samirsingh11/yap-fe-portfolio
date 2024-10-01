import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/sign_up/view/sign_up_verify_otp_screen.dart';
import 'package:yap/features/sign_up/widgets/phone_number_text_field.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/gradient_button.dart';

class SignUpPhoneNumberScreen extends StatefulWidget {
  const SignUpPhoneNumberScreen({super.key, required this.type, this.concent});

  final OtpType type;
  final bool? concent;

  static const id = 'SignUpPhoneNumberScreen';

  @override
  State<SignUpPhoneNumberScreen> createState() =>
      _SignUpPhoneNumberScreenState();
}

class _SignUpPhoneNumberScreenState extends State<SignUpPhoneNumberScreen> {
  final _phoneNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Globals.mixpannel?.track('input phone number page landed', properties: {
      'type': widget.type.toString(),
      'concent': widget.concent
    });
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 52.h,
      ),
      body: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          SizedBox(height: 108.h),
          Text(
            'what’s your phone number',
            textAlign: TextAlign.center,
            style: context.textTheme.headlineLarge?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '+1',
                style: context.textTheme.displayMedium?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                  decoration: TextDecoration.underline,
                  decorationColor: context.tokens.contentTertiaryColor,
                ),
              ),
              const SizedBox(width: 8),
              IntrinsicWidth(
                child: ListenableBuilder(
                  listenable: _phoneNumberController,
                  builder: (context, child) => PhoneNumberTextField(
                    autofocus: true,
                    hintText: _phoneNumberController.text.isEmpty
                        ? Constants.signupPhoneNumberScreenHintText
                        : null,
                    controller: _phoneNumberController,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    onChanged: (contact) {
                      if (contact.length == 10) {
                        Navigator.pushNamed(
                          context,
                          SignUpVerifyOtpScreen.id,
                          arguments: {
                            'phoneNumber': _phoneNumberController.text,
                            'type': widget.type,
                            'concent': widget.concent,
                          },
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _phoneNumberController,
        builder: (context, child) => Opacity(
          opacity: _phoneNumberController.text.length == 10 ? 1 : 0.5,
          child: child,
        ),
        child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            // child: GradientButton(
            //   text: 'continue',
            //   onTap: () {
            //     Navigator.pushNamed(
            //       context,
            //       SignUpVerifyOtpScreen.id,
            //       arguments: {
            //         'phoneNumber': _phoneNumberController.text,
            //         'type': widget.type,
            //         'concent': widget.concent
            //       },
            //     );
            //   },
            // ),
            child: CustomButton(
              width: 320.w,
              height: 48.h,
              child: Text(
                'continue',
                style: context.textTheme.labelLarge
                    ?.copyWith(color: context.tokens.staticWhite),
              ),
              ontap: () {
                if (_phoneNumberController.text.length == 10) {
                  Navigator.pushNamed(
                    context,
                    SignUpVerifyOtpScreen.id,
                    arguments: {
                      'phoneNumber': _phoneNumberController.text,
                      'type': widget.type,
                      'concent': widget.concent,
                    },
                  );
                }
              },
            )),
      ),
    );
  }
}
