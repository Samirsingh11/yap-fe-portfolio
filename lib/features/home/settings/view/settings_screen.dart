import 'package:flutter/material.dart';
import 'package:yap/features/home/settings/view/manage_account_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 16),
          Row(
            children: [
              const SizedBox(width: 20),
              Expanded(
                child: Material(
                  color: context.tokens.surfaceSecondaryColor,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => Navigator.pushNamed(
                      context,
                      ManageAccountScreen.id,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.black.withOpacity(0.05),
                            radius: 18,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'manage your\naccount',
                            style: context.textTheme.labelLarge?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Material(
                  color: context.tokens.surfaceSecondaryColor,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.black.withOpacity(0.05),
                            radius: 18,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'invite your\nfriends',
                            style: context.textTheme.labelLarge?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            thickness: 4,
            height: 0,
            color: context.theme.dividerTheme.color,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(
              'others',
              style: context.textTheme.paragraphMedium?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildTile(
            context,
            iconPath: 'assets/icons/share-01.svg',
            text: 'share the app',
            onTap: () {},
          ),
          _buildTile(
            context,
            iconPath: 'assets/icons/star.svg',
            text: 'rate Yap on playstore',
            onTap: () {},
          ),
          const SizedBox(height: 18),
          Divider(
            thickness: 4,
            height: 0,
            color: context.theme.dividerTheme.color,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(
              'more info and support',
              style: context.textTheme.paragraphMedium?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildTile(
            context,
            iconPath: 'assets/icons/faq.svg',
            text: 'faq\'s',
            onTap: () {},
          ),
          _buildTile(
            context,
            iconPath: 'assets/icons/shield.svg',
            text: 'community guidelines',
            onTap: () {},
          ),
          _buildTile(
            context,
            iconPath: 'assets/icons/help support.svg',
            text: 'help and support',
            onTap: () {},
          ),
          _buildTile(
            context,
            iconPath: 'assets/icons/terms.svg',
            text: 'terms of use',
            onTap: () {},
          ),
          _buildTile(
            context,
            iconPath: 'assets/icons/privacy.svg',
            text: 'privacy policy',
            onTap: () {},
          ),
          _buildTile(
            context,
            iconPath: 'assets/icons/about.svg',
            text: 'about us',
            onTap: () {},
          ),
          const SizedBox(height: 18),
          Divider(
            thickness: 4,
            height: 0,
            color: context.theme.dividerTheme.color,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.only(top: 13, bottom: 15),
                backgroundColor: const Color(0xFFDC2626),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(
                    width: 1,
                    color: Color(0xFFC21212),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Center(
                child: Text(
                  'logout',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: context.tokens.staticWhite,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String iconPath,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        child: Row(
          children: [
            CustomSvgIcon(
              iconPath,
              height: 24,
              width: 24,
              color: context.tokens.contentPrimaryColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
            ),
            const CustomSvgIcon(
              'assets/icons/chevron-right.svg',
              height: 16,
              width: 16,
            ),
          ],
        ),
      ),
    );
  }
}
