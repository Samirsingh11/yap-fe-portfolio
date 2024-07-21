import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

part 'relations_event.dart';
part 'relations_state.dart';

class RelationsBloc extends Bloc<RelationsEvent, RelationsState> {
  RelationsBloc() : super(RelationLoaded(data: {})) {
    on<RelationUpdateEvent>(_updateStatus);
    on<RelationUpdateOnlyStatus>(_onlyUpdateStatus);
  }

  void _onlyUpdateStatus(
    RelationUpdateOnlyStatus event,
    Emitter<RelationsState> emit,
  ) async {
    final oldRelations = (state as RelationLoaded).data;

    final newRelations = {...oldRelations, event.id: event.status};

    emit(RelationLoaded(data: newRelations));
  }

  void _updateStatus(
    RelationUpdateEvent event,
    Emitter<RelationsState> emit,
  ) async {
    final oldRelations = (state as RelationLoaded).data;

    final newRelations = {...oldRelations, event.id: event.newStatus};

    emit(RelationLoaded(data: newRelations));

    await FriendsRepository.instance
        .relationHandler(event.id, event.action)
        .then((_) {})
        .catchError((error, stackTrace) {
      emit(RelationLoaded(data: oldRelations));
      handleError(error, stackTrace: stackTrace, showSnackBar: false);
    });
  }
}
