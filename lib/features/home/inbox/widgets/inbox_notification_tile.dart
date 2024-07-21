import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/custom_text_widget.dart';

class InboxActivityNotificationTile extends StatelessWidget {
  const InboxActivityNotificationTile({
    super.key,
    required this.notification,
    this.onTap,
  });

  final InboxActivityNotification notification;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: context.tokens.surfaceSecondaryColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildInboxNotificationProfile(context),
                  SizedBox(width: 8.w),
                  Container(
                    width: 203.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextWidget(
                          text: notification.title,
                          formatters: [
                            CustomTextFormatter(
                              regex: RegExp(r'\{(\d+)\}'),
                              replacements: notification.names,
                            ),
                          ],
                          style: context.textTheme.labelLarge?.copyWith(
                            color: context.tokens.contentPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          notification.subTitle,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: context.textTheme.paragraphMedium?.copyWith(
                            color: context.tokens.contentPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: Image.asset(
                                notification.hintTextGender.inboxAssetPath,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              notification.hintText,
                              style:
                                  context.textTheme.paragraphMedium?.copyWith(
                                color: context.tokens.contentTertiaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            SizedBox(width: 8.h),
            CircleAvatar(
              radius: 3.r,
              backgroundColor: notification.seen
                  ? Colors.transparent
                  : context.tokens.unreadInboxColor,
            ),
            SizedBox(width: 4.w),
            Text(
              getTimeStamp(notification.creationDatetime),
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInboxNotificationProfile(BuildContext context) {
    String? url;
    if (notification.profilePics.isNotEmpty) {
      url = notification.profilePics.first;
    }

    if (url == null && notification.defaultIconName != null) {
      return CircleAvatar(
        radius: 18.r,
        backgroundColor: context.tokens.surfacePrimaryColor,
        child: CustomSvgIcon(notification.defaultIconName!),
      );
    }

    String? initials;
    if (notification.initials.isNotEmpty) {
      initials = notification.initials.first;
    }

    return SizedBox(
      width: 36.w,
      height: 36.h,
      child: CustomCachedNetworkImage(
        url: url,
        initials: initials,
        isCircle: true,
        padding: 2,
      ),
    );
  }
}

class InboxNotifNotificationTile extends StatelessWidget {
  const InboxNotifNotificationTile({
    super.key,
    required this.notification,
    this.onTap,
  });

  final InboxNotifNotification notification;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.h, vertical: 16.w),
        decoration: BoxDecoration(
          color: context.tokens.surfaceSecondaryColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            buildInboxNotificationProfile(context),
            SizedBox(width: 8.w),
            Expanded(
              child: CustomTextWidget(
                text: notification.title,
                formatters: [
                  CustomTextFormatter(
                    regex: RegExp(r'\{(\d+)\}'),
                    textStyle: context.textTheme.labelLarge?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                    replacements: notification.names,
                  ),
                ],
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            CircleAvatar(
              radius: 3.r,
              backgroundColor: notification.seen
                  ? Colors.transparent
                  : context.tokens.unreadInboxColor,
            ),
            SizedBox(width: 4.w),
            Text(
              getTimeStamp(notification.creationDatetime),
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInboxNotificationProfile(BuildContext context) {
    String? url;
    if (notification.profilePics.isNotEmpty) {
      url = notification.profilePics.first;
    }

    if (url == null) {
      return CircleAvatar(
        radius: 18.r,
        backgroundColor: context.tokens.surfacePrimaryColor,
        child: CustomSvgIcon(notification.defaultIconName),
      );
    }

    String? initials;
    if (notification.initials.isNotEmpty) {
      initials = notification.initials.first;
    }

    return SizedBox(
      width: 36.w,
      height: 36.h,
      child: CustomCachedNetworkImage(
        url: url,
        initials: initials,
        isCircle: true,
        padding: 2,
      ),
    );
  }
}
