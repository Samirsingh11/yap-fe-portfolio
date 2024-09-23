import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/model/institution.dart';
import 'package:yap/services/hive_storage.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingInitial()) {
    on<OnboardingInitialize>(_onInitialize);
    on<OnboardingUpdate>(_onOnboardingUpdate);
  }

  Map<String, dynamic>? getUserMeta() {
    if (state is OnboardingLoaded) return (state as OnboardingLoaded).data;
    return null;
  }

  void _onInitialize(
    OnboardingInitialize event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(OnBoardingDataLoading());

    final Map<String, dynamic> hiveData =
        HiveStorage.read<Map<dynamic, dynamic>>('onBoardingData') != null
            ? HiveStorage.read<Map<dynamic, dynamic>>('onBoardingData')!
                .cast<String, dynamic>()
            : {};

    if (hiveData['age'] == null ||
        hiveData['grade_status'] == null ||
        hiveData['institution_id'] == null ||
        hiveData['lat'] == null ||
        hiveData['long'] == null) {
      emit(OnboardingLoaded(
          data: hiveData, isCompleted: false, isInitialized: true));
    } else {
      emit(OnboardingLoaded(
          data: hiveData, isCompleted: true, isInitialized: true));
    }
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
    final bool? isInitialized = event.isInitialized == false
        ? false
        : (state as OnboardingLoaded).isInitialized;

    if (event.age != null) data['age'] = event.age;
    if (event.gradeStatus != null) {
      data['grade_status'] = event.gradeStatus!.name;
    }
    if (event.institution != null) {
      data['institution_id'] = event.institution!.id;
      data['institution_name'] = event.institution!.fullName;
    }
    if (event.latitude != null) data['lat'] = event.latitude;
    if (event.longitude != null) data['long'] = event.longitude;

    if (data.isNotEmpty) {
      HiveStorage.write('onBoardingData', data);
    }

    if (data['age'] == null ||
        data['grade_status'] == null ||
        data['institution'] == null ||
        data['lat'] == null ||
        data['long'] == null) {
      emit(OnboardingLoaded(
          data: data, isCompleted: false, isInitialized: isInitialized));
    } else {
      emit(OnboardingLoaded(
          data: data, isCompleted: true, isInitialized: isInitialized));
    }
  }
}
