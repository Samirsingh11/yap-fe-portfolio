import 'package:yap/features/auth/model/user.dart';

class AuthRepository {
  const AuthRepository._();

  static const instance = AuthRepository._();

  Future<User?> getUser() async {
    await Future.delayed(const Duration(seconds: 2));
    return const User(id: '1');
  }

  Future<void> updateCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
  }
}
