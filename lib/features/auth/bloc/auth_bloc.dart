import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/services/encryption_service.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/token_storage.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc(this._repo) : super(const AuthInitial()) {
    on<AuthInitialize>(_onAuthInitialize);
    on<AuthRefetchUser>(_onRefetchUserFromBe);
    on<AuthSetUser>(_onAuthSetUser);
    on<AuthLogout>(_onAuthLogout);
  }

  void _onAuthLogout(
    AuthLogout event,
    Emitter<AuthState> emit,
  ) async {
    TokensStorage.deleteTokens();
    emit(const AuthNotAuthenticated(forceLoggedOut: true));
    await HiveStorage.initialize();
    await BlocCache.clearBlocs();
    Globals.mixpannel?.clearSuperProperties();
    Globals.mixpannel?.reset();

    // await AESEncryptor.instance.refetchKeys();
  }

  void _onRefetchUserFromBe(
    AuthRefetchUser event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());
      final user = await _repo.getUser();
      if (user != null) {
        await HiveStorage.initialize(boxSuffix: user.id.toString());
        emit(AuthAuthenticated(user, fromInitialize: true));

        Globals.mixpannel?.registerSuperProperties({
          'user_id': user.id,
          'grade': user.phaseOfLife?.gradeStatus.toString(),
          'ge': user.gender,
          'insti_id': user.phaseOfLife?.institution?.name
        });
        Globals.mixpannel?.identify(user.id.toString());
        Globals.mixpannel?.getPeople().set('id', user.id);
        Globals.mixpannel
            ?.getPeople()
            .set('grade', user.phaseOfLife?.gradeStatus.toString());
        Globals.mixpannel?.getPeople().set('ge', user.gender);
        Globals.mixpannel
            ?.getPeople()
            .set('insti_id', user.phaseOfLife?.institution?.id);
      } else {
        await HiveStorage.initialize();
        emit(const AuthNotAuthenticated(forceLoggedOut: false));
      }
    } catch (e, s) {
      addError(e, s);
      emit(const AuthNotAuthenticated(forceLoggedOut: true));
    }
  }

  User? getCurrentUser(
    BuildContext context, {
    bool listen = false,
  }) {
    final authBloc = BlocCache.getBloc<AuthBloc>();
    final currUser = (authBloc.state is AuthAuthenticated)
        ? (authBloc.state as AuthAuthenticated).user
        : null;

    if (currUser == null) {
      HiveStorage.initialize();
      emit(const AuthNotAuthenticated(forceLoggedOut: true));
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
        emit(AuthAuthenticated(user, fromInitialize: true));
        Globals.mixpannel?.registerSuperProperties({
          'user_id': user.id,
          'grade': user.phaseOfLife?.gradeStatus.toString(),
          'ge': user.gender,
          'insti_id': user.phaseOfLife?.institution?.name
        });
        Globals.mixpannel?.identify(user.id.toString());
        Globals.mixpannel?.getPeople().set('id', user.id);
        Globals.mixpannel
            ?.getPeople()
            .set('grade', user.phaseOfLife?.gradeStatus.toString());
        Globals.mixpannel?.getPeople().set('ge', user.gender);
        Globals.mixpannel
            ?.getPeople()
            .set('insti_id', user.phaseOfLife?.institution?.id);
        await HiveStorage.initialize(boxSuffix: user.id.toString());
      } else {
        await HiveStorage.initialize();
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
