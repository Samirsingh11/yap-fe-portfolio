import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/widgets/inbox_you_question.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class InboxActivityTile extends StatelessWidget {
  const InboxActivityTile(
      {super.key, required this.activity, required this.onClick});

  final InboxActivity activity;
  final void Function(bool data) onClick;

  _questionDetailScreen(BuildContext context, int activityId) async {
    onClick(true);
    try {
      final InboxQuestion data = await FakeInboxRepositoryImpl.instance
          .getInboxData(activityId: activityId);

      onClick(false);
      Navigator.pushNamed(context, InboxQuestionView.id,
          arguments: {'data': data});
    } catch (e) {
      onClick(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          _questionDetailScreen(context, activity.id);
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: context.tokens.surfaceSecondaryColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              SizedBox(
                height: 28.h,
                width: 28.w,
                child: Image.asset(activity.gender.inboxAssetPath),
              ),
              SizedBox(width: 8.w),
              Text(
                activity.title,
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
              const Spacer(),
              if (!activity.seen) ...{
                CircleAvatar(
                  radius: 3.r,
                  backgroundColor: context.tokens.unreadInboxColor,
                ),
                SizedBox(width: 4.w),
              },
              Text(
                getTimeStamp(activity.creationDatetime),
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                ),
              ),
            ],
          ),
        ));
  }
}
