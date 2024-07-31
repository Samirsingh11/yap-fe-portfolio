import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/shop/models/shop_item.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_detail.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/view/send_yap_screen.dart';
import 'package:yap/features/home/shop/widgets/not_enough_coins.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/gradient_button.dart';

class ShopItemWidget extends StatelessWidget {
  const ShopItemWidget(
      {super.key,
      required this.item,
      required this.furtherScreensData,
      required this.premiumProduct});

  final Product premiumProduct;
  final Product item;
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
              return GradientButton.compactAndRounded(
                text: item.price.toString(),
                prefixIcon: SizedBox(
                  height: 24,
                  width: 24,
                  child: Image.asset('assets/images/coin.png'),
                ),
                onTap: () {
                  if (furtherScreensData != null) if (coins >= item.price) {
                    Navigator.pushNamed(context, SendYapScreen.id, arguments: {
                      'furtherScreensData': furtherScreensData,
                      'type': item.productMainCategory.toJson()
                    });
                  } else {
                    // NotEnoughCoinsButtomSheet(context, premiumProduct, () {});
                  }
                },
              );
            })
          ],
        ),
      ),
    );
  }
}
