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

    if (state is! InventoryStateLoaded) {
      await stream.firstWhere((state) {
        if (state is InventoryStateLoaded) {
          return state.data[event.data]?.isFailed != true &&
              state.data[event.data]?.isLoading != true;
        }
        return false;
      });
    } else {
      final toWait = [];

      if ((state as InventoryStateLoaded).data[event.data]?.isLoading == true) {
        toWait.add(event.data);
      }

      if (toWait.isNotEmpty) {
        await stream.firstWhere((state) {
          if (state is InventoryStateLoaded) {
            return state.data[event.data]?.isFailed != true &&
                state.data[event.data]?.isLoading != true;
          }
          return false;
        });
      }
    }

    // await stream.firstWhere((state) {
    //   if (state is InventoryStateLoaded) {
    //     return state.data[event.data]?.isFailed != true &&
    //         state.data[event.data]?.isLoading != true;
    //   }
    //   return false;
    // });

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
    if (state is! InventoryStateLoaded) {
      await stream.firstWhere((state) {
        if (state is InventoryStateLoaded) {
          return event.toLoad.every((feature) =>
              state.data[feature]?.isFailed != true &&
              state.data[feature]?.isLoading != true);
        }
        return false;
      });
    } else {
      final toWait = [];
      for (var ele in event.toLoad) {
        (state as InventoryStateLoaded).data[ele]?.isLoading == true
            ? toWait.add(ele)
            : null;
      }

      if (toWait.isNotEmpty) {
        await stream.firstWhere((state) {
          if (state is InventoryStateLoaded) {
            return event.toLoad.every((feature) =>
                state.data[feature]?.isFailed != true &&
                state.data[feature]?.isLoading != true);
          }
          return false;
        });
      }
    }

    if (state is InventoryStateLoaded) {
      final currValue = (state as InventoryStateLoaded).data;
      final Map<ProductMainFeaturesEnum, Inventory> toUpdt = {};
      if (event.toLoad.isEmpty) {
        currValue.forEach((ele, value) {
          value = value.copyWith(isLoading: true, isFailed: false);
          toUpdt[ele] = value;
        });

        emit(InventoryStateLoaded(data: toUpdt));
      } else {
        for (var ele in event.toLoad) {
          Inventory? currVal = currValue[ele];
          if (currVal != null) {
            currVal = currVal.copyWith(isLoading: true, isFailed: false);
            toUpdt[ele] = currVal;
          }
        }
        emit(InventoryStateLoaded(data: toUpdt));
      }
    }
  }

  void _init(InventoryEvent event, Emitter<InventoryState> emit) async {
    if (state is InventoryStateLoaded) {
      final Map<ProductMainFeaturesEnum, Inventory> toUpdt = {};
      (state as InventoryStateLoaded).data.forEach((ele, value) {
        value = value.copyWith(isFailed: false, isLoading: false);
        toUpdt[ele] = value;
      });

      emit(InventoryStateLoaded(data: toUpdt));
    }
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

    DateTime? updatedExpiry = existingInventory.expiry;
    if (newValue.expiry != null && updatedExpiry != null) {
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
      InventoryEventUpdate event, Emitter<InventoryState> emit) async {
    final Map<ProductMainFeaturesEnum, Inventory> data = event.data;

    final List<ProductMainFeaturesEnum> features = event.data.keys.toList();
    if (state is! InventoryStateLoaded) {
      await stream.firstWhere((state) {
        if (state is InventoryStateLoaded) {
          return features.every((feature) =>
              state.data[feature]?.isFailed != true &&
              state.data[feature]?.isLoading != true);
        }
        return false;
      });
    } else {
      final toWait = [];
      features.forEach((ele) =>
          (state as InventoryStateLoaded).data[ele]?.isLoading == true
              ? toWait.add(ele)
              : null);

      if (toWait.isNotEmpty) {
        await stream.firstWhere((state) {
          if (state is InventoryStateLoaded) {
            return features.every((feature) =>
                state.data[feature]?.isFailed != true &&
                state.data[feature]?.isLoading != true);
          }
          return false;
        });
      }
    }
    // await stream.firstWhere((state) {
    //   if (state is InventoryStateLoaded) {
    //     return features.every((feature) =>
    //         state.data[feature]?.isFailed != true &&
    //         state.data[feature]?.isLoading != true);
    //   }
    //   return false;
    // });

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
