import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/onboarding/widgets/onboarding_text_field.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/features/sign_up/view/add_gender_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/text_input_formatters.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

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
                if (isNullOrBlank(enteredFirstName)) {
                  showErrorSnackBar('First name is required');
                  return;
                }

                final isValidFn = checkStringContainsAlphanumerics(
                  enteredFirstName!,
                  allowedCharacters: [' '],
                );
                final isValidLn = checkStringContainsAlphanumerics(
                  enteredLastName ?? '',
                  allowedCharacters: [' '],
                );

                if (!isValidFn) {
                  showErrorSnackBar(
                    'First name can only contain alphanumerics!',
                  );
                  return;
                }
                if (!isValidLn) {
                  showErrorSnackBar(
                    'Last name can only contain alphanumerics!',
                  );
                  return;
                }

                final user = AuthBloc.getCurrentUser(context);

                BlocProvider.of<SignUpBloc>(context).add(
                  SignUpAddName(
                    user.id,
                    firstName: enteredFirstName!,
                    lastName: enteredLastName,
                  ),
                );

                Navigator.pushNamed(context, AddGenderScreen.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
