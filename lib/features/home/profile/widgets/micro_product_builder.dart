import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class MicroProductBuilder extends StatefulWidget {
  MicroProductBuilder({super.key, required this.product});

  Product product;

  @override
  State<MicroProductBuilder> createState() => _MicroProductBuilderState();
}

class _MicroProductBuilderState extends State<MicroProductBuilder> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
      if (state is! InventoryStateLoaded) {
        return Container();
      }

      return Container(
        width: 156,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: context.tokens.borderPrimary),
        ),
        child: Row(
          children: [
            GradientButton.icon(
              icon: CustomSvgIcon(
                widget.product.iconImg ?? 'assets/images/app_logo.png',
                height: 34.h,
                width: 34.w,
              ),
              onTap: () {},
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.title!,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.tokens.contentPrimaryColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  state.data[widget.product.productMainCategory]?.isValid ==
                          true
                      ? state.data[widget.product.productMainCategory]!
                          .getExpiryString!
                      : widget.product.desc!,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
