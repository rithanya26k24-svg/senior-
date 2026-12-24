import '../models/user.dart';

abstract interface class AuthService {
  Future<User> signIn({
    required String email,
    required String password,
  });

  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String role,
  });

  Future<void> signOut();

  Future<User?> currentUser();

  Future<void> requestPasswordReset(String emailOrMobile);

  Future<void> resetPassword({
    required String emailOrMobile,
    required String code,
    required String newPassword,
  });
}
