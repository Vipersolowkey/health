import 'dart:async';

import '../../../../shared/data/local_storage_service.dart';
import '../../domain/models/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._storage);

  static const _sessionKey = 'mock_auth_session';

  final LocalStorageService _storage;
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  @override
  Stream<AppUser?> authStateChanges() async* {
    _currentUser ??= await getCurrentUser();
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final json = await _storage.readJsonMap(_sessionKey);
    if (json == null) {
      return null;
    }
    _currentUser = AppUser(
      id: json['id'] as String,
      email: json['email'] as String,
    );
    return _currentUser;
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
  }) async {
    final user = AppUser(id: 'mock-${email.hashCode}', email: email);
    _currentUser = user;
    await _storage.writeJson(_sessionKey, {'id': user.id, 'email': user.email});
    _controller.add(user);
    return user;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    return register(email: email, password: password);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    await _storage.clear(_sessionKey);
    _controller.add(null);
  }
}
