import 'package:collection/collection.dart';

import '../../../../shared/data/local_storage_service.dart';
import '../../domain/models/assessment.dart';
import '../../domain/repositories/assessment_repository.dart';

class MockAssessmentRepository implements AssessmentRepository {
  MockAssessmentRepository(this._storage);

  final LocalStorageService _storage;

  String _key(String userId) => 'assessments_$userId';

  @override
  Future<Assessment?> fetchAssessment(String userId, String assessmentId) async {
    final assessments = await fetchAssessments(userId);
    return assessments.firstWhereOrNull((item) => item.id == assessmentId);
  }

  @override
  Future<List<Assessment>> fetchAssessments(String userId) async {
    final json = await _storage.readJsonList(_key(userId));
    final items = json.map(Assessment.fromJson).toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  @override
  Future<Assessment?> fetchLatestAssessment(String userId) async {
    final items = await fetchAssessments(userId);
    return items.firstOrNull;
  }

  @override
  Future<void> saveAssessment(Assessment assessment) async {
    final items = await fetchAssessments(assessment.userId);
    final updated = [assessment, ...items.where((e) => e.id != assessment.id)];
    await _storage.writeJson(
      _key(assessment.userId),
      updated.map((e) => e.toJson()).toList(),
    );
  }
}
