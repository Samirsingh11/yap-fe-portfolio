import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/widgets/subscription_product_page.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_popup_widget.dart';
import 'package:yap/widgets/custom_shimmer.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/price_builder.dart';

class ProductCardBuilder extends StatefulWidget {
  const ProductCardBuilder({super.key, required this.product, this.onTap});

  final Product product;

  final VoidCallback? onTap;

  @override
  State<ProductCardBuilder> createState() => _ProductCardBuilderState();
}

class _ProductCardBuilderState extends State<ProductCardBuilder> {
  RichText priceBuilder(String prefixPriceText, double price,
      double? discountedPrice, String? suffixPriceText) {
    return RichText(
      text: TextSpan(
        children: <TextSpan>[
          TextSpan(
              text: prefixPriceText + ' ',
              style: context.textTheme.labelMedium
                  ?.copyWith(color: context.tokens.staticBlack)),
          TextSpan(
              text: discountedPrice != null ? '\$$discountedPrice ' : '',
              style: context.textTheme.labelMedium?.copyWith(
                  color: context.tokens.staticBlack.withOpacity(0.7),
                  decoration: discountedPrice != null
                      ? TextDecoration.lineThrough
                      : TextDecoration.none)),
          TextSpan(
              text: '\$$price',
              style: context.textTheme.labelMedium
                  ?.copyWith(color: context.tokens.staticBlack)),
          if (suffixPriceText != null)
            TextSpan(
                text: suffixPriceText,
                style: context.textTheme.labelMedium
                    ?.copyWith(color: context.tokens.staticBlack)),
        ],
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return GestureDetector(
        onTap: () {
          Globals.mixpannel?.track('product card clicked',
              properties: {'product_id': widget.product.refProductId});
          if (widget.product.productMainCategory ==
              ProductMainFeaturesEnum.premium) {
            premiumExplanerPopup(context, widget.product, true);
          }
        },
        child: Container(
          width: 320.w,
          height: 150.29.h,
          decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                side: BorderSide(width: 1.w),
                borderRadius: BorderRadius.circular(12.r),
              ),
              gradient: const LinearGradient(
                colors: [Color(0xFF000000), Color(0xFF302F2F)],
              )),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.product.titleImg != null) ...[
                CustomCachedNetworkImage(
                  url: widget.product.titleImg,
                  errorIconPath: widget.product.productMainCategory ==
                          ProductMainFeaturesEnum.coins
                      ? 'assets/images/product_card_yap_coins.png'
                      : 'assets/images/yap_premium_new_icon.png',
                  height: 20.h,
                ),
              ],
              if (widget.product.titleImg == null) ...[
                Image.asset(
                  widget.product.productMainCategory ==
                          ProductMainFeaturesEnum.coins
                      ? 'assets/images/product_card_yap_coins.png'
                      : 'assets/images/yap_premium_new_icon.png',
                  height: 20.h,
                )
              ],
              SizedBox(
                height: 12.h,
              ),
              Text(
                widget.product.desc ??
                    'upgrade to Yap premium and get up to 10x more hints, coins and reveals',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.staticWhite, height: 1.18.h),
              ),
              SizedBox(
                height: 12.h,
              ),
              InkWell(onTap: () async {
                Globals.mixpannel?.track('product card button clicked',
                    properties: {'product_id': widget.product.refProductId});
                premiumExplanerPopup(context, widget.product, false,
                    func: () async {
                  await PurchaseService.instance.buyProduct(
                      PurchaseService
                          .instance.productMap[widget.product.refProductId!]!,
                      widget.product.productMainCategory);
                  widget.onTap?.call();
                });
              }, child: BlocBuilder<InventoryBloc, InventoryState>(
                builder: (context, state) {
                  final isLoading = state is! InventoryStateLoaded
                      ? true
                      : (state as InventoryStateLoaded)
                              .data[widget.product.productMainCategory]
                              ?.isLoadingOrFailed ==
                          true;
                  return CustomShimmer(
                      isLoading: isLoading,
                      baseColor: const Color(0xFFF4D35E),
                      highlightColor: const Color(0xFFD68814),
                      child: Container(
                          width: 280.w,
                          height: 36.h,
                          padding: EdgeInsets.symmetric(
                              horizontal: 33.w, vertical: 6.h),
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
                                  widget.product.prefixPriceText,
                                  widget.product.price,
                                  widget.product.discountedPrice,
                                  widget.product.sufficPriceText))));
                },
              ))
            ],
          ),
        ));
  }
}

void premiumExplanerPopup(
    BuildContext context, Product product, bool requiredHere,
    {Function? func}) async {
  if (product.productMainCategory != ProductMainFeaturesEnum.premium) {
    await func?.call();
    return;
  }

  if (Constants.showPremiumPage == true) {
    Globals.mixpannel?.track('product explainer',
        properties: {'product_id': product.id, 'premium_page': true});
    Navigator.pushNamed(context, PremiumProductDetailPage.id, arguments: {
      'product': product,
      'requiredHere': requiredHere,
      'func': func,
    });
    return;
  }
  if (!requiredHere && Constants.showPremiumPopUpOnPayButton != true) {
    await func?.call();
    return;
  }

  Globals.mixpannel?.track('product explainer',
      properties: {'product_id': product.id, 'premium_pop_up': true});
  customPopupWidget(
    context,
    builder: (context) => Container(
        width: 321.w,
        height: (Constants.showPremiumPopupTos ? 446.81.h : 415.81.h) +
            (Constants.showPremiumPopupTos ? 18.h : 0.h),
        decoration: ShapeDecoration(
          gradient: const LinearGradient(
            begin: Alignment(0.00, -0.8),
            end: Alignment(0, 1),
            colors: [
              Color.fromARGB(8, 244, 212, 94),
              Color(0xFFF4D35E),
              Color(0xffD68814),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Center(
            child: Container(
          width: 320.w,
          height: (Constants.showPremiumPopupTos ? 445.81.h : 414.81.h) +
              (Constants.showPremiumPopupTos ? 18.h : 0.h),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(0.00, -1.00),
              end: Alignment(0, 1),
              colors: [Color(0xFF191919), Color(0xFF030303)],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                  top: 20,
                  right: 20,
                  child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: CustomImageHandler(
                        fontSizeFor: 31,
                        width: 22.w,
                        height: 22.h,
                        imagePath: 'assets/images/premium_card_cross.png',
                      ))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 48.h)
                    .copyWith(bottom: 24.h),
                child: Center(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GradientText(
                      Constants.premiumExplainerCardPopupTitle,
                      style: GoogleFonts.instrumentSerif().copyWith(
                        fontSize: 36.sp,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.50,
                        height: 1.h,
                        decoration: TextDecoration.none,
                      ),
                      alignCenter: true,
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFF4D35E),
                          Color(0xFFFF7B07),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 15.h,
                    ),
                    FlutterCarousel(
                      options: FlutterCarouselOptions(
                          height: 208.81.h,
                          enableInfiniteScroll: true,
                          autoPlayInterval: Duration(seconds: 4),
                          indicatorMargin: 2.w,
                          slideIndicator: CircularSlideIndicator(
                              slideIndicatorOptions: SlideIndicatorOptions(
                                  indicatorRadius: 3.r,
                                  padding: EdgeInsets.all(2),
                                  itemSpacing: 12.w)),
                          autoPlay: true),
                      items: List<Widget>.generate(
                          Constants.premiumSubtitles.length, (index) {
                        return Builder(
                          builder: (BuildContext context) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomImageHandler(
                                  fontSizeFor: 31,
                                  width: 170.w,
                                  height: 120.h,
                                  shape: BoxShape.rectangle,
                                  imagePath: Constants.premiumCardImg[index],
                                  imageUrl:
                                      Constants.premiumIconsUrls.length > index
                                          ? Constants.premiumIconsUrls[index]
                                          : null,
                                ),
                                Text(
                                  Constants.premiumSubtitles[index],
                                  style: context.textTheme.labelXLarge
                                      ?.copyWith(
                                          decoration: TextDecoration.none,
                                          color: context.tokens.staticWhite),
                                ),
                              ],
                            );
                          },
                        );
                      }),
                    ),
                    SizedBox(
                      height: 32.h,
                    ),
                    GestureDetector(
                        onTap: () async {
                          Navigator.pop(context);
                          await func?.call();
                          if (requiredHere) {
                            PurchaseService.instance.buyProduct(
                                PurchaseService
                                    .instance.productMap[product.refProductId]!,
                                product.productMainCategory);
                          }
                        },
                        child: Container(
                          width: 280.w,
                          height: 42.h,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 33, vertical: 12),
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
                                  product.prefixPriceText,
                                  product.price,
                                  product.discountedPrice,
                                  product.sufficPriceText,
                                  context.textTheme.labelMedium?.copyWith(
                                      color: context.tokens.staticBlack))),
                        )),
                    if (Constants.showPremiumPopupTos) ...[
                      SizedBox(
                        height: 12.h,
                      ),
                      Expanded(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                            Material(
                                color: Colors.transparent,
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'to manage subscription see\n',
                                        style: context.textTheme.paragraphMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.sp,
                                          height: 1.5.h,
                                          color: context
                                              .tokens.contentTertiaryColor,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'privacy policy',
                                        recognizer: isNullOrBlank(
                                                Constants.privacyPolicyLink)
                                            ? null
                                            : (TapGestureRecognizer()
                                              ..onTap = () => launchUrl(
                                                    Uri.parse(Constants
                                                        .privacyPolicyLink),
                                                    mode: Constants.inAppWebView
                                                        ? LaunchMode
                                                            .platformDefault
                                                        : LaunchMode
                                                            .externalApplication,
                                                  )),
                                        style: context.textTheme.paragraphMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.sp,
                                          height: 0.77.h,
                                          color: context
                                              .tokens.contentTertiaryColor,
                                          decoration: TextDecoration.underline,
                                          decorationColor: context
                                              .tokens.contentTertiaryColor,
                                          decorationThickness: 1,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' & ',
                                        style: context.textTheme.paragraphMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.sp,
                                          height: 0.77.h,
                                          color: context
                                              .tokens.contentTertiaryColor,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'TOS',
                                        recognizer:
                                            isNullOrBlank(Constants.tncLink)
                                                ? null
                                                : (TapGestureRecognizer()
                                                  ..onTap = () => launchUrl(
                                                        Uri.parse(
                                                            Constants.tncLink),
                                                        mode: Constants
                                                                .inAppWebView
                                                            ? LaunchMode
                                                                .platformDefault
                                                            : LaunchMode
                                                                .externalApplication,
                                                      )),
                                        style: context.textTheme.paragraphMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14.sp,
                                                height: 0.77.h,
                                                color: context.tokens
                                                    .contentTertiaryColor,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor: context.tokens
                                                    .contentTertiaryColor,
                                                decorationThickness: 1),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                )),
                          ]))
                    ]
                  ],
                )),
              )
            ],
          ),
        ))),
  );
}
