import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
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
    on<InventoryEvent>(_init);
    on<InventoryEventUpdate>(_onInventoryUpdate);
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
      Inventory? existingInventory, Inventory newValue) {
    if (existingInventory == null) {
      return Inventory(count: newValue.count, expiry: newValue.expiry);
    }

    int updatedCount = existingInventory.count ?? 0;
    if (newValue.count != null) {
      updatedCount += newValue.count!;
    }

    DateTime updatedExpiry = existingInventory.expiry ?? DateTime.now();
    if (newValue.expiry != null) {
      updatedExpiry = updatedExpiry
          .add(Duration(milliseconds: newValue.expiry!.millisecondsSinceEpoch));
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
        oldData[key] = _updateOrCreateInventory(oldData[key], value);
      });

      emit(InventoryStateLoaded(data: oldData));
    }
  }
}
