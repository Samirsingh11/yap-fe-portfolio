import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/widgets/product_card_builder.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/gradient_text.dart';

void NotEnoughCoinsbottomSheet(BuildContext context, Product premiumProduct,
    Product coinProduct, VoidCallback onTap,
    {int? width, int? height}) {
  Globals.mixpannel?.track('not enough coins bottom sheet', properties: {});
  CustomBottomSheet.show(
      context: context,
      builder: (context) {
        return Container(
          height: 372.29.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w)
                    .copyWith(top: 0.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'you don’t have enough coins',
                      textAlign: TextAlign.center,
                      style: context.textTheme.labelLarge
                          ?.copyWith(color: context.tokens.contentPrimaryColor),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Text(
                      'this is a premium feature, but you can buy more coins to access the exclusive features',
                      textAlign: TextAlign.center,
                      style: context.textTheme.paragraphMedium?.copyWith(
                          color: context.tokens.contentTertiaryColor),
                    )
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      child: ProductCardBuilder(
                        product: coinProduct,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    SizedBox(
                      height: 16.h,
                    ),
                    Image.asset('assets/images/decorative_bar.png'),
                    SizedBox(
                      height: 16.h,
                    ),
                    CustomButton(
                        ontap: () {
                          premiumExplanerPopup(context, premiumProduct!, false,
                              func: () async {
                            PurchaseService.instance.buyProduct(
                                PurchaseService.instance
                                    .productMap[premiumProduct.refProductId]!,
                                premiumProduct.productMainCategory);
                            Navigator.pop(context);
                          });
                        },
                        width: 320.w,
                        height: 48.h,
                        gradientColors: [Color(0xff222222), Color(0xff000000)],
                        child: GradientText(
                          'get premium',
                          gradient: const LinearGradient(
                              colors: [Color(0xFFF4D35E), Color(0xFFD68814)]),
                          style: context.textTheme.labelXLarge,
                        )),
                  ],
                ),
              )
            ],
          ),
        );
      });
}

Widget premiumButton(BuildContext context, VoidCallback onTap,
    {int? width, int? height}) {
  return Container(
    width: 320.w,
    height: 48.h,
    decoration: ShapeDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.00, -1.00),
          end: Alignment(0, 1),
          colors: [Color(0xFF222222), Colors.black],
        ),
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1, color: Color(0xFF484848)),
          borderRadius: BorderRadius.circular(8),
        )),
    child: Center(
      child: GradientText(
        'get premium',
        style: TextStyle(
            fontFamily: 'Visby Round CF',
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            height: 1.23),
        gradient:
            LinearGradient(colors: [Color(0xFFF4D35E), Color(0xFFD68814)]),
      ),
    ),
  );
}
