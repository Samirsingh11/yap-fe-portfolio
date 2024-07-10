import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/services/hive_storage.dart';

part 'sign_up_event.dart';
part 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc() : super(SignUpInitial()) {
    on<SignUpLoadData>(_onSignUpLoadData);
    on<SignUpAddName>(_onSignUpAddName);
    on<SignUpAddGender>(_onSignUpAddGender);
    on<SignUpAddProfilePic>(_onSignUpAddProfilePic);
  }

  Map<String, dynamic>? getUserMeta() {
    if (state is! SignUpLoaded) return null;
    return (state as SignUpLoaded).data;
  }

  String? getFullName() {
    try {
      if (state is! SignUpLoaded) return null;
      final data = (state as SignUpLoaded).data;
      String fullName = data['first_name'] + ' ' + (data['last_name'] ?? '');
      return fullName;
    } catch (_) {
      return null;
    }
  }

  void _storeSignUpDetailsLocally(int id, Map<String, dynamic> data) {
    HiveStorage.write(id.toString(), data);
  }

  void _onSignUpLoadData(
    SignUpLoadData event,
    Emitter<SignUpState> emit,
  ) async {
    final key = event.id.toString();
    final hasData = HiveStorage.containsKey(key);

    Map<String, dynamic>? data;

    if (hasData) {
      try {
        data = (HiveStorage.read<Map<dynamic, dynamic>>(key)!)
            .map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
      } catch (_) {}
    }

    emit(SignUpLoaded(data: data ?? {}));
  }

  void _onSignUpAddName(
    SignUpAddName event,
    Emitter<SignUpState> emit,
  ) async {
    final Map<String, dynamic> data;

    if (state is SignUpLoaded) {
      data = Map.from((state as SignUpLoaded).data);
    } else {
      data = {};
    }

    data['first_name'] = event.firstName;
    if (event.lastName != null) data['last_name'] = event.lastName!;

    _storeSignUpDetailsLocally(event.id, data);
    emit(SignUpLoaded(data: data));
  }

  void _onSignUpAddGender(
    SignUpAddGender event,
    Emitter<SignUpState> emit,
  ) async {
    final Map<String, dynamic> data;

    if (state is SignUpLoaded) {
      data = Map.from((state as SignUpLoaded).data);
    } else {
      data = {};
    }

    data['gender'] = event.gender;

    _storeSignUpDetailsLocally(event.id, data);
    emit(SignUpLoaded(data: data));
  }

  void _onSignUpAddProfilePic(
    SignUpAddProfilePic event,
    Emitter<SignUpState> emit,
  ) async {
    final Map<String, dynamic> data;

    if (state is SignUpLoaded) {
      data = Map.from((state as SignUpLoaded).data);
    } else {
      data = {};
    }

    data['profile_pic'] = event.profilePic;

    _storeSignUpDetailsLocally(event.id, data);
    emit(SignUpLoaded(data: data));
  }
}
