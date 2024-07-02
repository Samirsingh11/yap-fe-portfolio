import 'package:flutter/material.dart';
import 'package:yap/features/home/profile/widgets/suggested_user_tile.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const id = 'ProfileScreen';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      body: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          buildProfile(context),
          buildSuggestedUsers(),
          buildProductDetails(context),
          buildDrips(context)
        ],
      ),
    );
  }

  Widget buildProfile(BuildContext context) {
    Widget buildHeader(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20)
            .copyWith(top: 12, bottom: 8),
        child: Row(
          children: [
            const SizedBox(
              width: 64,
              height: 64,
              child: CustomCachedNetworkImage(
                url: null,
                name: 'Michael John',
                isCircle: true,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Michael John',
                  style: context.textTheme.headlineSmall?.copyWith(
                    letterSpacing: 0,
                    color: context.tokens.contentPrimaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(120),
                      ),
                      child: Text(
                        'friends | 849',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(120),
                      ),
                      child: Text(
                        'DRIPs | 11.4K',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget buildBody(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: CustomSvgIcon(
                    'assets/icons/education-college.svg',
                    height: 16,
                    width: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'King Martin Luther High School, Queens Village, New York',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentTertiaryColor,
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: CustomSvgIcon(
                    'assets/icons/grade.svg',
                    height: 16,
                    width: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'grade 11',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                )
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: CustomSvgIcon(
                    'assets/icons/instagram.svg',
                    height: 16,
                    width: 16,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'michael_john',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.contentTagColor,
                  ),
                ),
                const SizedBox(width: 12),
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: CustomSvgIcon(
                    'assets/icons/snapchat.svg',
                    height: 16,
                    width: 16,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'michael_john',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.contentTagColor,
                  ),
                )
              ],
            )
          ],
        ),
      );
    }

    Widget buildFooter(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            GradientButton.compactAndRounded(
              text: 'invite friends',
              prefixIcon: const CustomSvgIcon(
                'assets/icons/invite.svg',
                height: 14,
                width: 14,
              ),
              onTap: () {},
            ),
            const SizedBox(width: 8),
            GradientButton.compactAndRounded(
              text: 'edit profile',
              prefixIcon: const CustomSvgIcon(
                'assets/icons/edit-user.svg',
                height: 16,
                width: 16,
              ),
              onTap: () {},
              applyGradient: false,
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {},
              style: IconButton.styleFrom(
                backgroundColor: context.tokens.surfaceSecondaryColor,
              ),
              icon: const CustomSvgIcon('assets/icons/share-2.svg'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        buildHeader(context),
        buildBody(context),
        buildFooter(context)
      ],
    );
  }

  Widget buildSuggestedUsers() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const SizedBox(width: 20),
            for (int i = 0; i < 5; i++) ...{
              const SuggestedUserTile(),
              const SizedBox(width: 12),
            },
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget buildProductDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20).copyWith(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.tokens.borderPrimary),
            ),
            child: Row(
              children: [
                GradientButton.icon(
                  icon: const Padding(
                    padding: EdgeInsets.all(9.0),
                    child: CustomSvgIcon(
                      'assets/icons/star-1.svg',
                      height: 16,
                      width: 16,
                    ),
                  ),
                  onTap: () {},
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'reveal',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '10 left',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.tokens.contentTertiaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.tokens.borderPrimary),
            ),
            child: Row(
              children: [
                GradientButton.icon(
                  icon: const SizedBox(
                    height: 30,
                    width: 30.16,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 7,
                          left: -7,
                          child: CustomSvgIcon(
                            'assets/icons/unlock_dm.svg',
                            height: 30,
                            width: 30.16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  onTap: () {},
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'unlock DMs',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '10 left',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.tokens.contentTertiaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Padding buildDrips(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTabController(
            length: 1,
            child: Column(
              children: [
                TabBar(
                  labelPadding: const EdgeInsets.only(left: 20),
                  tabAlignment: TabAlignment.start,
                  isScrollable: true,
                  dividerColor: context.tokens.surfaceSecondaryColor,
                  labelStyle: context.textTheme.labelLarge?.copyWith(
                    color: context.tokens.contentPrimaryColor,
                  ),
                  indicatorColor: context.tokens.contentPrimaryColor,
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  tabs: const [Tab(text: 'top DRIPs')],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.tokens.surfaceSecondaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '🧭',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.tokens.contentPrimaryColor,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'always wanted to be friends with them',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
