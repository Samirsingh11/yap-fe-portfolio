import 'package:flutter/material.dart';
import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/generics.dart';

class InboxActivityTile extends StatelessWidget {
  const InboxActivityTile({super.key, required this.activity});

  final InboxActivity activity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: context.tokens.surfaceSecondaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 28,
            width: 28,
            child: Image.asset(activity.gender.inboxAssetPath),
          ),
          const SizedBox(width: 8),
          Text(
            activity.title,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          const Spacer(),
          if (!activity.seen) ...{
            CircleAvatar(
              radius: 3,
              backgroundColor: context.tokens.unreadInboxColor,
            ),
            const SizedBox(width: 4),
          },
          Text(
            getTimeStamp(activity.creationDatetime),
            style: context.textTheme.labelSmall?.copyWith(
              color: context.tokens.contentTertiaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
