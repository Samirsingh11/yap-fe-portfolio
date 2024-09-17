import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_corner/smooth_corner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/price_builder.dart';

class PremiumProductDetailPage extends StatefulWidget {
  static const id = 'PremiumProductDetailPage';

  const PremiumProductDetailPage(
      {super.key,
      required this.requiredHere,
      this.func,
      required this.product});

  final Product product;
  final bool requiredHere;
  final Function? func;

  @override
  State<PremiumProductDetailPage> createState() =>
      _PremiumProductDetailPageState();
}

class _PremiumProductDetailPageState extends State<PremiumProductDetailPage> {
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
            'get premium',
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
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
              child: GradientText(
                'enjoy exclusive perks',
                style: GoogleFonts.instrumentSerif().copyWith(
                  fontSize: 36.sp,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.50,
                ),
                alignCenter: true,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF7B07), Color(0xFFF4D35E)],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      cardBuilder(context, 0),
                      cardBuilder(context, 1)
                    ],
                  ),
                  SizedBox(
                    height: 16.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      cardBuilder(context, 3),
                      cardBuilder(context, 2)
                    ],
                  ),
                  SizedBox(
                    height: 16.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      cardBuilder(context, 4, expanded: true),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 16.h,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w)
                  .copyWith(bottom: 10.h),
              child: Column(
                children: [
                  GestureDetector(
                      onTap: () async {
                        Navigator.pop(context);
                        await widget.func?.call();
                        if (widget.requiredHere) {
                          PurchaseService.instance.buyProduct(
                              PurchaseService.instance
                                  .productMap[widget.product.refProductId]!,
                              widget.product.productMainCategory);
                        }
                      },
                      child: Container(
                        width: 280.w,
                        height: 42.h,
                        // padding: const EdgeInsets.symmetric(
                        // horizontal: 33, vertical: 12),
                        clipBehavior: Clip.antiAlias,
                        decoration: ShapeDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment(0.00, 1.00),
                            end: Alignment(0, -1),
                            colors: [Color(0xFFF4D35E), Color(0xFFD58814)],
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                        ),
                        child: Center(
                            child: priceBuilder(
                                context,
                                widget.product.prefixPriceText,
                                widget.product.price,
                                widget.product.discountedPrice,
                                widget.product.sufficPriceText,
                                context.textTheme.labelMedium?.copyWith(
                                    color: context.tokens.staticBlack))),
                      )),
                  SizedBox(
                    height: 8.h,
                  ),
                  Text(
                    'you can cancel your subscription anytime',
                    style: context.textTheme.paragraphSmall
                        ?.copyWith(color: context.tokens.contentTertiaryColor),
                  )
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Material(
                  color: Colors.transparent,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'to manage subscription see ',
                          style: context.textTheme.paragraphMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                            height: 1.5.h,
                            color: context.tokens.contentTertiaryColor,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        TextSpan(
                          text: 'privacy policy',
                          recognizer: isNullOrBlank(Constants.privacyPolicyLink)
                              ? null
                              : (TapGestureRecognizer()
                                ..onTap = () => launchUrl(
                                      Uri.parse(Constants.privacyPolicyLink),
                                      mode: Constants.inAppWebView
                                          ? LaunchMode.platformDefault
                                          : LaunchMode.externalApplication,
                                    )),
                          style: context.textTheme.paragraphMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                            height: 0.77.h,
                            color: context.tokens.contentTertiaryColor,
                            decoration: TextDecoration.underline,
                            decorationColor:
                                context.tokens.contentTertiaryColor,
                            decorationThickness: 1,
                          ),
                        ),
                        TextSpan(
                          text: ' & ',
                          style: context.textTheme.paragraphMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                            height: 0.77.h,
                            color: context.tokens.contentTertiaryColor,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        TextSpan(
                          text: 'TOS',
                          recognizer: isNullOrBlank(Constants.tncLink)
                              ? null
                              : (TapGestureRecognizer()
                                ..onTap = () => launchUrl(
                                      Uri.parse(Constants.tncLink),
                                      mode: Constants.inAppWebView
                                          ? LaunchMode.platformDefault
                                          : LaunchMode.externalApplication,
                                    )),
                          style: context.textTheme.paragraphMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 14.sp,
                              height: 0.77.h,
                              color: context.tokens.contentTertiaryColor,
                              decoration: TextDecoration.underline,
                              decorationColor:
                                  context.tokens.contentTertiaryColor,
                              decorationThickness: 1),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  )),
            )
          ],
        ));
  }

  Widget cardBuilder(BuildContext context, int index, {bool? expanded}) {
    return Container(
      // color: const Color(0xff1A1A1A),
      decoration: ShapeDecoration(
        color: const Color(0xff1A1A1A),
        shape: SmoothRectangleBorder(
          smoothness: 1,
          side: const BorderSide(
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8.3.r),
        ),
      ),
      height: expanded == true ? 120.01.h : 120.h,
      width: expanded == true ? 320.w : 152.w,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomImageHandler(
              fontSizeFor: 31,
              width: expanded == true ? 92.87.w : 88.23.w,
              height: expanded == true ? 64.h : 60.8.h, //1.45109375
              shape: BoxShape.rectangle,
              imagePath: Constants.premiumCardImg[index],
              imageUrl: Constants.premiumIconsUrls.length > index
                  ? Constants.premiumIconsUrls[index]
                  : null,
              toFitImage: true,
            ),
            // SizedBox(
            //   height: 10.h,
            // ),
            Text(
              Constants.premiumSubtitles[index],
              style: context.textTheme.labelSmall?.copyWith(
                decoration: TextDecoration.none,
                color: context.tokens.staticWhite,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
