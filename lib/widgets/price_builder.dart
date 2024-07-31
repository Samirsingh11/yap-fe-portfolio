import 'package:flutter/material.dart';

RichText priceBuilder(
  BuildContext context,
  String prefixPriceText,
  int price,
  int? discountedPrice,
  String? suffixPriceText,
) {
  return RichText(
    text: TextSpan(
      children: <TextSpan>[
        TextSpan(
          text: prefixPriceText + ' ',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onBackground,
              ),
        ),
        TextSpan(
          text: discountedPrice != null ? '\$$discountedPrice ' : '',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
                decoration: discountedPrice != null
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
        ),
        TextSpan(
          text: '\$$price',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onBackground,
              ),
        ),
        if (suffixPriceText != null)
          TextSpan(
            text: suffixPriceText,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onBackground,
                ),
          ),
      ],
    ),
  );
}