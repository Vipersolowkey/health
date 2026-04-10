import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/user_profile.dart';

final profileProvider = FutureProvider<UserProfile?>((ref) async {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }

  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    return null;
  }
  return ref.watch(profileRepositoryProvider).fetchProfile(user.id);
});

class ProfileController {
  ProfileController(this._ref);

  final Ref _ref;

  Future<void> saveProfile(UserProfile profile) async {
    if (!AppConfig.useMockServices) {
      await _ref.read(firebaseInitProvider.future);
    }
    await _ref.read(profileRepositoryProvider).saveProfile(profile);
    _ref.invalidate(profileProvider);
  }
}

final profileControllerProvider = Provider<ProfileController>((ref) {
  return ProfileController(ref);
});
