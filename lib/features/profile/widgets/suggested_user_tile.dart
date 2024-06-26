import 'package:flutter/material.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class SuggestedUserTile extends StatelessWidget {
  const SuggestedUserTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.tokens.borderPrimary),
      ),
      child: Column(
        children: [
          const CustomCachedNetworkImage(
            url: null,
            name: 'Michael John',
            isCircle: true,
            width: 48,
            height: 48,
          ),
          const SizedBox(height: 8),
          Text(
            'Michael John',
            style: context.textTheme.labelMedium?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'King Martin Luther High School',
            style: context.textTheme.labelSmall?.copyWith(
              color: context.tokens.contentTertiaryColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          GradientButton.compactAndRounded(
            text: 'add',
            prefixIcon: const CustomSvgIcon(
              'assets/icons/add-user.svg',
              height: 14,
              width: 14,
            ),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
