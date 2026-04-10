import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/assessment.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/assessment_answer.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/assessment_result.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/recommendation.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/risk_level.dart';

void main() {
  test('assessment supports firestore timestamp serialization', () {
    final assessment = Assessment(
      id: 'a1',
      userId: 'u1',
      createdAt: DateTime.utc(2026, 3, 24, 9, 0),
      answers: const [
        AssessmentAnswer(
          questionId: 'mood',
          value: 'stressed',
          label: 'Cang thang',
          questionPrompt: 'Gan day tam trang cua ban nhu the nao?',
          category: 'emotional',
        ),
      ],
      result: const AssessmentResult(
        riskLevel: RiskLevel.medium,
        summary: 'summary',
        why: ['reason'],
        detectedFactors: ['factor'],
        recommendations: [
          Recommendation(
            title: 'title',
            description: 'description',
            isUrgent: false,
          ),
        ],
        followUpSuggested: true,
      ),
    );

    final firestoreJson = assessment.toFirestoreJson();
    expect(firestoreJson['createdAt'], isA<Timestamp>());

    final localJson = assessment.toJson();
    expect(localJson['createdAt'], isA<String>());

    final hydrated = Assessment.fromJson(firestoreJson);
    expect(hydrated.id, 'a1');
    expect(hydrated.answers.first.questionPrompt, isNotEmpty);
    expect(hydrated.result.riskLevel, RiskLevel.medium);
  });
}
