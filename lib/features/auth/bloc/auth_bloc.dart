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

  static User getCurrentUser(
    BuildContext context, {
    bool listen = false,
  }) {
    final authBloc = BlocProvider.of<AuthBloc>(context, listen: listen);
    final currUser = (authBloc.state as AuthSuccess).user!;
    return currUser;
  }

  void _onAuthInitialize(
    AuthInitialize event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final user = await _repo.getUser();
      emit(AuthSuccess(user: user));
    } catch (e, s) {
      addError(e, s);
      emit(const AuthFailure());
    }
  }

  void _onAuthSetUser(
    AuthSetUser event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthSuccess(user: event.user));
  }
}
