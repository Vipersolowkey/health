import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/assessment.dart';

final assessmentHistoryProvider = FutureProvider<List<Assessment>>((ref) async {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }

  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    return [];
  }
  return ref.watch(assessmentRepositoryProvider).fetchAssessments(user.id);
});

final latestAssessmentProvider = FutureProvider<Assessment?>((ref) async {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }

  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    return null;
  }
  return ref.watch(assessmentRepositoryProvider).fetchLatestAssessment(user.id);
});

final assessmentDetailProvider =
    FutureProvider.family<Assessment?, String>((ref, assessmentId) async {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }

  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    return null;
  }
  return ref
      .watch(assessmentRepositoryProvider)
      .fetchAssessment(user.id, assessmentId);
});
