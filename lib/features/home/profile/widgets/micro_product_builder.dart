import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_shimmer.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';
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
    ProductMainFeaturesEnum.reveal: 'assets/images/micro_reveal.png',
    ProductMainFeaturesEnum.rewind: 'assets/images/rewind_logo.png'
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
      return BlocBuilder<InventoryBloc, InventoryState>(
          builder: (context, state) {
        print(
            'product: ${widget.product.title}, isValid: ${(state is InventoryStateLoaded) ? state.data[widget.product.productMainCategory]?.isValid : 'undefined'}, title:${widget.product.title}');
        final title = ((state is InventoryStateLoaded)
                ? state.data[widget.product.productMainCategory]?.isValid ==
                        true
                    ? widget.product.title!.replaceAll(RegExp(r'[0-9\s]'), '')
                    : widget.product.title
                : widget.product.title) ??
            'loading';

        final subtitleText = ((state is InventoryStateLoaded)
                ? state.data[widget.product.productMainCategory]
                        ?.getExpiryString ??
                    widget.product.desc
                : widget.product.desc) ??
            'loading';
        final toBuy = (state is InventoryStateLoaded)
            ? state.data[widget.product.productMainCategory]?.isValid == true
            : true;

        final isLoading = (state is InventoryStateLoaded)
            ? state.data[widget.product.productMainCategory]
                    ?.isLoadingOrFailed ==
                true
            : true;

        return Container(
          width: 136.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: context.tokens.borderPrimary),
          ),
          child: InkWell(
              onTap: () {
                if (state is InventoryStateLoaded &&
                    state.data[widget.product.productMainCategory]
                            ?.isLoadingOrFailed !=
                        true) {
                  if (state.data[widget.product.productMainCategory]?.isValid !=
                      true) {
                    PurchaseService.instance.buyProduct(
                        PurchaseService
                            .instance.productMap[widget.product.refProductId!]!,
                        widget.product.productMainCategory);
                  }
                }
              },
              child: Padding(
                  padding: const EdgeInsets.all(12),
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

                      CustomShimmer(
                          isLoading: isLoading,
                          child: CustomImageHandler(
                            fontSizeFor: 34,
                            imageUrl: widget.product.iconImg,
                            imagePath:
                                iconMap[widget.product.productMainCategory] ??
                                    Constants.profilePicErrorPngPath,
                            width: 36.w,
                            height: 36.h,
                          )),

                      SizedBox(width: 10.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // BlocBuilder<InventoryBloc, InventoryState>(
                          //     builder: (context, state) {
                          //   if (state is! InventoryStateLoaded) {
                          //     return Text(
                          //       widget.product.title!,
                          //       style: context.textTheme.labelMedium?.copyWith(
                          //         color: context.tokens.contentPrimaryColor,
                          //       ),
                          //     );
                          //   }
                          //   final title = state.data[widget.product.productMainCategory]
                          //               ?.isValid ==
                          //           true
                          //       ? widget.product.title!
                          //           .replaceAll(RegExp(r'[0-9\s]'), '')
                          //       : widget.product.title!;
                          //   return
                          // }),
                          CustomShimmer(
                            isLoading: isLoading,
                            child: Text(
                              title,
                              style: context.textTheme.labelMedium?.copyWith(
                                color: context.tokens.contentPrimaryColor,
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          // BlocBuilder<InventoryBloc, InventoryState>(
                          //     builder: (context, state) {
                          //   if (state is! InventoryStateLoaded) {
                          //     return CustomLoader();
                          //   }
                          //   return ;
                          // })
                          CustomShimmer(
                              isLoading: isLoading,
                              child: Text(
                                subtitleText,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: !toBuy
                                      ? context.tokens.contentTagColor
                                      : context.tokens.contentTertiaryColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ))
                        ],
                      ),
                    ],
                  ))),
        );
      });
    });
  }
}
