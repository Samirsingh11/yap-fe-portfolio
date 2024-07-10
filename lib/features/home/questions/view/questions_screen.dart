import 'package:flutter/material.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_option.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  static const _switchDuration = Duration(milliseconds: 750);
  static const _curve = Curves.easeInOutCubic;

  int totalQuestions = 12;

  late final PageController _contentPageController;

  void _nextQuestion() async {
    final nextPage = _contentPageController.page!.round() + 1;

    if (nextPage == totalQuestions) return;

    await _contentPageController.animateToPage(
      nextPage,
      duration: _switchDuration,
      curve: _curve,
    );
  }

  @override
  void initState() {
    super.initState();
    _contentPageController = PageController();
  }

  @override
  void dispose() {
    _contentPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: _nextQuestion,
        child: const Icon(Icons.skip_next),
      ),
      body: PageView.builder(
        controller: _contentPageController,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        itemBuilder: (context, index) => _QuestionView(
          question: Question(
            id: '1',
            color: Colors.red,
            text: 'always wanted to be friends with them',
            setNumber: 1,
            totalOptions: 12,
            imgUrl: 'https://picsum.photos/seed/3332132/1600/900',
            options: [
              QuestionOption(
                id: '1',
                type: 'type',
                name: 'abc dsandsakj k dsakj dkajs kj kads ',
              ),
              QuestionOption(
                id: '2',
                type: 'type',
                name: 'Naman',
              ),
              QuestionOption(
                id: '3',
                type: 'type',
                name: 'Jaons',
              ),
              QuestionOption(
                id: '4',
                type: 'type',
                name: 'Hardik',
              ),
            ],
          ),
          switchDuration: _switchDuration,
          curve: _curve,
          currQuestionNumber: index,
          totalQuestionsCount: totalQuestions,
        ),
        itemCount: totalQuestions,
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.switchDuration,
    required this.curve,
    required this.currQuestionNumber,
    required this.totalQuestionsCount,
  });

  final Question question;
  final Duration switchDuration;
  final Curve curve;
  final int currQuestionNumber;
  final int totalQuestionsCount;

  Widget _buildOption(
    BuildContext context, {
    required QuestionOption option,
  }) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFDADADA),
            offset: Offset(0, 4),
            blurRadius: 0,
            spreadRadius: 0,
            blurStyle: BlurStyle.inner,
          ),
        ],
        color: context.tokens.staticWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CustomCachedNetworkImage(
            url: option.imageUrl,
            padding: 0,
            isCircle: true,
            height: 36,
            width: 36,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              option.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: context.tokens.staticBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: question.color,
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ).copyWith(
          top: CenteredTabBar.getTopPadding(context),
        ),
        child: Column(
          children: [
            LinearProgressIndicator(
              backgroundColor: context.tokens.staticWhite.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation(
                context.tokens.staticWhite,
              ),
              value: currQuestionNumber / totalQuestionsCount,
              borderRadius: BorderRadius.circular(99),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: context.tokens.staticWhite,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFDADADA),
                    offset: Offset(0, 2),
                    blurRadius: 0,
                    spreadRadius: 0,
                    blurStyle: BlurStyle.inner,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                ).copyWith(top: 2, bottom: 4),
                child: Text(
                  '${currQuestionNumber.toString().padLeft(2, '0')}/${totalQuestionsCount.toString().padLeft(2, '0')}',
                  textAlign: TextAlign.center,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.staticBlack,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 56),
            Container(
              height: 120,
              width: 120,
              color: Colors.black,
            ),
            const SizedBox(height: 32),
            Text(
              question.text,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.staticWhite,
              ),
            ),
            const SizedBox(height: 68),
            Row(
              children: [
                Expanded(
                  child: _buildOption(context, option: question.options[0]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildOption(context, option: question.options[1]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildOption(context, option: question.options[2]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildOption(context, option: question.options[3]),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                // GradientButton.icon(
                //   text: 'shuffle',
                //   onTap: () {},
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
