import 'package:flutter/material.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class SuggestedUserTile extends StatelessWidget {
  const SuggestedUserTile({
    super.key,
    required this.user,
    required this.type,
  });

  final SuggestedUser user;
  final AddFriendResponseButtonType type;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      horizontalTitleGap: 12,
      leading: CustomCachedNetworkImage(
        url: null,
        name: user.name,
        initials: user.initials,
        isCircle: true,
        width: 40,
        height: 40,
      ),
      title: Text(
        user.name,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.tokens.contentPrimaryColor,
        ),
      ),
      subtitle: user.subtitle == null
          ? null
          : Text(
              user.subtitle!,
              style: context.textTheme.paragraphMedium?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: SizedBox(
        width: 86,
        child: GradientButton.compactAndRounded(
          text: type.name,
          prefixIcon: CustomSvgIcon(
            switch (type) {
              AddFriendResponseButtonType.add => 'assets/icons/add-user.svg',
              AddFriendResponseButtonType.invite => 'assets/icons/invite.svg',
            },
            height: 14,
            width: 14,
          ),
          onTap: () {},
        ),
      ),
    );
  }
}
