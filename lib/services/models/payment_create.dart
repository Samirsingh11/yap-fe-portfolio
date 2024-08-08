import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';

part 'payment_create.freezed.dart';
part 'payment_create.g.dart';

@freezed
class PaymentCreateApple with _$PaymentCreateApple {
  const PaymentCreateApple._();

  factory PaymentCreateApple(
      {String? message,
      required bool success,
      @JsonKey(
        fromJson: _featuresFromJson,
      )
      Map<ProductMainFeaturesEnum, Inventory>? features}) = _PaymentCreateApple;

  factory PaymentCreateApple.fromJson(Map<String, dynamic> json) =>
      _$PaymentCreateAppleFromJson(json);
}

Map<ProductMainFeaturesEnum, Inventory> _featuresFromJson(
    Map<String, dynamic> json) {
  return json.map((key, value) => MapEntry(
      ProductMainFeaturesEnumConverter().fromJson(key),
      Inventory.fromJson(value)));
}
