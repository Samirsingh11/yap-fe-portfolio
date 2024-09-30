import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/generate_name.dart';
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
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, ProfileScreen.id,
                          arguments: {'userId': notification.userIds[0]});
                    },
                    child: buildInboxNotificationProfile(context),
                  ),
                  SizedBox(width: 8.w),
                  builActivityWidgets(context),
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

  Widget builActivityWidgets(BuildContext context) {
    return Container(
      width: 203.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextWidget(
            text: notification.title!,
            formatters: [
              CustomTextFormatter(
                  regex: RegExp(r'\{(\d+)\}'),
                  replacements: notification.names,
                  replacementIds: notification.userIds,
                  recognizer: (int idx) {
                    return TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.pushNamed(context, ProfileScreen.id,
                            arguments: {'userId': notification.userIds[idx]});
                      };
                  }),
            ],
            style: context.textTheme.labelLarge?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            notification.subTitle!,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: context.textTheme.paragraphMedium?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 20.h,
                width: 20.w,
                child: Image.asset(
                  notification.hintTextGender!.inboxAssetPath,
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  notification.hintText!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.paragraphMedium?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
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
            Expanded(
              child: Row(
                children: [
                  buildInboxNotificationProfile(context),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: buildActivityNotificationWidgets(context),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 3.r,
                  backgroundColor: notification.seen
                      ? Colors.transparent
                      : context.tokens.unreadInboxColor,
                ),
                SizedBox(height: 4.h),
                Text(
                  getTimeStamp(notification.creationDatetime),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActivityNotificationWidgets(BuildContext context) {
    FontWeight _getFontWeight(dynamic weight) {
      if (weight is String) {
        switch (weight) {
          case '100':
            return FontWeight.w100;
          case '200':
            return FontWeight.w200;
          case '300':
            return FontWeight.w300;
          case '400':
            return FontWeight.w400;
          case '500':
            return FontWeight.w500;
          case '600':
            return FontWeight.w600;
          case '700':
            return FontWeight.w700;
          case '800':
            return FontWeight.w800;
          case '900':
            return FontWeight.w900;
        }
      }
      return FontWeight.w500;
    }

    TextAlign _getTextAlign(dynamic align) {
      if (align is String) {
        switch (align) {
          case 'left':
            return TextAlign.left;
          case 'center':
            return TextAlign.center;
          case 'right':
            return TextAlign.right;
          case 'justify':
            return TextAlign.justify;
        }
      }
      return TextAlign.left;
    }

    TextOverflow _getTextOverflow(dynamic overflow) {
      if (overflow is String) {
        switch (overflow) {
          case 'ellipsis':
            return TextOverflow.ellipsis;
          case 'fade':
            return TextOverflow.fade;
          case 'clip':
            return TextOverflow.clip;
        }
      }
      return TextOverflow.ellipsis;
    }

    List<TextSpan> createClickableTextSpans(
        {required String text,
        required List<String> names,
        required List<int> ids,
        required TextStyle style}) {
      List<TextSpan> spans = [];
      final RegExp pattern = RegExp(r'\{(\d+)\}');
      int lastIndex = 0;

      pattern.allMatches(text).forEach((match) {
        if (match.start > lastIndex) {
          spans.add(TextSpan(
              text: text.substring(lastIndex, match.start), style: style));
        }

        int index = int.parse(match.group(1)!);

        if (index < names.length && index < ids.length) {
          spans.add(
            TextSpan(
              text: names[index],
              style: style,
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  Navigator.pushNamed(context, ProfileScreen.id,
                      arguments: {'userId': ids[index]});
                },
            ),
          );
        }

        lastIndex = match.end;
      });

      if (lastIndex < text.length) {
        spans.add(TextSpan(text: text.substring(lastIndex), style: style));
      }

      return spans;
    }

    final List<Map<String, dynamic>> notifTitle = notification.notifTitle ?? [];
    final Map<String, dynamic> styleSettings =
        notifTitle.isNotEmpty ? notifTitle.first : {};

    return RichText(
      maxLines: notification.mainTextSettings?['max_lines'] as int? ?? 2,
      overflow: _getTextOverflow(notification.mainTextSettings?['overflow']),
      textAlign: _getTextAlign(styleSettings['text-align']),
      text: TextSpan(
        children: notifTitle.expand((span) {
          return createClickableTextSpans(
            text: span['text'] as String? ?? '',
            ids: notification.userIds,
            names: notification.names,
            style: TextStyle(
              color: Color(int.parse('0xFF${span['color'] ?? '171717'}')),
              fontFamily: span['font-family'] as String? ?? 'Visby Round CF',
              fontSize: (span['font-size'] is String
                      ? double.tryParse(
                              span['font-size'].replaceAll('px', '')) ??
                          16
                      : 16) *
                  1.sp,
              fontWeight: _getFontWeight(span['font-weight']),
              height: (span['height'] ?? 1) * 1.h,
            ),
          );
        }).toList(),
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
