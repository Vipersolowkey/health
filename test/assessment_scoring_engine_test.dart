import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/assessment_answer.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/risk_level.dart';
import 'package:smart_health_assistant/features/assessment/domain/services/assessment_scoring_engine.dart';

void main() {
  final engine = AssessmentScoringEngine();

  test('returns low risk for mild short-duration symptoms', () {
    final result = engine.evaluate(
      answers: {
        'sleep_quality': const AssessmentAnswer(
          questionId: 'sleep_quality',
          value: 'good',
          label: 'No, sleep is mostly okay',
        ),
        'duration': const AssessmentAnswer(
          questionId: 'duration',
          value: 'few_days',
          label: 'A few days',
        ),
        'impact': const AssessmentAnswer(
          questionId: 'impact',
          value: 'minor',
          label: 'A little',
        ),
      },
      safetyFlags: const [],
    );

    expect(result.riskLevel, RiskLevel.low);
    expect(result.followUpSuggested, isFalse);
  });

  test('returns medium risk for sleep problems and fatigue', () {
    final result = engine.evaluate(
      answers: {
        'sleep_quality': const AssessmentAnswer(
          questionId: 'sleep_quality',
          value: 'poor',
          label: 'Yes, frequently',
        ),
        'fatigue': const AssessmentAnswer(
          questionId: 'fatigue',
          value: 'often',
          label: 'Often',
        ),
        'overwhelmed': const AssessmentAnswer(
          questionId: 'overwhelmed',
          value: 'yes',
          label: 'Yes, often',
        ),
      },
      safetyFlags: const [],
    );

    expect(result.riskLevel, RiskLevel.medium);
  });

  test('returns high risk for persistent symptoms with major impact', () {
    final result = engine.evaluate(
      answers: {
        'duration': const AssessmentAnswer(
          questionId: 'duration',
          value: 'over_2_weeks',
          label: 'More than 2 weeks',
        ),
        'impact': const AssessmentAnswer(
          questionId: 'impact',
          value: 'major',
          label: 'A lot',
        ),
        'irritable': const AssessmentAnswer(
          questionId: 'irritable',
          value: 'yes',
          label: 'Yes',
        ),
        'physical_symptoms': const AssessmentAnswer(
          questionId: 'physical_symptoms',
          value: 'multiple',
          label: 'Yes, several of these',
        ),
      },
      safetyFlags: const [],
    );

    expect(result.riskLevel, RiskLevel.high);
    expect(result.followUpSuggested, isTrue);
  });
}
