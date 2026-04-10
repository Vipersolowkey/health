import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/risk_level.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/safety_flag.dart';
import 'package:smart_health_assistant/features/voice/data/services/rule_based_health_screening_service.dart';
import 'package:smart_health_assistant/features/voice/domain/models/screening_input.dart';
import 'package:smart_health_assistant/features/voice/domain/models/voice_enums.dart';

void main() {
  final service = RuleBasedHealthScreeningService();

  test('stress screening returns high when multiple heavy stress signals are present', () {
    final result = service.screen(
      const ScreeningInput(
        mode: SessionMode.stressSupport,
        rawTranscript: 'I have insomnia and overthinking with burnout and pressure at work.',
        stressSignals: [
          StressSignal(label: 'poor sleep', weight: 2),
          StressSignal(label: 'overthinking', weight: 2),
          StressSignal(label: 'emotional overload', weight: 2),
          StressSignal(label: 'pressure', weight: 2),
        ],
      ),
    );

    expect(result.riskLevel, RiskLevel.high);
    expect(result.explanationPoints, isNotEmpty);
    expect(result.recommendations, isNotEmpty);
  });

  test('food screening returns medium for spicy food plus stomach discomfort', () {
    final result = service.screen(
      const ScreeningInput(
        mode: SessionMode.foodSymptomCheck,
        rawTranscript: 'I ate spicy noodles and now I have stomach discomfort and nausea.',
        symptomSignals: [
          SymptomSignal(label: 'stomach discomfort', severity: 'moderate'),
        ],
        foodSignals: [
          FoodSignal(label: 'spicy food', timing: 'recent'),
        ],
      ),
    );

    expect(result.riskLevel, RiskLevel.medium);
    expect(result.foodFactors.first.toLowerCase(), contains('spicy'));
  });

  test('safety service detects urgent phrases', () {
    final safety = RuleBasedSafetyService();
    final input = const ScreeningInput(
      mode: SessionMode.foodSymptomCheck,
      rawTranscript: 'I have chest pain and I cannot breathe well.',
    );

    expect(safety.hasUrgentFlags(input), isTrue);
  });

  test('food screening returns urgent for severe allergic reaction wording', () {
    final result = service.screen(
      const ScreeningInput(
        mode: SessionMode.foodSymptomCheck,
        rawTranscript: 'I may be having an allergic reaction with a swollen throat.',
      ),
    );

    expect(result.riskLevel, RiskLevel.urgent);
    expect(result.safetyFlags, contains(SafetyFlag.allergicReaction));
  });
}
