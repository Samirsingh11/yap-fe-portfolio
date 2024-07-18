part of 'bottom_sheet_bloc.dart';

abstract class BottomSheetEvent {
  const BottomSheetEvent();
}

class BottomSheetStartLoading extends BottomSheetEvent {
  const BottomSheetStartLoading();
}

class BottomSheetStopLoading extends BottomSheetEvent {
  const BottomSheetStopLoading();
}
