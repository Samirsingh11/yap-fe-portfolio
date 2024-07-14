import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yap/features/home/shop/models/shop_item.dart';
import 'package:yap/features/home/shop/widgets/shop_item_widget.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/gradient_text.dart';

class ShopScreen extends StatefulWidget {
  static const id = 'ShopScreen';

  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(Globals.context).tokens.staticWhite,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Theme.of(Globals.context).tokens.staticWhite,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: update items from backend
    const List<ShopItem> items = [
      ShopItem(
        id: 1,
        title: 'send a YAP to anyone directly',
        subTitle: 'your name is secret',
        price: 750,
      ),
      ShopItem(
        id: 2,
        title: 'send a question to someone',
        subTitle: 'be one of the option',
        price: 250,
      ),
      ShopItem(id: 3, title: 'to unlock polls', price: 250),
    ];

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
          'shop',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 32),
            Text(
              'YOUR BALANCE',
              style: context.textTheme.labelMedium?.copyWith(
                color: context.tokens.staticWhite.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/coin.png'),
                  const SizedBox(width: 8),
                  // TODO: replace coin
                  GradientText(
                    '100',
                    style: context.textTheme.displayMedium,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF4D35E), Color(0xFFD68814)],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 40),
            for (final item in items) ...{
              ShopItemWidget(item: item),
              const SizedBox(height: 12),
            },
            const SizedBox(height: 28),
            Text(
              'how do i get more coins?',
              style: context.textTheme.labelLarge?.copyWith(
                color: context.tokens.staticWhite,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'answer polls about your friends to win coins.',
              style: context.textTheme.labelMedium?.copyWith(
                color: context.tokens.staticWhite.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'or',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.staticWhite,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'buy coins',
              style: context.textTheme.labelMedium?.copyWith(
                color: context.tokens.staticWhite.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: MediaQuery.sizeOf(context).width,
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                gradient: const LinearGradient(
                  colors: [Color(0xFFF4D35E), Color(0xFFD68814)],
                ),
              ),
              child: Text.rich(
                TextSpan(
                  text: 'get 1000 coins at ',
                  children: [
                    TextSpan(
                      text: '\$5.99 ',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.tokens.staticBlack.withOpacity(0.7),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const TextSpan(text: '\$3.99'),
                  ],
                ),
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.staticBlack,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
