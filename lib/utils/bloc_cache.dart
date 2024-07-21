import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/profile/bloc/other_user_bloc.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/features/home/questions/questions_repository.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';

class BlocCache {
  const BlocCache._internal();

  static const _instance = BlocCache._internal();
  static BlocCache get instance => _instance;

  static final _cachedBlocs = <Type, Bloc>{};

  static final _blocReferences = <Type, Bloc Function()>{
    OnboardingBloc: () => OnboardingBloc(),
    SignUpBloc: () => SignUpBloc(),
    OnboardingSuggestionsBloc: () => OnboardingSuggestionsBloc(),
    UsersBloc: () => UsersBloc(),
    RelationsBloc: () => RelationsBloc(),
    QuestionsBloc: () => QuestionsBloc(QuestionsRepository.instance),
    OtherUserBloc: () => OtherUserBloc(FriendsRepository.instance),
    InboxActivityBloc: () =>
        InboxActivityBloc(FakeInboxRepositoryImpl.instance),
    InboxNotificationBloc: () =>
        InboxNotificationBloc(FakeInboxRepositoryImpl.instance),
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
    } catch (_) {}
  }

  static T getBloc<T>() {
    final cache = _cachedBlocs[T];
    if (cache == null) {
      final createdBloc = _blocReferences[T]?.call();

      assert(
        createdBloc != null,
        'Bloc $T handler is not registered',
      );

      _cachedBlocs[T] = createdBloc!;
    } else if (cache.isClosed) {
      final createdBloc = _blocReferences[T]!();
      _cachedBlocs[T] = createdBloc;
    }

    return _cachedBlocs[T]! as T;
  }
}
