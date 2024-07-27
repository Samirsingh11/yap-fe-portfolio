part of 'all_drips_bloc.dart';

class AllDripsState {}

class AllDripsStateLoading extends AllDripsState {}

class AllDripsStateLoaded extends AllDripsState {
  final Map<int, DripInfo> dripsMap;

  AllDripsStateLoaded({required this.dripsMap});
}
