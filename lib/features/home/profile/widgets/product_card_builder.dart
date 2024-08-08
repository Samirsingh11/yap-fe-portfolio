import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class ProductCardBuilder extends StatefulWidget {
  const ProductCardBuilder({super.key, required this.product});

  final Product product;

  @override
  State<ProductCardBuilder> createState() => _ProductCardBuilderState();
}

class _ProductCardBuilderState extends State<ProductCardBuilder> {
  RichText priceBuilder(String prefixPriceText, int price, int? discountedPrice,
      String? suffixPriceText) {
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
  Widget build(BuildContext context) {
    return Container(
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
              errorIconPath: 'assets/images/premium_title.png',
              height: 20.h,
            ),
          ],
          if (widget.product.titleImg == null) ...[
            Image.asset(
              'assets/images/premium_title.png',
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
            style: context.textTheme.labelMedium
                ?.copyWith(color: context.tokens.staticWhite, height: 1.18.h),
          ),
          SizedBox(
            height: 12.h,
          ),
          InkWell(
              onTap: () async {
                await PurchaseService.instance.buyProduct(PurchaseService
                    .instance.productMap[widget.product.refProductId!]!);
              },
              child: Container(
                  width: 280.w,
                  height: 36.h,
                  padding:
                      EdgeInsets.symmetric(horizontal: 33.w, vertical: 6.h),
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
                          widget.product.sufficPriceText))))
        ],
      ),
    );
  }
}
