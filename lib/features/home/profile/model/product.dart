import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
class Product with _$Product {
  const Product._();

  factory Product({
    required int id,
    String? title,
    String? desc,
    String? titleImg,
    String? iconImg,
    String? refProductId,
    required double price,
    double? discountedPrice,
    required String prefixPriceText,
    String? sufficPriceText,
    @ProductTypeEnumConverter() required ProductTypeEnum type,
    @ProductMainFeaturesEnumConverter()
    required ProductMainFeaturesEnum productMainCategory,
    @Default(false) bool isMainScreen,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}

class ProductTypeEnumConverter
    implements JsonConverter<ProductTypeEnum, String> {
  const ProductTypeEnumConverter();

  @override
  ProductTypeEnum fromJson(String json) => ProductTypeEnum.fromName(json);

  @override
  String toJson(ProductTypeEnum object) => object.name;
}

class ProductMainFeaturesEnumConverter
    implements JsonConverter<ProductMainFeaturesEnum, String> {
  const ProductMainFeaturesEnumConverter();

  @override
  ProductMainFeaturesEnum fromJson(String json) =>
      ProductMainFeaturesEnum.fromName(json);

  @override
  String toJson(ProductMainFeaturesEnum object) => object.name;
}
