part of 'sign_up_bloc.dart';

abstract class SignUpEvent {}

class SignUpLoadData extends SignUpEvent {
  final int id;

  SignUpLoadData(this.id);
}

class SignUpAddName extends SignUpEvent {
  final int id;
  final String firstName;
  final String? lastName;

  SignUpAddName(this.id, {required this.firstName, this.lastName});
}

class SignUpAddGender extends SignUpEvent {
  final int id;
  final String gender;

  SignUpAddGender(this.id, {required this.gender});
}

class SignUpAddProfilePic extends SignUpEvent {
  final int id;
  final String? profilePic;

  SignUpAddProfilePic(this.id, {this.profilePic});
}
