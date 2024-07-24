import 'package:flutter/material.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/search_field.dart';

class SendYapUserScreen extends StatefulWidget {
  static const id = 'SendYapUserScreen';

  const SendYapUserScreen({super.key});

  @override
  State<SendYapUserScreen> createState() => _SendYapUserScreenState();
}

class _SendYapUserScreenState extends State<SendYapUserScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  Map<int, SuggestedUser> suggestedUsers = Map.fromEntries(
    Iterable.generate(
      10,
      (index) => MapEntry<int, SuggestedUser>(
        index,
        SuggestedUser(
          id: index,
          firstName: 'Michael',
          lastName: 'John',
          subtitle: 'King Martin Luther High School',
        ),
      ),
    ),
  );

  Map<int, bool> selectedUsers = Map.fromEntries(
    Iterable.generate(
      10,
      (index) => MapEntry<int, bool>(
        index,
        false,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('edit profile'),
        shape: UnderlineInputBorder(
          borderSide: BorderSide(
            width: 1,
            color: context.tokens.borderSecondary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            SizedBox(
              width: 269,
              child: Text(
                'send a DRIP to your crush directly',
                style: context.textTheme.headlineLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'select someone to send a YAP',
              style: context.textTheme.labelLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  const SearchField(
                    hintText: 'search friends',
                  ),
                  const SizedBox(height: 12),
                  for (final user in suggestedUsers.entries)
                    CheckboxListTile(
                      value: selectedUsers[user.key],
                      selected: selectedUsers[user.key]!,
                      checkboxShape: const CircleBorder(),
                      fillColor: WidgetStateProperty.resolveWith(
                        (states) {
                          if (states.contains(WidgetState.selected)) {
                            return context.tokens.contentPrimaryColor;
                          }
                          return null;
                        },
                      ),
                      secondary: SizedBox(
                        width: 36,
                        height: 36,
                        child: CustomCachedNetworkImage(
                          url: user.value.profilePic,
                          initials: user.value.initials,
                          name: user.value.name,
                          isCircle: true,
                          padding: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        user.value.name,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                        ),
                      ),
                      subtitle: user.value.subtitle != null
                          ? Text(
                              user.value.subtitle!,
                              style:
                                  context.textTheme.paragraphMedium?.copyWith(
                                color: context.tokens.contentTertiaryColor,
                              ),
                            )
                          : null,
                      onChanged: (_) {
                        setState(
                          () {
                            selectedUsers[user.key] = !selectedUsers[user.key]!;
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20).copyWith(
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: GradientButton(
          text: 'send yap',
          onTap: selectedUsers.values.contains(true) ? () {} : null,
        ),
      ),
    );
  }
}
