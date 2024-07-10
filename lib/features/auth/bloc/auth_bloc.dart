import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/model/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc(this._repo) : super(const AuthInitial()) {
    on<AuthInitialize>(_onAuthInitialize);
    on<AuthSetUser>(_onAuthSetUser);
  }

  User? getCurrentUser(
    BuildContext context, {
    bool listen = false,
  }) {
    final authBloc = BlocProvider.of<AuthBloc>(context, listen: listen);
    final currUser = (authBloc.state is AuthAuthenticated)
        ? (authBloc.state as AuthAuthenticated).user
        : null;

    if (currUser == null) {
      emit(AuthNotAuthenticated(forceLoggedOut: true));
    }

    return currUser;
  }

  void _onAuthInitialize(
    AuthInitialize event,
    Emitter<AuthState> emit,
  ) async {
    final currUser =
        state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;

    if (state is AuthAuthenticated) emit(const AuthLoading());

    try {
      final user = currUser ?? await _repo.getUser();
      if (user != null) {
        emit(AuthAuthenticated(user,
            fromInitialize: true)); // Use 'user' instead of 'currUser'
      } else {
        emit(const AuthNotAuthenticated(forceLoggedOut: false));
      }
    } catch (e, s) {
      addError(e, s);
      emit(const AuthFailure());
    }
  }

  void _onAuthSetUser(AuthSetUser event, Emitter<AuthState> emit) async {
    _updateUser(
      state: state,
      emitter: emit,
      user: event.user,
    );
  }

  // functions
  User _updateUser({
    required AuthState state,
    required Emitter<AuthState> emitter,
    required User user,
  }) {
    final newUser = user;
    emitter(AuthAuthenticated(newUser, fromInitialize: false));
    return newUser;
  }
}
