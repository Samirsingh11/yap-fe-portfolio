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

class AuthNotAuthenticated extends AuthState {
  final bool forceLoggedOut;

  const AuthNotAuthenticated({required this.forceLoggedOut});
}

class AuthAuthenticated extends AuthState {
  final User user;
  final bool fromInitialize;

  const AuthAuthenticated(
    this.user, {
    this.fromInitialize = false,
  });
}

class AuthFailure extends AuthState {
  const AuthFailure();
}
