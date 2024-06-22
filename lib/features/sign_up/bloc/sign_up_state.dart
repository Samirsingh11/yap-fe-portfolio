part of 'sign_up_bloc.dart';

abstract class SignUpState {}

class SignUpInitial extends SignUpState {}

class SignUpLoaded extends SignUpState {
  final Map<String, dynamic> data;

  SignUpLoaded({required this.data});
}
