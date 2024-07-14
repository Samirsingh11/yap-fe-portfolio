import 'package:flutter/material.dart';
import 'package:yap/features/home/shop/models/shop_item.dart';
import 'package:yap/features/home/shop/view/send_yap_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/gradient_button.dart';

class ShopItemWidget extends StatelessWidget {
  const ShopItemWidget({
    super.key,
    required this.item,
  });

  final ShopItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, SendYapScreen.id),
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
                      item.title,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.tokens.staticWhite,
                      ),
                    ),
                  ),
                  if (item.subTitle != null) ...{
                    const SizedBox(height: 4),
                    Text(
                      item.subTitle!,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.tokens.staticWhite.withOpacity(0.5),
                      ),
                    ),
                  }
                ],
              ),
            ),
            const SizedBox(width: 12),
            GradientButton.compactAndRounded(
              text: item.price.toString(),
              prefixIcon: SizedBox(
                height: 24,
                width: 24,
                child: Image.asset('assets/images/coin.png'),
              ),
              onTap: () {},
            )
          ],
        ),
      ),
    );
  }
}
