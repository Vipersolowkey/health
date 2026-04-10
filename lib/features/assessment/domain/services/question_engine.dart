import '../models/assessment_answer.dart';
import '../models/question.dart';

class QuestionEngine {
  List<Question> visibleQuestions(
    List<Question> questions,
    Map<String, AssessmentAnswer> answers,
  ) {
    final sorted = [...questions]..sort((a, b) => a.order.compareTo(b.order));
    return sorted.where((question) {
      if (question.conditionQuestionId == null) {
        return true;
      }

      final dependency = answers[question.conditionQuestionId];
      if (dependency == null) {
        return false;
      }

      return question.conditionValues.contains(dependency.value);
    }).toList();
  }

  Question? nextQuestion(
    List<Question> questions,
    Map<String, AssessmentAnswer> answers,
  ) {
    final visible = visibleQuestions(questions, answers);
    for (final question in visible) {
      if (!answers.containsKey(question.id)) {
        return question;
      }
    }
    return null;
  }
}
