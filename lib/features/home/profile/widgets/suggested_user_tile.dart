import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class SuggestedUserTile extends StatelessWidget {
  const SuggestedUserTile(
      {super.key, required this.user, required this.fromPageId});

  final SuggestedUser user;
  final String fromPageId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, ProfileScreen.id,
              arguments: {'userId': user.id});
        },
        child: Container(
          width: 140.w,
          // height: 165.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: context.tokens.borderPrimary),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomCachedNetworkImage(
                url: null,
                name: user.title,
                isCircle: true,
                width: 48.w,
                height: 48.h,
              ),
              SizedBox(height: 8.h),
              Text(
                user.title ?? '',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                user.subtitle ?? '',
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 8.h),
              // GradientButton.compactAndRounded(
              //   text: 'add',
              //   prefixIcon: const CustomSvgIcon(
              //     'assets/icons/add-user.svg',
              //     height: 14,
              //     width: 14,
              //   ),
              //   onTap: () {},
              // ),
              FriendsButton(
                status: user.status,
                pageId: fromPageId,
                id: user.id,
                isInvite: user.number != null,
                alignment: MainAxisAlignment.center,
                coverFullSpace: true,
              ),
            ],
          ),
        ));
  }
}
