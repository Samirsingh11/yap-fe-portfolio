import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_detail.dart';

part 'shop_screen_product_data_page.freezed.dart';
part 'shop_screen_product_data_page.g.dart';

@freezed
class ShopScreenProductDataPage with _$ShopScreenProductDataPage {
  const factory ShopScreenProductDataPage({
    required ShopScreenProductDataDetails? quePage,
    required ShopScreenProductDataDetails? friendsPage,
  }) = _ShopScreenProductDataPage;

  factory ShopScreenProductDataPage.fromJson(Map<String, dynamic> json) =>
      _$ShopScreenProductDataPageFromJson(json);
}
