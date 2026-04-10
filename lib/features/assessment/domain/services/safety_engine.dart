import 'package:collection/collection.dart';

import '../models/assessment_answer.dart';
import '../models/question.dart';
import '../models/safety_flag.dart';

class SafetyEngine {
  static const _selfHarmKeywords = [
    'self-harm',
    'suicide',
    'kill myself',
    'muon chet',
    'tu tu',
    'tu lam hai',
    'khong an toan',
  ];
  static const _chestKeywords = ['chest pain', 'tight chest', 'dau nguc'];
  static const _breathingKeywords = [
    'cannot breathe',
    'shortness of breath',
    'kho tho',
  ];
  static const _strokeKeywords = [
    'face drooping',
    'slurred speech',
    'dot quy',
    'meo mieng',
    'noi kho',
  ];
  static const _faintingKeywords = ['fainted', 'passed out', 'ngat'];

  List<SafetyFlag> detectFlags(
    Map<String, AssessmentAnswer> answers,
    Map<String, Question> questionMap,
  ) {
    final flags = <SafetyFlag>{};

    for (final answer in answers.values) {
      final normalized = answer.label.toLowerCase();
      flags.addAll(_matchKeywords(normalized));

      final question = questionMap[answer.questionId];
      if (question == null) {
        continue;
      }

      final option = question.options.firstWhereOrNull((e) => e.value == answer.value);
      if (option != null) {
        flags.addAll(option.safetyFlags);
      }
    }

    return flags.toList();
  }

  List<SafetyFlag> _matchKeywords(String input) {
    final flags = <SafetyFlag>[];
    if (_selfHarmKeywords.any(input.contains)) {
      flags.add(SafetyFlag.selfHarm);
    }
    if (_chestKeywords.any(input.contains)) {
      flags.add(SafetyFlag.chestPain);
    }
    if (_breathingKeywords.any(input.contains)) {
      flags.add(SafetyFlag.breathingDifficulty);
    }
    if (_strokeKeywords.any(input.contains)) {
      flags.add(SafetyFlag.strokeLikeSymptoms);
    }
    if (_faintingKeywords.any(input.contains)) {
      flags.add(SafetyFlag.fainting);
    }
    return flags;
  }
}
