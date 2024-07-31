import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';

part 'shop_screen_product_data_detail.freezed.dart';
part 'shop_screen_product_data_detail.g.dart';

@freezed
class ShopScreenProductDataDetails with _$ShopScreenProductDataDetails {
  const factory ShopScreenProductDataDetails(
          {@Default('send a YAP to someone directly') String? title,
          @Default('select a YAP you want to send') String? subtitle,
          @Default('send') String? btnText,
          @Default('search friends') String? searchFieldPage}) =
      _ShopScreenProductDataDetails;

  factory ShopScreenProductDataDetails.fromJson(Map<String, dynamic> json) =>
      _$ShopScreenProductDataDetailsFromJson(json);
}
