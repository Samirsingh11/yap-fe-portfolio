part of 'auth_bloc.dart';

@immutable
abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  final User? user;

  const AuthSuccess({required this.user});
}

class AuthFailure extends AuthState {
  const AuthFailure();
}
