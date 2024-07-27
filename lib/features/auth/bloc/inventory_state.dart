part of 'inventory_bloc.dart';

class InventoryState {}

class InventoryStateLoading extends InventoryState {}

class InventoryStateLoaded extends InventoryState {
  final Map<ProductMainFeaturesEnum, Inventory> data;

  InventoryStateLoaded({required this.data});
}

class InventoryStateFailed extends InventoryState {}
