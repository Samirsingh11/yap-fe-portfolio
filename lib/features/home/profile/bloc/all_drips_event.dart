part of 'all_drips_bloc.dart';

class AllDripsEvent {}

class GetDripsOfUserAllDripsEvent extends AllDripsEvent {
  final int userId;

  GetDripsOfUserAllDripsEvent({required this.userId});
}
