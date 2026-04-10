import '../models/assessment.dart';

abstract class AssessmentRepository {
  Future<List<Assessment>> fetchAssessments(String userId);
  Future<Assessment?> fetchLatestAssessment(String userId);
  Future<Assessment?> fetchAssessment(String userId, String assessmentId);
  Future<void> saveAssessment(Assessment assessment);
}
