part of 'inventory_bloc.dart';

class InventoryEvent {}

class InventoryEventInit extends InventoryEvent {}

class InventoryEventUpdate extends InventoryEvent {
  final Map<ProductMainFeaturesEnum, Inventory> data;

  InventoryEventUpdate({required this.data});
}
