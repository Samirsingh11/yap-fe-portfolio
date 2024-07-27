part of 'product_details_bloc.dart';

class ProductDetailsState {}

class ProductDetailsStateLoaded extends ProductDetailsState {
  final List<Product> products;

  ProductDetailsStateLoaded({required this.products});
}

class ProductDetailsStateLoading extends ProductDetailsState {}

class ProductDetailsStateFailed extends ProductDetailsState {}
