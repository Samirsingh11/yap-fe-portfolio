part of 'inventory_bloc.dart';

class InventoryEvent {}

class InventoryEventInit extends InventoryEvent {}

class InventoryEventUpdate extends InventoryEvent {
  final Map<ProductMainFeaturesEnum, Inventory> data;
  final bool toAdd;

  InventoryEventUpdate({required this.data, required this.toAdd});
}

class InventoryEventLoading extends InventoryEvent {
  final List<ProductMainFeaturesEnum> toLoad;

  InventoryEventLoading({required this.toLoad});
}

class InventoryEventConsumer extends InventoryEvent {
  final ProductMainFeaturesEnum data;
  int? consumed = 1;

  InventoryEventConsumer({required this.data, this.consumed});
}
