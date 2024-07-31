import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';

part 'shop_screen_data.freezed.dart';
part 'shop_screen_data.g.dart';

@freezed
class ShopScreenData with _$ShopScreenData {
  const factory ShopScreenData({
    @Default('how do i get more coins?') String? coinsPageTitle,
    @Default('answer polls about your friends to win coins.')
    String? coinsPageSubtitle,
    @Default('buy coins') String? buttonAboveText,
    required Map<String, ShopScreenProductDataPage> productsData,
  }) = _ShopScreenData;

  factory ShopScreenData.fromJson(Map<String, dynamic> json) =>
      _$ShopScreenDataFromJson(json);
}
