import 'package:yap/features/auth/model/user.dart';

class AuthRepository {
  const AuthRepository._();

  static const instance = AuthRepository._();

  Future<User?> getUser() async {
    await Future.delayed(const Duration(seconds: 2));
    return const User(id: '1');
  }
}
