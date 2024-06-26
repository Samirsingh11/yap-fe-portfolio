import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/model/institution.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingInitial()) {
    on<OnboardingUpdate>(_onOnboardingUpdate);
  }

  Map<String, dynamic>? getUserMeta() {
    if (state is! OnboardingLoaded) return null;
    return (state as OnboardingLoaded).data;
  }

  void _onOnboardingUpdate(
    OnboardingUpdate event,
    Emitter<OnboardingState> emit,
  ) async {
    final Map<String, dynamic> data;

    if (state is OnboardingLoaded) {
      data = Map.from((state as OnboardingLoaded).data);
    } else {
      data = {};
    }

    if (event.age != null) data['age'] = event.age;
    if (event.gradeStatus != null) {
      data['grade_status'] = event.gradeStatus!.name;
    }
    if (event.institution != null) data['institution'] = event.institution!.id;
    if (event.latitude != null) data['lat'] = event.latitude;
    if (event.longitude != null) data['long'] = event.longitude;

    emit(OnboardingLoaded(data: data));
  }
}
