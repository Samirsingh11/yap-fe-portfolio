import 'package:flutter_bloc/flutter_bloc.dart';

part 'bottom_sheet_event.dart';
part 'bottom_sheet_state.dart';

class BottomSheetBloc extends Bloc<BottomSheetEvent, BottomSheetState> {
  BottomSheetBloc() : super(const BottomSheetInitial()) {
    on<BottomSheetStartLoading>(_onBottomSheetStartLoading);
    on<BottomSheetStopLoading>(_onBottomSheetStopLoading);
  }

  void _onBottomSheetStartLoading(
    BottomSheetStartLoading event,
    Emitter<BottomSheetState> emit,
  ) async {
    emit(const BottomSheetLoading());
  }

  void _onBottomSheetStopLoading(
    BottomSheetStopLoading event,
    Emitter<BottomSheetState> emit,
  ) async {
    emit(const BottomSheetInitial());
  }
}
