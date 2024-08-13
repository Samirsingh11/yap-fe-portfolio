import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

part 'product_details_event.dart';
part 'product_details_state.dart';

class ProductDetailsBloc
    extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  ProductRepository _repo;

  ProductDetailsBloc(this._repo) : super(ProductDetailsStateLoading()) {
    on<ProductDetailsEventInit>(_init);
  }

  void _init(
    ProductDetailsEventInit event,
    Emitter<ProductDetailsState> emit,
  ) async {
    late List<Product> products;
    try {
      products = await _repo.fetchProducts();
      Set<String> appleProductIds = Set();
      for (var ele in products) {
        if (ele.refProductId != null) appleProductIds.add(ele.refProductId!);
      }

      final Map<String, ProductMainFeaturesEnum> appleFeatureToMainFeatureMap =
          {};

      products.forEach((ele) {
        if (ele.refProductId != null) {
          appleFeatureToMainFeatureMap[ele.refProductId!] =
              ele.productMainCategory;
        }
      });

      await PurchaseService.instance
          .fetchProducts(appleProductIds, appleFeatureToMainFeatureMap);

      emit(ProductDetailsStateLoaded(products: products));
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      emit(ProductDetailsStateFailed());
    }
  }
}
