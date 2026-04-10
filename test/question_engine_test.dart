import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/assessment_answer.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/question.dart';
import 'package:smart_health_assistant/features/assessment/domain/services/question_engine.dart';

void main() {
  final engine = QuestionEngine();

  test('shows conditional follow-up only after matching answer', () {
    const questions = [
      Question(
        id: 'root',
        prompt: 'Root',
        category: 'base',
        inputType: QuestionInputType.singleChoice,
        order: 1,
        options: [
          QuestionOption(value: 'yes', label: 'Yes'),
          QuestionOption(value: 'no', label: 'No'),
        ],
      ),
      Question(
        id: 'follow_up',
        prompt: 'Follow up',
        category: 'base',
        inputType: QuestionInputType.text,
        order: 2,
        conditionQuestionId: 'root',
        conditionValues: ['yes'],
      ),
    ];

    expect(engine.visibleQuestions(questions, const {}).map((e) => e.id), ['root']);

    final visible = engine.visibleQuestions(
      questions,
      const {
        'root': AssessmentAnswer(questionId: 'root', value: 'yes', label: 'Yes'),
      },
    );

    expect(visible.map((e) => e.id), ['root', 'follow_up']);
  });
}
