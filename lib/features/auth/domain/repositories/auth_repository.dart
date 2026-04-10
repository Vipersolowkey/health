import '../models/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<AppUser?> getCurrentUser();
  Future<AppUser> signIn({
    required String email,
    required String password,
  });
  Future<AppUser> register({
    required String email,
    required String password,
  });
  Future<void> signOut();
}
