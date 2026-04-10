import 'recommendation.dart';
import 'risk_level.dart';
import 'safety_flag.dart';

class AssessmentResult {
  const AssessmentResult({
    required this.riskLevel,
    required this.summary,
    required this.why,
    required this.detectedFactors,
    required this.recommendations,
    required this.followUpSuggested,
    this.safetyFlags = const [],
  });

  final RiskLevel riskLevel;
  final String summary;
  final List<String> why;
  final List<String> detectedFactors;
  final List<Recommendation> recommendations;
  final bool followUpSuggested;
  final List<SafetyFlag> safetyFlags;

  Map<String, dynamic> toJson() => {
        'riskLevel': riskLevel.name,
        'summary': summary,
        'why': why,
        'detectedFactors': detectedFactors,
        'recommendations': recommendations.map((e) => e.toJson()).toList(),
        'followUpSuggested': followUpSuggested,
        'safetyFlags': safetyFlags.map((e) => e.name).toList(),
      };

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    return AssessmentResult(
      riskLevel: RiskLevel.values.firstWhere(
        (element) => element.name == json['riskLevel'],
        orElse: () => RiskLevel.low,
      ),
      summary: json['summary'] as String? ?? '',
      why: List<String>.from(json['why'] as List? ?? const []),
      detectedFactors:
          List<String>.from(json['detectedFactors'] as List? ?? const []),
      recommendations: List<Map<String, dynamic>>.from(
        json['recommendations'] as List? ?? const [],
      ).map(Recommendation.fromJson).toList(),
      followUpSuggested: json['followUpSuggested'] as bool? ?? false,
      safetyFlags: List<String>.from(json['safetyFlags'] as List? ?? const [])
          .map(
            (flag) => SafetyFlag.values.firstWhere(
              (element) => element.name == flag,
            ),
          )
          .toList(),
    );
  }
}
