import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

part 'inventory_event.dart';
part 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final ProductRepository _repo;
  InventoryBloc(this._repo) : super(InventoryStateLoaded(data: {})) {
    on<InventoryEventInit>(_init);
    on<InventoryEventUpdate>(_onInventoryUpdate);
    on<InventoryEventLoading>(setLoading);
    on<InventoryEventConsumer>(inventoryConsumer);
  }

  void inventoryConsumer(
      InventoryEventConsumer event, Emitter<InventoryState> emit) async {
    final oldData = (state as InventoryStateLoaded).data;
    dynamic newData = oldData;
    if (oldData[event.data] != null && oldData[event.data]?.count != null) {
      final count = oldData[event.data]!.count! - (event.consumed ?? 1);
      final consumedData = oldData[event.data]!.copyWith(count: count);
      newData = {...oldData, event.data: consumedData};
    }

    emit(InventoryStateLoaded(data: newData));
  }

  void setLoading(
      InventoryEventLoading event, Emitter<InventoryState> emit) async {
    emit(InventoryStateLoading());
  }

  void _init(InventoryEvent event, Emitter<InventoryState> emit) async {
    emit(InventoryStateLoading());
    try {
      final Map<ProductMainFeaturesEnum, Inventory> data =
          await _repo.fetchInventory();
      emit(InventoryStateLoaded(data: data));
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
      emit(InventoryStateFailed());
    }
  }

  Inventory _updateOrCreateInventory(
      Inventory? existingInventory, Inventory newValue, bool toAdd) {
    if (existingInventory == null) {
      return Inventory(count: newValue.count, expiry: newValue.expiry);
    }

    int updatedCount = existingInventory.count ?? 0;
    if (newValue.count != null) {
      if (toAdd) {
        updatedCount += newValue.count!;
      } else {
        updatedCount = newValue.count!;
      }
    }

    DateTime updatedExpiry = existingInventory.expiry ?? DateTime.now();
    if (newValue.expiry != null) {
      if (toAdd) {
        updatedExpiry = updatedExpiry.add(
            Duration(milliseconds: newValue.expiry!.millisecondsSinceEpoch));
      } else {
        updatedExpiry = newValue.expiry!;
      }
    }

    return existingInventory.copyWith(
      count: updatedCount,
      expiry: updatedExpiry,
    );
  }

  void _onInventoryUpdate(
      InventoryEventUpdate event, Emitter<InventoryState> emit) {
    final Map<ProductMainFeaturesEnum, Inventory> data = event.data;

    if (state is InventoryStateLoaded) {
      Map<ProductMainFeaturesEnum, Inventory> oldData =
          (state as InventoryStateLoaded).data;

      data.forEach((key, value) {
        oldData[key] =
            _updateOrCreateInventory(oldData[key], value, event.toAdd);
      });

      emit(InventoryStateLoaded(data: oldData));
    }
  }
}
