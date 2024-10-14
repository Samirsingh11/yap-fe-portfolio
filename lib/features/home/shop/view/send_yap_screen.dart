import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/shop/models/product_questions.dart';
import 'package:yap/features/home/shop/models/shop_questions.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/shop_repository.dart';
import 'package:yap/features/home/shop/view/send_yap_user_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/gradient_button.dart';

class SendYapScreen extends StatefulWidget {
  static const id = 'SendYapScreen';

  final ShopScreenProductDataPage? furtherScreensData;
  final String type;
  final Product item;

  const SendYapScreen(
      {super.key,
      required this.furtherScreensData,
      required this.type,
      required this.item});

  @override
  State<SendYapScreen> createState() => _SendYapScreenState();
}

class _SendYapScreenState extends State<SendYapScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  List<ShopQuestions> questions = [];

  int? selectedId = null;
  String? selectedPrompt;

  void _init() async {
    final ProductQuestions responseQuestions =
        await ShopRepository.instance.getQuestions(widget.type);

    setState(() {
      questions = responseQuestions.questions;
    });
  }

  @override
  void initState() {
    _init();
    WidgetsBinding.instance.addPostFrameCallback((_) {});
    super.initState();
    Globals.mixpannel?.track('send yap/poll screen',
        properties: {'product_id': widget.item.id});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: false,
          shape: UnderlineInputBorder(
            borderSide: BorderSide(
              width: 1,
              color: context.tokens.borderSecondary,
            ),
          ),
        ),
        body: questions.length == 0
            ? CustomLoader()
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 24.h),
                    SizedBox(
                      width: 269.w,
                      child: Text(
                        widget.furtherScreensData!.quePage!.title!,
                        style: context.textTheme.headlineLarge?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.furtherScreensData!.quePage!.subtitle!,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 12.h),
                      child: Column(
                        children: [
                          for (final question in questions) ...{
                            CheckboxListTile(
                              value: question.id == selectedId,
                              selected: question.id == selectedId,
                              checkboxShape: const CircleBorder(),
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return context.tokens.contentPrimaryColor;
                                  }
                                  return null;
                                },
                              ),
                              selectedTileColor:
                                  context.tokens.surfaceSecondaryColor,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                  color: Colors.black.withOpacity(0.05),
                                ),
                                borderRadius: BorderRadius.circular(8.0.r),
                              ),
                              title: Text(
                                question.text,
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: context.tokens.contentPrimaryColor,
                                ),
                              ),
                              onChanged: (_) {
                                setState(
                                  () {
                                    selectedId = question.id;
                                    selectedPrompt = question.text;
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
          child: Opacity(
              opacity: selectedId == null ? 0.50 : 1,
              child: CustomButton(
                width: 320.w,
                height: 48.h,
                ontap: selectedId == null
                    ? () {}
                    : () {
                        Navigator.pushNamed(context, SendYapUserScreen.id,
                            arguments: {
                              'productType': widget.type,
                              'questionId': selectedId,
                              'furtherScreensData': widget.furtherScreensData,
                              'product': widget.item,
                              'fromPage': SendYapScreen.id,
                              'prompt': selectedPrompt,
                            });
                      },
                child: Text(
                  widget.furtherScreensData!.quePage!.btnText!,
                  style: context.textTheme.labelLarge
                      ?.copyWith(color: context.tokens.staticWhite),
                ),
              )),
        ));
  }
}
