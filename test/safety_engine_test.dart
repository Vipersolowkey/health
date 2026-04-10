import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/assessment_answer.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/question.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/safety_flag.dart';
import 'package:smart_health_assistant/features/assessment/domain/services/safety_engine.dart';

void main() {
  final engine = SafetyEngine();

  test('detects self harm phrase from free text', () {
    final flags = engine.detectFlags(
      {
        'unsafe_details': const AssessmentAnswer(
          questionId: 'unsafe_details',
          value: 'I think about suicide',
          label: 'I think about suicide',
        ),
      },
      const {},
    );

    expect(flags, contains(SafetyFlag.selfHarm));
  });

  test('detects Vietnamese urgent phrases from free text', () {
    final flags = engine.detectFlags(
      {
        'unsafe_details': const AssessmentAnswer(
          questionId: 'unsafe_details',
          value: 'toi dang kho tho va dau nguc',
          label: 'toi dang kho tho va dau nguc',
        ),
      },
      const {},
    );

    expect(flags, contains(SafetyFlag.breathingDifficulty));
    expect(flags, contains(SafetyFlag.chestPain));
  });

  test('detects urgent physical symptom from option flag', () {
    final flags = engine.detectFlags(
      {
        'physical_symptoms': const AssessmentAnswer(
          questionId: 'physical_symptoms',
          value: 'urgent',
          label: 'Severe chest pain or trouble breathing',
        ),
      },
      const {
        'physical_symptoms': Question(
          id: 'physical_symptoms',
          prompt: 'prompt',
          category: 'physical',
          inputType: QuestionInputType.singleChoice,
          options: [
            QuestionOption(
              value: 'urgent',
              label: 'Severe chest pain or trouble breathing',
              safetyFlags: [
                SafetyFlag.chestPain,
                SafetyFlag.breathingDifficulty,
              ],
            ),
          ],
        ),
      },
    );

    expect(flags, contains(SafetyFlag.chestPain));
    expect(flags, contains(SafetyFlag.breathingDifficulty));
  });
}
