import '../../../assessment/domain/models/recommendation.dart';
import '../../../assessment/domain/models/risk_level.dart';
import '../../../assessment/domain/models/safety_flag.dart';
import '../../domain/models/screening_input.dart';
import '../../domain/models/screening_result.dart';
import '../../domain/models/voice_enums.dart';
import '../../domain/services/voice_services.dart';

class RuleBasedSafetyService implements SafetyService {
  @override
  bool hasUrgentFlags(ScreeningInput input) {
    final text = input.rawTranscript.toLowerCase();
    const urgentKeywords = [
      'chest pain',
      'severe chest pain',
      'cannot breathe',
      'can not breathe',
      'shortness of breath',
      'severe breathing',
      'fainting',
      'passed out',
      'stroke',
      'face drooping',
      'slurred speech',
      'allergic reaction',
      'swollen throat',
      'self-harm',
      'hurt myself',
      'suicide',
      'kill myself',
    ];
    return urgentKeywords.any(text.contains);
  }
}

class RuleBasedHealthScreeningService
    implements HealthScreeningService, StressSupportService {
  @override
  ScreeningResult screen(ScreeningInput input) {
    if (input.mode == SessionMode.stressSupport || input.mode == SessionMode.calming) {
      return screenStress(input);
    }
    return _screenFoodAndSymptoms(input);
  }

  @override
  ScreeningResult screenStress(ScreeningInput input) {
    final stressLabels = input.stressSignals.map((e) => e.label.toLowerCase()).toList();
    var score = 0;

    if (stressLabels.any((e) => e.contains('poor sleep') || e.contains('insomnia'))) {
      score += 2;
    }
    if (stressLabels.any((e) => e.contains('overthinking') || e.contains('anxious'))) {
      score += 2;
    }
    if (stressLabels.any((e) => e.contains('fatigue') || e.contains('tired'))) {
      score += 1;
    }
    if (stressLabels.any((e) => e.contains('emotional overload') || e.contains('pressure'))) {
      score += 2;
    }

    final risk = score >= 5
        ? RiskLevel.high
        : score >= 3
            ? RiskLevel.medium
            : RiskLevel.low;

    final explanations = <String>[];
    if (stressLabels.any((e) => e.contains('poor sleep') || e.contains('insomnia'))) {
      explanations.add('Sleep disruption was one of the strongest signals in this conversation.');
    }
    if (stressLabels.any((e) => e.contains('overthinking') || e.contains('anxious'))) {
      explanations.add('You described mental overload, anxious thoughts, or persistent overthinking.');
    }
    if (stressLabels.any((e) => e.contains('fatigue') || e.contains('tired'))) {
      explanations.add('Low energy and fatigue may be compounding your stress load.');
    }
    if (stressLabels.any((e) => e.contains('pressure'))) {
      explanations.add('Pressure from work, study, family, or daily responsibilities appears to be contributing.');
    }
    if (stressLabels.any((e) => e.contains('emotional overload'))) {
      explanations.add('Emotional strain or signs of burnout increased the stress support level.');
    }

    return ScreeningResult(
      mode: 'stress_support',
      riskLevel: risk,
      headline: switch (risk) {
        RiskLevel.low => 'Lower current stress burden',
        RiskLevel.medium => 'Moderate stress support need',
        RiskLevel.high => 'Elevated stress support need',
        RiskLevel.urgent => 'Urgent support needed',
      },
      summary:
          'This is a preliminary stress support screening based on what you shared. It does not diagnose a mental health condition.',
      explanationPoints: explanations.isEmpty
          ? ['Your current signal pattern suggests a lighter stress burden right now.']
          : explanations,
      foodFactors: const [],
      symptomFactors: const [],
      stressFactors: input.stressSignals.map((e) => e.label).toList(),
      recommendations: _stressRecommendations(risk),
      followUpSuggested: risk != RiskLevel.low,
      confidenceLabel: 'preliminary screening',
    );
  }

  ScreeningResult _screenFoodAndSymptoms(ScreeningInput input) {
    final transcript = input.rawTranscript.toLowerCase();
    final symptomLabels = input.symptomSignals.map((e) => e.label).toList();
    final foodLabels = input.foodSignals.map((e) => e.label).toList();
    final factors = <String>[];
    final explanations = <String>[];
    var risk = RiskLevel.low;
    final safetyFlags = <SafetyFlag>[];

    if (transcript.contains('chest pain')) {
      safetyFlags.add(SafetyFlag.chestPain);
      risk = RiskLevel.urgent;
    }
    if (transcript.contains('cannot breathe') || transcript.contains('can not breathe') || transcript.contains('shortness of breath')) {
      safetyFlags.add(SafetyFlag.breathingDifficulty);
      risk = RiskLevel.urgent;
    }
    if (transcript.contains('allergic reaction') || transcript.contains('swollen throat')) {
      safetyFlags.add(SafetyFlag.allergicReaction);
      risk = RiskLevel.urgent;
    }

    if (foodLabels.any((e) => e.toLowerCase().contains('spicy')) &&
        symptomLabels.any((e) => e.toLowerCase().contains('stomach'))) {
      factors.add('Spicy or oily food may be contributing to digestive irritation.');
    }
    if (foodLabels.any((e) => e.toLowerCase().contains('coffee') || e.toLowerCase().contains('caffeine')) &&
        symptomLabels.any((e) => e.toLowerCase().contains('palpitations') || e.toLowerCase().contains('anxiety'))) {
      factors.add('Caffeine may be amplifying palpitations, anxiety, or sleep disruption.');
    }
    if (foodLabels.any((e) => e.toLowerCase().contains('salty') || e.toLowerCase().contains('processed')) &&
        symptomLabels.any((e) => e.toLowerCase().contains('headache') || e.toLowerCase().contains('dizziness'))) {
      factors.add('Salty processed food may be related to fluid balance or blood-pressure-related discomfort.');
    }

    if (symptomLabels.isNotEmpty) {
      explanations.add('The screening considered the symptom cluster you described.');
    }
    if (foodLabels.isNotEmpty) {
      explanations.add('Recent food and drink intake was used as a possible contributing factor.');
    }
    if (input.stressSignals.isNotEmpty) {
      explanations.add('Stress and sleep patterns were included because they can intensify physical symptoms.');
    }

    if (factors.isNotEmpty && risk != RiskLevel.urgent) {
      risk = RiskLevel.medium;
    }

    return ScreeningResult(
      mode: 'food_symptom_check',
      riskLevel: risk,
      headline: risk == RiskLevel.urgent
          ? 'Urgent medical attention may be needed'
          : 'Preliminary food and symptom screening',
      summary: risk == RiskLevel.urgent
          ? 'Your description may include urgent warning signs. Please use the urgent guidance screen instead of relying on routine screening.'
          : 'This is a preliminary screening observation based on symptoms, food intake, hydration, stress, and timing. It is not a diagnosis.',
      explanationPoints: explanations.isEmpty
          ? ['The result is based on the symptoms and exposures you described in this session.']
          : explanations,
      foodFactors: factors,
      symptomFactors: symptomLabels,
      stressFactors: input.stressSignals.map((e) => e.label).toList(),
      recommendations: risk == RiskLevel.urgent
          ? const [
              Recommendation(
                title: 'Seek urgent care now',
                description: 'Contact emergency services or go to the nearest emergency department if symptoms are severe, sudden, or worsening.',
                isUrgent: true,
              ),
            ]
          : const [
              Recommendation(
                title: 'Monitor symptoms closely',
                description: 'Track timing, hydration, food intake, and any new symptoms over the next several hours.',
                isUrgent: false,
              ),
              Recommendation(
                title: 'Get medical advice if symptoms worsen',
                description: 'If pain, vomiting, breathing problems, allergic symptoms, or severe weakness increase, seek in-person medical care promptly.',
                isUrgent: false,
              ),
            ],
      followUpSuggested: true,
      confidenceLabel: 'preliminary screening',
      safetyFlags: safetyFlags,
    );
  }

  List<Recommendation> _stressRecommendations(RiskLevel risk) {
    return switch (risk) {
      RiskLevel.low => const [
          Recommendation(
            title: 'Take a short recovery break',
            description: 'Try a brief breathing reset, hydration break, or short walk today.',
            isUrgent: false,
          ),
        ],
      RiskLevel.medium => const [
          Recommendation(
            title: 'Reduce one major pressure point',
            description: 'If possible, reduce one task, deadline, or commitment in the next 24 hours.',
            isUrgent: false,
          ),
          Recommendation(
            title: 'Check sleep and caffeine habits',
            description: 'Sleep disruption and stimulant use can make stress symptoms feel heavier.',
            isUrgent: false,
          ),
        ],
      RiskLevel.high => const [
          Recommendation(
            title: 'Reach out for support soon',
            description: 'Consider speaking with a licensed mental health professional or healthcare provider.',
            isUrgent: false,
          ),
          Recommendation(
            title: 'Tell someone you trust',
            description: 'A trusted person can help you stay supported while symptoms are elevated.',
            isUrgent: false,
          ),
        ],
      RiskLevel.urgent => const [],
    };
  }
}
