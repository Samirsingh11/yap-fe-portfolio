import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/model/drip.dart';
import 'package:yap/features/home/profile/model/drip_info.dart';
import 'package:yap/features/home/profile/profile_repository.dart';

part 'all_drips_event.dart';
part 'all_drips_state.dart';

class AllDripsBloc extends Bloc<AllDripsEvent, AllDripsState> {
  final ProfileRepositoryImpl _repo;
  AllDripsBloc(this._repo) : super(AllDripsStateLoaded(dripsMap: {})) {
    on<GetDripsOfUserAllDripsEvent>(_getDripsOfUser);
  }

  void _getDripsOfUser(
    GetDripsOfUserAllDripsEvent event,
    Emitter<AllDripsState> emit,
  ) async {
    if (state is! AllDripsStateLoaded) {
      return;
    }
    final oldStateData = (state as AllDripsStateLoaded).dripsMap;
    final getOldValues = oldStateData[event.userId] != null &&
        (DateTime.now().millisecondsSinceEpoch -
                oldStateData[event.userId]!.fetchedAt.millisecondsSinceEpoch) <
            30 * 60 * 1000;

    if (getOldValues) {
      return;
    }
    emit(AllDripsStateLoading());
    late List<Drip> drips;
    try {
      drips = await _repo.fetchDrips(userId: event.userId);
    } catch (e) {
      final newStateData = {
        ...oldStateData,
        event.userId:
            DripInfo(drips: [], isFailed: true, fetchedAt: DateTime.now())
      };
      emit(AllDripsStateLoaded(dripsMap: newStateData));
      return;
    }

    final newStateData = {
      ...oldStateData,
      event.userId: DripInfo(drips: drips, fetchedAt: DateTime.now())
    };

    emit(AllDripsStateLoaded(dripsMap: newStateData));
  }
}
