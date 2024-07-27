import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class SuggestedUserTileSeeAll extends StatelessWidget {
  const SuggestedUserTileSeeAll({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: 140.w,
        height: 160.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: context.tokens.borderPrimary),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/see_all.png',
              width: 36.w,
              height: 36.h,
            ),
            SizedBox(
              height: 8.h,
            ),
            Text(
              'see all',
              style: context.textTheme.labelMedium
                  ?.copyWith(color: context.tokens.contentTertiaryColor),
            )
          ],
        ));
  }
}
