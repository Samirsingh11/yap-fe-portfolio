import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/widgets/product_card_builder.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/shop/models/shop_item.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_detail.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/shop_repository.dart';
import 'package:yap/features/home/shop/view/send_yap_screen.dart';
import 'package:yap/features/home/shop/widgets/not_enough_coins.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';

class ShopItemWidget extends StatelessWidget {
  ShopItemWidget(
      {super.key,
      required this.item,
      required this.furtherScreensData,
      required this.premiumProduct,
      required this.coinProduct,
      this.ontap,
      required this.toShowPriceButtomSheet});

  final Product premiumProduct;
  final Product coinProduct;
  VoidCallback? ontap;
  final Product item;
  final bool toShowPriceButtomSheet;
  final ShopScreenProductDataPage? furtherScreensData;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => {},
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.tokens.neutral700),
          gradient: const LinearGradient(
            colors: [Color(0xFF222222), Color(0xFF333333)],
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 54,
              width: 54,
              child: Image.asset('assets/images/shop_item.png'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      item.title!,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.tokens.staticWhite,
                      ),
                    ),
                  ),
                  if (item.desc != null) ...{
                    const SizedBox(height: 4),
                    Text(
                      item.desc!,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.tokens.staticWhite.withOpacity(0.5),
                      ),
                    ),
                  }
                ],
              ),
            ),
            const SizedBox(width: 12),
            BlocBuilder<InventoryBloc, InventoryState>(
                builder: (context, state) {
              final int coins = ((state as InventoryStateLoaded)
                      .data[ProductMainFeaturesEnum.coins]
                      ?.count ??
                  0);
              // return GradientButton.compactAndRounded(
              //   text: item.price.toString(),
              //   prefixIcon: SizedBox(
              //     height: 24,
              //     width: 24,
              //     child: Image.asset('assets/images/coin.png'),
              //   ),
              //   onTap: () {
              //     // ignore: curly_braces_in_flow_control_structures
              //     if (furtherScreensData != null) if (coins >= item.price) {
              //       Navigator.pushNamed(context, SendYapScreen.id, arguments: {
              //         'furtherScreensData': furtherScreensData,
              //         'type': item.productMainCategory.toJson(),
              //         'item': item,
              //       });
              //     } else {
              //       if (toShowPriceButtomSheet) {
              //         NotEnoughCoinsButtomSheet(
              //             context, premiumProduct, coinProduct, () async {
              //           PurchaseService.instance.buyProduct(
              //               PurchaseService.instance
              //                   .productMap[premiumProduct.refProductId]!,
              //               premiumProduct.productMainCategory);
              //         });
              //       } else {
              //         showErrorSnackBar('you do not have enough coins!');
              //       }
              //     }
              //   },
              // );

              return CustomButton(
                  width: 70.w,
                  height: 36.h,
                  borderRadius: 200,
                  ontap: () async {
                    //  ignore: curly_braces_in_flow_control_structures
                    if (coins >= item.price) {
                      if (furtherScreensData != null && item.id != 6) {
                        Globals.mixpannel?.track('shop screen interaction',
                            properties: {'product_id': item.id});
                        Navigator.pushNamed(context, SendYapScreen.id,
                            arguments: {
                              'furtherScreensData': furtherScreensData,
                              'type': item.productMainCategory.toJson(),
                              'item': item,
                            });
                      } else if (item.id == 6) {
                        ontap?.call();
                        try {
                          await ShopRepository.instance.buyCoinTransaction(
                            amt: item.price,
                            productId: item.id,
                          );
                          BlocCache.getBloc<InventoryBloc>().add(
                              InventoryEventConsumer(
                                  data: ProductMainFeaturesEnum.coins,
                                  consumed: item.price.toInt()));
                          BlocCache.getBloc<QuestionsBloc>()
                              .add(QuestionsInitial());

                          Globals.mixpannel?.track('shop screen interaction',
                              properties: {'product_id': item.id});
                        } catch (_) {}
                        ontap?.call();
                      }
                    } else {
                      if (toShowPriceButtomSheet) {
                        NotEnoughCoinsButtomSheet(
                            context, premiumProduct, coinProduct, () async {
                          PurchaseService.instance.buyProduct(
                              PurchaseService.instance
                                  .productMap[premiumProduct.refProductId]!,
                              premiumProduct.productMainCategory);
                        });
                      } else {
                        showErrorSnackBar('you do not have enough coins!');
                      }
                    }
                  },
                  padding: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomImageHandler(
                        imagePath: 'assets/images/coin.png',
                        width: 23.w,
                        height: 23.h,
                        fontSizeFor: 23,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Text(
                        item.price.toInt().toString(),
                        style: context.textTheme.labelMedium
                            ?.copyWith(color: context.tokens.staticWhite),
                      )
                    ],
                  ));
            })
          ],
        ),
      ),
    );
  }
}
