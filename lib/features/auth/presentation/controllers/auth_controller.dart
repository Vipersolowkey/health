import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/models/app_user.dart';

final authStateProvider = StreamProvider<AppUser?>((ref) async* {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }
  yield* ref.watch(authRepositoryProvider).authStateChanges();
});

class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (!AppConfig.useMockServices) {
      await _ref.read(firebaseInitProvider.future);
    }
    await _ref.read(authRepositoryProvider).signIn(
          email: email,
          password: password,
        );
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    if (!AppConfig.useMockServices) {
      await _ref.read(firebaseInitProvider.future);
    }
    await _ref.read(authRepositoryProvider).register(
          email: email,
          password: password,
        );
  }

  Future<void> signOut() => _ref.read(authRepositoryProvider).signOut();
}

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});
