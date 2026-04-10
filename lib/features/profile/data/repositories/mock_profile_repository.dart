import '../../../../shared/data/local_storage_service.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class MockProfileRepository implements ProfileRepository {
  MockProfileRepository(this._storage);

  final LocalStorageService _storage;

  String _key(String userId) => 'profile_$userId';

  @override
  Future<UserProfile?> fetchProfile(String userId) async {
    final json = await _storage.readJsonMap(_key(userId));
    if (json == null) {
      return null;
    }
    return UserProfile.fromJson(json);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _storage.writeJson(_key(profile.userId), profile.toJson());
  }
}
