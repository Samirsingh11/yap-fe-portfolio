import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/loading_overlay.dart';

class MicroProductBuilder extends StatefulWidget {
  MicroProductBuilder({super.key, required this.product});

  Product product;

  @override
  State<MicroProductBuilder> createState() => _MicroProductBuilderState();
}

class _MicroProductBuilderState extends State<MicroProductBuilder> {
  final Map<ProductMainFeaturesEnum, String> iconMap = {
    ProductMainFeaturesEnum.coins: 'assets/images/micro_coins.png',
    ProductMainFeaturesEnum.hint: 'assets/images/micro_hints.png',
    ProductMainFeaturesEnum.reveal: 'assets/images/micro_reveal.png'
  };

  @override
  Widget build(BuildContext context) {
    bool isLoading = false;
    return BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
      return InkWell(
          onTap: () {
            if (state is InventoryStateLoaded) {
              if (state.data[widget.product.productMainCategory]?.isValid !=
                  true)
                PurchaseService.instance.buyProduct(PurchaseService
                    .instance.productMap[widget.product.refProductId!]!);
            }
          },
          child: Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: context.tokens.borderPrimary),
            ),
            child: Row(
              children: [
                // GradientButton.icon(
                //   icon: CustomSvgIcon(
                //     widget.product.iconImg ?? 'assets/images/app_logo.png',
                //     height: 34.h,
                //     width: 34.w,
                //   ),
                //   onTap: () {},
                // ),
                if (widget.product.iconImg != null)
                  CustomCachedNetworkImage(
                    url: widget.product.iconImg,
                    isCircle: true,
                    width: 34.h,
                    height: 34.h,
                  ),
                if (widget.product.iconImg == null &&
                    iconMap[widget.product.productMainCategory] != null)
                  Image.asset(
                    iconMap[widget.product.productMainCategory]!,
                    width: 34.h,
                    height: 34.h,
                  ),
                if (widget.product.iconImg == null &&
                    iconMap[widget.product.productMainCategory] == null)
                  GradientButton.icon(
                    icon: Image.asset(
                      'assets/images/app_logo.png',
                      height: 34.h,
                      width: 34.w,
                    ),
                    onTap: () {},
                  ),
                SizedBox(width: 10.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlocBuilder<InventoryBloc, InventoryState>(
                        builder: (context, state) {
                      if (state is! InventoryStateLoaded) {
                        return Text(
                          widget.product.title!,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.tokens.contentPrimaryColor,
                          ),
                        );
                      }
                      final title = state
                                  .data[widget.product.productMainCategory]
                                  ?.isValid ==
                              true
                          ? widget.product.title!
                              .replaceAll(RegExp(r'[0-9\s]'), '')
                          : widget.product.title!;
                      return Text(
                        title,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                        ),
                      );
                    }),
                    SizedBox(height: 4.h),
                    BlocBuilder<InventoryBloc, InventoryState>(
                        builder: (context, state) {
                      if (state is! InventoryStateLoaded) {
                        return CustomLoader();
                      }
                      return Text(
                        state.data[widget.product.productMainCategory]
                                ?.getExpiryString ??
                            widget.product.desc!,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: state.data[widget.product.productMainCategory]
                                      ?.isValid !=
                                  true
                              ? context.tokens.contentTagColor
                              : context.tokens.contentTertiaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    })
                  ],
                ),
              ],
            ),
          ));
    });
  }
}
