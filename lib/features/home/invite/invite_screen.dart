import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/theme/app_theme.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/search_field.dart';

class InviteScreen extends StatefulWidget {
  static const id = 'InviteScreen';

  const InviteScreen({super.key});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(Globals.context).tokens.staticWhite,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Theme.of(Globals.context).tokens.staticWhite,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    super.dispose();
  }

  List<SuggestedUser> suggestedUsers = List.generate(
    10,
    (index) => SuggestedUser(
      id: index,
      firstName: 'Michael',
      lastName: 'John',
      subtitle: '6 friends on Yap',
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tokens.staticBlack,
      appBar: AppBar(
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: context.tokens.staticBlack,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        centerTitle: false,
        title: Text(
          'invite friends',
          style: context.textTheme.labelXLarge?.copyWith(
            color: context.tokens.staticWhite,
          ),
        ),
        leading: BackButton(color: context.tokens.staticWhite),
        shape: const UnderlineInputBorder(
          borderSide: BorderSide(width: 1, color: Color(0xFF333333)),
        ),
        titleSpacing: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 28),
            // TODO: update font to Instrument Serif
            GradientText(
              'yap works\nbetter with friends',
              style: context.textTheme.displayMedium,
              gradient: const LinearGradient(
                colors: [Color(0xFFF4D35E), Color(0xFFD68814)],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 128,
              child: GradientButton.compactAndRounded(
                text: 'invite 3 friends',
                onTap: () {},
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 42)
                  .copyWith(top: 12, bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  3,
                  (index) => Column(
                    children: [
                      const CustomSvgIcon(
                        'assets/icons/invite_friends.svg',
                        height: 76,
                        width: 76,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'no friends\ninvited yet',
                        style: context.textTheme.paragraphSmall?.copyWith(
                          color: const Color(0xFFD4D4D4),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
            Theme(
              data: AppTheme.darkTheme,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: SearchField(hintText: 'search friends'),
                  ),
                  for (final user in suggestedUsers)
                    SuggestedUserTile(
                      user: user,
                      isInvite: true,
                    )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
