part of 'auth_bloc.dart';

@immutable
abstract class AuthEvent {
  const AuthEvent();
}

class AuthInitialize extends AuthEvent {
  const AuthInitialize();
}

class AuthSetUser extends AuthEvent {
  final User user;

  const AuthSetUser(this.user);
}

class AuthRefetchUser extends AuthEvent {}

class AuthLogout extends AuthEvent {}
