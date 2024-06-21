import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yap/features/onboarding/widgets/onboarding_text_field.dart';
import 'package:yap/features/sign_up/view/add_gender_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/text_input_formatters.dart';

class AddNameScreen extends StatefulWidget {
  const AddNameScreen({super.key});

  static const id = 'AddNameScreen';

  @override
  State<AddNameScreen> createState() => _AddNameScreenState();
}

class _AddNameScreenState extends State<AddNameScreen> {
  String? enteredFirstName;
  String? enteredLastName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: AutofillGroup(
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 108),
            Text(
              'what’s your name?',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            OnboardingTextField(
              autofocus: true,
              hintText: 'first name',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                NameInputTextFormatter(),
                LengthLimitingTextInputFormatter(Constants.firstNameLimit),
              ],
              autofillHints: const [AutofillHints.givenName],
              onChanged: (value) => setState(() => enteredFirstName = value),
            ),
            OnboardingTextField(
              autofocus: false,
              hintText: 'last name',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                NameInputTextFormatter(),
                LengthLimitingTextInputFormatter(Constants.lastNameLimit),
              ],
              onChanged: (value) => setState(() => enteredLastName = value),
              autofillHints: const [AutofillHints.familyName],
              onFieldSubmitted: (_) {
                // TODO: update first & last name in bloc

                Navigator.pushNamed(context, AddGenderScreen.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
