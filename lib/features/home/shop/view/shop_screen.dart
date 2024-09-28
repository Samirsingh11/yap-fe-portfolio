import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/shop/models/shop_screen_data.dart';

import 'package:yap/features/home/shop/models/shop_screen_product_data_detail.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/shop_repository.dart';
import 'package:yap/features/home/shop/widgets/shop_item_widget.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_shimmer.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/price_builder.dart';

class ShopScreen extends StatefulWidget {
  static const id = 'ShopScreen';
  List<Product> products;

  ShopScreen({super.key, required this.products});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool isLoading = false;

  late ShopScreenData shopScreenData =
      ShopScreenData(productsData: <String, ShopScreenProductDataPage>{
    ProductMainFeaturesEnum.sendAD.name: const ShopScreenProductDataPage(
        quePage: ShopScreenProductDataDetails(
            title: "send a YAP to someone directly",
            subtitle: 'select a YAP you want to send'),
        friendsPage: ShopScreenProductDataDetails(
            title: "send a YAP to someone directly",
            subtitle: 'select a YAP you want to send'))
  });

  void _init() async {
    try {
      final newShopScreenData =
          await ShopRepository.instance.getShopScreenData();

      if (mounted) {
        setState(() {
          shopScreenData = newShopScreenData;
        });
      }
    } catch (e) {
      handleError(e, showSnackBar: false);
    }
  }

  @override
  void initState() {
    _init();
    super.initState();

    Globals.mixpannel?.track('shop screen landed', properties: {});
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(Globals.getContext()!).tokens.staticWhite,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor:
            Theme.of(Globals.getContext()!).tokens.staticWhite,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final User _user =
        (BlocCache.getBloc<AuthBloc>().state as AuthAuthenticated).user;

    final Product? premiumProduct = widget.products.cast<Product?>().firstWhere(
          (ele) => ele?.productMainCategory == ProductMainFeaturesEnum.premium,
          orElse: () => null,
        );

    final Product? coinProduct = widget.products.cast<Product?>().firstWhere(
          (ele) => ele?.id == 3,
          orElse: () => null,
        );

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
      body: LoadingOverlay(
          isLoading: isLoading,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 32.h),
                  Text(
                    'YOUR BALANCE',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.staticWhite.withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/coin.png',
                          height: 44.91.h,
                          width: 45.8.w,
                        ),
                        SizedBox(width: 8.w),
                        BlocBuilder<InventoryBloc, InventoryState>(
                            builder: (context, state) {
                          final coins = state is InventoryStateLoaded
                              ? state.data[ProductMainFeaturesEnum.coins]
                                          ?.isLoadingOrFailed !=
                                      true
                                  ? state.data[ProductMainFeaturesEnum.coins]
                                          ?.count ??
                                      '0'
                                  : '0000'
                              : '0000';

                          return CustomShimmer(
                              baseColor: const Color(0xFFF4D35E),
                              highlightColor: const Color(0xFFD68814),
                              isLoading: state is! InventoryStateLoaded ||
                                  state.data[ProductMainFeaturesEnum.coins]
                                          ?.isLoadingOrFailed ==
                                      true,
                              child: GradientText(
                                coins.toString(),
                                style: context.textTheme.displayMedium,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF4D35E),
                                    Color(0xFFD68814)
                                  ],
                                ),
                              ));
                        })
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  for (final item in widget.products) ...{
                    if (item.type == ProductTypeEnum.coinTransaction) ...[
                      BlocBuilder<QuestionsBloc, QuestionsState>(
                        builder: (context, state) {
                          if (item.productMainCategory ==
                              ProductMainFeaturesEnum.unlockPolls) {
                            if (state is! QuestionsLoaded) {
                              return const SizedBox.shrink();
                            } else if (state.nextPollIn == null) {
                              return const SizedBox.shrink();
                            } else {
                              return Column(
                                children: [
                                  ShopItemWidget(
                                    item: item,
                                    toShowPriceButtomSheet: true,
                                    ontap: () {
                                      isLoading = !isLoading;
                                      setState(() {});
                                    },
                                    furtherScreensData:
                                        shopScreenData.productsData[
                                            item.productMainCategory.toJson()],
                                    premiumProduct: premiumProduct!,
                                    coinProduct: coinProduct!,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              );
                            }
                          } else {
                            return Column(
                              children: [
                                ShopItemWidget(
                                  item: item,
                                  ontap: () {
                                    isLoading = !isLoading;
                                    setState(() {});
                                  },
                                  toShowPriceButtomSheet: true,
                                  furtherScreensData:
                                      shopScreenData.productsData[
                                          item.productMainCategory.toJson()],
                                  premiumProduct: premiumProduct!,
                                  coinProduct: coinProduct!,
                                ),
                                const SizedBox(height: 12),
                              ],
                            );
                          }
                        },
                      ),
                    ]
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
                  // Text(
                  //   'or',
                  //   style: context.textTheme.labelSmall?.copyWith(
                  //     color: context.tokens.staticWhite,
                  //   ),
                  // ),
                  if (coinProduct != null && _user.forAppReview != true) ...[
                    Image.asset(
                      'assets/images/decorative_bar_light.png',
                      height: 16.h,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'buy coins',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.staticWhite.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                        onTap: () async {
                          await PurchaseService.instance.buyProduct(
                              PurchaseService.instance
                                  .productMap[coinProduct.refProductId]!,
                              coinProduct.productMainCategory);
                        },
                        child: Container(
                            height: 48.h,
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
                                    context,
                                    coinProduct.prefixPriceText,
                                    coinProduct.price,
                                    coinProduct.discountedPrice,
                                    coinProduct.sufficPriceText,
                                    null))))
                  ],
                ]),
          )),
    );
  }
}
