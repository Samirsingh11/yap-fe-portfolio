import 'package:flutter/material.dart';

RichText priceBuilder(
    BuildContext context,
    String prefixPriceText,
    double price,
    double? discountedPrice,
    String? suffixPriceText,
    TextStyle? style) {
  return RichText(
    text: TextSpan(
      children: <TextSpan>[
        TextSpan(
          text: prefixPriceText + ' ',
          style: style ??
              Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
        ),
        TextSpan(
          text: discountedPrice != null ? '\$$discountedPrice ' : '',
          style: style != null
              ? style.copyWith(
                  color: style.color?.withOpacity(0.7),
                  decoration: discountedPrice != null
                      ? TextDecoration.lineThrough
                      : TextDecoration.none)
              : Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onBackground
                        .withOpacity(0.7),
                    decoration: discountedPrice != null
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
        ),
        TextSpan(
          text: '\$$price',
          style: style ??
              Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
        ),
        if (suffixPriceText != null)
          TextSpan(
            text: suffixPriceText,
            style: style ??
                Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
          ),
      ],
    ),
  );
}
