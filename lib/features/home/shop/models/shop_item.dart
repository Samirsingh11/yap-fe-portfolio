import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop_item.freezed.dart';
part 'shop_item.g.dart';

@freezed
class ShopItem with _$ShopItem {
  const factory ShopItem({
    required int id,
    required String title,
    String? subTitle,
    required int price,
  }) = _ShopItem;

  factory ShopItem.fromJson(Map<String, dynamic> json) =>
      _$ShopItemFromJson(json);
}
