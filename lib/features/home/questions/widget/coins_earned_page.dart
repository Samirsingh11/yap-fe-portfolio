import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class CoinsEarnedPage extends StatelessWidget {
  const CoinsEarnedPage({super.key, required this.coins});

  static const id = 'CoinsEarnedPage';

  final int coins;

  @override
  Widget build(BuildContext context) {
    Globals.mixpannel?.track(
      'coins earned page landed',
    );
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
              Navigator.pop(context);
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
                  Navigator.pop(context);
                })
          ],
        ),
      ),
    );
  }
}
