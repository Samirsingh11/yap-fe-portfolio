import 'dart:ffi';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/widgets/inbox_you_question.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class InboxActivityTile extends StatefulWidget {
  InboxActivity activity;
  final void Function(bool data) onClick;
  Map<int, InboxQuestion> inboxDataCache;

  InboxActivityTile(
      {Key? key,
      required this.activity,
      required this.onClick,
      required this.inboxDataCache})
      : super(key: key);

  @override
  _InboxActivityTileState createState() => _InboxActivityTileState();
}

class _InboxActivityTileState extends State<InboxActivityTile> {
  _questionDetailScreen(BuildContext context, int activityId) async {
    widget.onClick(true);
    try {
      InboxQuestion data;
      if (widget.inboxDataCache[activityId] == null) {
        data = await InboxRepositoryImpl.instance
            .getInboxData(activityId: activityId);

        setState(() {});
        widget.inboxDataCache[activityId] = data;
      } else {
        data = widget.inboxDataCache[activityId]!;
      }

      widget.onClick(false);
      Navigator.pushNamed(Globals.getContext() ?? context, InboxQuestionView.id,
          arguments: {
            'data': data,
            'bgColor': Constants.lateInitColorPalette[
                Random().nextInt(Constants.lateInitColorPalette.length)],
            'inboxDataCache': widget.inboxDataCache,
          });

      if (widget.activity.seen != true) {
        BlocCache.getBloc<InboxActivityBloc>()
            .add(InboxActivityMarkRead(widget.activity.id));

        BlocCache.getBloc<RedDotInboxBloc>()
            .add(RedDotInboxEventUpdate(inbox: -1, activity: 0));
      }
    } catch (e) {
      widget.onClick(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () async {
          Globals.mixpannel?.track('clicked inbox',
              properties: {'new_inbox': widget.activity.seen == false});
          await _questionDetailScreen(context, widget.activity.id);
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
                child: Image.asset(widget.activity.gender.inboxAssetPath),
              ),
              SizedBox(width: 8.w),
              Text(
                widget.activity.title,
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
              const Spacer(),
              if (widget.activity.seen != true) ...{
                CircleAvatar(
                  radius: 3.r,
                  backgroundColor: context.tokens.unreadInboxColor,
                ),
                SizedBox(width: 4.w),
              },
              Text(
                getTimeStamp(widget.activity.creationDatetime),
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                ),
              ),
            ],
          ),
        ));
  }
}
