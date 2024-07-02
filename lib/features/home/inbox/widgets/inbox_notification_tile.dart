import 'package:flutter/material.dart';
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: context.tokens.surfaceSecondaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildInboxNotificationProfile(context),
                  const SizedBox(width: 8),
                  Column(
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
                      const SizedBox(height: 2),
                      Text(
                        notification.subTitle,
                        style: context.textTheme.paragraphMedium?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: Image.asset(
                              notification.hintTextGender.inboxAssetPath,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            notification.hintText,
                            style: context.textTheme.paragraphMedium?.copyWith(
                              color: context.tokens.contentTertiaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 3,
              backgroundColor: notification.seen
                  ? Colors.transparent
                  : context.tokens.unreadInboxColor,
            ),
            const SizedBox(width: 4),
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
        radius: 18,
        backgroundColor: context.tokens.surfacePrimaryColor,
        child: CustomSvgIcon(notification.defaultIconName!),
      );
    }

    String? initials;
    if (notification.initials.isNotEmpty) {
      initials = notification.initials.first;
    }

    return SizedBox(
      width: 36,
      height: 36,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: context.tokens.surfaceSecondaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            buildInboxNotificationProfile(context),
            const SizedBox(width: 8),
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
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 3,
              backgroundColor: notification.seen
                  ? Colors.transparent
                  : context.tokens.unreadInboxColor,
            ),
            const SizedBox(width: 4),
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
        radius: 18,
        backgroundColor: context.tokens.surfacePrimaryColor,
        child: CustomSvgIcon(notification.defaultIconName),
      );
    }

    String? initials;
    if (notification.initials.isNotEmpty) {
      initials = notification.initials.first;
    }

    return SizedBox(
      width: 36,
      height: 36,
      child: CustomCachedNetworkImage(
        url: url,
        initials: initials,
        isCircle: true,
        padding: 2,
      ),
    );
  }
}
