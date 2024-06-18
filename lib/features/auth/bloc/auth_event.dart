part of 'auth_bloc.dart';

@immutable
abstract class AuthEvent {
  const AuthEvent();
}

class AuthInitialize extends AuthEvent {
  const AuthInitialize();
}
