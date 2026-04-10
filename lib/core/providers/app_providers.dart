import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/assessment/data/repositories/firestore_assessment_repository.dart';
import '../../features/assessment/data/repositories/firestore_question_repository.dart';
import '../../features/assessment/data/repositories/mock_assessment_repository.dart';
import '../../features/assessment/data/repositories/mock_question_repository.dart';
import '../../features/assessment/domain/repositories/assessment_repository.dart';
import '../../features/assessment/domain/repositories/question_repository.dart';
import '../../features/assessment/domain/services/assessment_scoring_engine.dart';
import '../../features/assessment/domain/services/question_engine.dart';
import '../../features/assessment/domain/services/safety_engine.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../features/auth/data/repositories/mock_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/profile/data/repositories/firestore_profile_repository.dart';
import '../../features/profile/data/repositories/mock_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../shared/data/local_storage_service.dart';
import '../config/app_config.dart';

final firebaseInitProvider = FutureProvider<void>((ref) async {
  if (AppConfig.useMockServices) {
    return;
  }

  if (Firebase.apps.isEmpty) {
    final options = AppConfig.firebaseOptions;
    if (options == null) {
      throw Exception(
        'Firebase configuration is missing. Provide dart-define values or run with USE_MOCK_SERVICES=true.',
      );
    }
    await Firebase.initializeApp(options: options);
  }
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useMockServices) {
    return MockAuthRepository(ref.watch(localStorageServiceProvider));
  }
  ref.watch(firebaseInitProvider);
  return FirebaseAuthRepository(ref.watch(firebaseAuthProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (AppConfig.useMockServices) {
    return MockProfileRepository(ref.watch(localStorageServiceProvider));
  }
  return FirestoreProfileRepository(ref.watch(firestoreProvider));
});

final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  if (AppConfig.useMockServices) {
    return MockQuestionRepository();
  }
  return FirestoreQuestionRepository(ref.watch(firestoreProvider));
});

final assessmentRepositoryProvider = Provider<AssessmentRepository>((ref) {
  if (AppConfig.useMockServices) {
    return MockAssessmentRepository(ref.watch(localStorageServiceProvider));
  }
  return FirestoreAssessmentRepository(ref.watch(firestoreProvider));
});

final questionEngineProvider = Provider<QuestionEngine>((ref) => QuestionEngine());
final safetyEngineProvider = Provider<SafetyEngine>((ref) => SafetyEngine());
final assessmentScoringEngineProvider =
    Provider<AssessmentScoringEngine>((ref) => AssessmentScoringEngine());
