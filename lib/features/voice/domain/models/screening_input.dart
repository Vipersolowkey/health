import 'voice_enums.dart';

class SymptomSignal {
  const SymptomSignal({
    required this.label,
    required this.severity,
  });

  final String label;
  final String severity;

  Map<String, dynamic> toJson() => {
        'label': label,
        'severity': severity,
      };

  factory SymptomSignal.fromJson(Map<String, dynamic> json) {
    return SymptomSignal(
      label: json['label'] as String? ?? '',
      severity: json['severity'] as String? ?? 'unknown',
    );
  }
}

class FoodSignal {
  const FoodSignal({
    required this.label,
    required this.timing,
  });

  final String label;
  final String timing;

  Map<String, dynamic> toJson() => {
        'label': label,
        'timing': timing,
      };

  factory FoodSignal.fromJson(Map<String, dynamic> json) {
    return FoodSignal(
      label: json['label'] as String? ?? '',
      timing: json['timing'] as String? ?? '',
    );
  }
}

class StressSignal {
  const StressSignal({
    required this.label,
    required this.weight,
  });

  final String label;
  final int weight;

  Map<String, dynamic> toJson() => {
        'label': label,
        'weight': weight,
      };

  factory StressSignal.fromJson(Map<String, dynamic> json) {
    return StressSignal(
      label: json['label'] as String? ?? '',
      weight: json['weight'] as int? ?? 0,
    );
  }
}

class ScreeningInput {
  const ScreeningInput({
    required this.mode,
    this.rawTranscript = '',
    this.symptomSignals = const [],
    this.foodSignals = const [],
    this.stressSignals = const [],
  });

  final SessionMode mode;
  final String rawTranscript;
  final List<SymptomSignal> symptomSignals;
  final List<FoodSignal> foodSignals;
  final List<StressSignal> stressSignals;

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'rawTranscript': rawTranscript,
        'symptomSignals': symptomSignals.map((e) => e.toJson()).toList(),
        'foodSignals': foodSignals.map((e) => e.toJson()).toList(),
        'stressSignals': stressSignals.map((e) => e.toJson()).toList(),
      };

  factory ScreeningInput.fromJson(Map<String, dynamic> json) {
    return ScreeningInput(
      mode: SessionMode.values.firstWhere(
        (item) => item.name == json['mode'],
        orElse: () => SessionMode.stressSupport,
      ),
      rawTranscript: json['rawTranscript'] as String? ?? '',
      symptomSignals: List<Map<String, dynamic>>.from(
        json['symptomSignals'] as List? ?? const [],
      ).map(SymptomSignal.fromJson).toList(),
      foodSignals: List<Map<String, dynamic>>.from(
        json['foodSignals'] as List? ?? const [],
      ).map(FoodSignal.fromJson).toList(),
      stressSignals: List<Map<String, dynamic>>.from(
        json['stressSignals'] as List? ?? const [],
      ).map(StressSignal.fromJson).toList(),
    );
  }
}
