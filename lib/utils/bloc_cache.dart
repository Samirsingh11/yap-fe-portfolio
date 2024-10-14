import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_app/restart_app.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/questions/questions_repository.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/appBlocProviders.dart';

import '../features/auth/bloc/inventory_bloc.dart';
import '../features/home/profile/profile_repository.dart';

class BlocCache {
  const BlocCache._internal();

  static const _instance = BlocCache._internal();
  static BlocCache get instance => _instance;

  static final _cachedBlocs = <Type, Bloc>{};

  static final _blocReferences = <Type, Bloc Function()>{
    OnboardingBloc: () => OnboardingBloc(),
    SignUpBloc: () => SignUpBloc(),
    HomeScreenBloc: () => HomeScreenBloc(),
    ProfileRecommendationsBloc: () =>
        ProfileRecommendationsBloc(ProfileSuggestionRepository.instance),
    OnboardingSuggestionsBloc: () => OnboardingSuggestionsBloc(),
    RedDotInboxBloc: () => RedDotInboxBloc(),
    OtherUserMapBloc: () => OtherUserMapBloc(FriendsRepository.instance),
    InventoryBloc: () => InventoryBloc(ProductRepository.instance),
    DataEventsBloc: () => DataEventsBloc(),
    AuthBloc: () => AuthBloc(AuthRepository.instance),
    UsersBloc: () => UsersBloc(),
    ProductDetailsBloc: () => ProductDetailsBloc(ProductRepository.instance),
    RelationsBloc: () => RelationsBloc(),
    InviteBloc: () => InviteBloc(),
    QuestionsBloc: () => QuestionsBloc(QuestionsRepository.instance),
    AllDripsBloc: () => AllDripsBloc(ProfileRepositoryImpl.instance),
    InboxActivityBloc: () => InboxActivityBloc(InboxRepositoryImpl.instance),
    InboxNotificationBloc: () => InboxNotificationBloc(
          InboxRepositoryImpl.instance,
        ),
  };

  static Future<void> clearBlocs() async {
    if (_cachedBlocs.isEmpty) return;

    try {
      final futures = <Future>[];

      for (final bloc in _cachedBlocs.values) {
        if (!bloc.isClosed) futures.add(bloc.close());
      }

      await Future.wait(futures);

      _cachedBlocs.clear();

      // Recreate all blocs
      for (final type in _blocReferences.keys) {
        _cachedBlocs[type] = _blocReferences[type]!();
      }

      AppBlocProvider.reinitGlobally();
    } catch (_) {}
  }

  static T getBloc<T>() {
    if (!_cachedBlocs.containsKey(T) || _cachedBlocs[T]!.isClosed) {
      final createdBloc = _blocReferences[T]?.call();

      assert(
        createdBloc != null,
        'Bloc $T handler is not registered',
      );

      _cachedBlocs[T] = createdBloc!;
    }

    return _cachedBlocs[T]! as T;
  }

  static Future<State>
      getLoadedStateData<B extends Bloc<dynamic, State>, State>(
    B Function() blocGetter,
    bool Function(State) isLoadedState,
  ) async {
    final bloc = blocGetter();
    if (!isLoadedState(bloc.state)) {
      await bloc.stream.firstWhere(isLoadedState);
    }
    return bloc.state;
  }
}
