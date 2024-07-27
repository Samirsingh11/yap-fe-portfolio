import 'package:bloc/bloc.dart';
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
  }

  void _init(InventoryEvent event, Emitter<InventoryState> emit) async {
    emit(InventoryStateLoading());
    try {
      final Map<ProductMainFeaturesEnum, Inventory> data =
          await _repo.fetchInventory();
      emit(InventoryStateLoaded(data: data));
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: false);
      emit(InventoryStateFailed());
    }
  }
}
