import 'package:flutter/material.dart';
import 'package:yap/features/home/shop/view/send_yap_user_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/gradient_button.dart';

class SendYapScreen extends StatefulWidget {
  static const id = 'SendYapScreen';

  const SendYapScreen({super.key});

  @override
  State<SendYapScreen> createState() => _SendYapScreenState();
}

class _SendYapScreenState extends State<SendYapScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  Map<String, bool> questions = {
    'always wanted to be friends with them al wanted to be friends with them al ':
        false,
    'always wanted to be friends with them al wanted to be friends with them':
        false,
    'always wanted to be friends with them al wanted to be friends with them al wanted to be friends with them':
        false,
    'always wanted to be friends with them al wanted to be friends with them al':
        false,
    'always wanted to be friends with them': false,
    'always wanted to be friends with them al wanted to be friends with them ':
        false,
    'always wanted to be friends with them ': false,
  };

  String? _selectedQuestion;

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
                'send a YAP to someone directly',
                style: context.textTheme.headlineLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'select a YAP you want to send',
              style: context.textTheme.labelLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  for (final question in questions.entries) ...{
                    CheckboxListTile(
                      value: question.value,
                      selected: question.value,
                      checkboxShape: const CircleBorder(),
                      fillColor: WidgetStateProperty.resolveWith(
                        (states) {
                          if (states.contains(WidgetState.selected)) {
                            return context.tokens.contentPrimaryColor;
                          }
                          return null;
                        },
                      ),
                      selectedTileColor: context.tokens.surfaceSecondaryColor,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          color: Colors.black.withOpacity(0.05),
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      title: Text(
                        question.key,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                        ),
                      ),
                      onChanged: (_) {
                        setState(
                          () {
                            questions[question.key] = !question.value;
                            if (!question.value) {
                              _selectedQuestion = question.key;
                            } else {
                              _selectedQuestion = null;
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  },
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: GradientButton(
          text: 'continue',
          onTap: _selectedQuestion == null
              ? null
              : () {
                  Navigator.pushNamed(context, SendYapUserScreen.id);
                },
        ),
      ),
    );
  }
}
