import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../assessment/domain/models/recommendation.dart';
import '../../../assessment/domain/models/risk_level.dart';
import '../../../assessment/domain/models/safety_flag.dart';

class ScreeningResult {
  const ScreeningResult({
    required this.mode,
    required this.riskLevel,
    required this.headline,
    required this.summary,
    required this.explanationPoints,
    required this.foodFactors,
    required this.symptomFactors,
    required this.stressFactors,
    required this.recommendations,
    required this.followUpSuggested,
    this.confidenceLabel = 'preliminary',
    this.safetyFlags = const [],
  });

  final String mode;
  final RiskLevel riskLevel;
  final String headline;
  final String summary;
  final List<String> explanationPoints;
  final List<String> foodFactors;
  final List<String> symptomFactors;
  final List<String> stressFactors;
  final List<Recommendation> recommendations;
  final bool followUpSuggested;
  final String confidenceLabel;
  final List<SafetyFlag> safetyFlags;

  Map<String, dynamic> toJson() => {
        'mode': mode,
        'riskLevel': riskLevel.name,
        'headline': headline,
        'summary': summary,
        'explanationPoints': explanationPoints,
        'foodFactors': foodFactors,
        'symptomFactors': symptomFactors,
        'stressFactors': stressFactors,
        'recommendations': recommendations.map((e) => e.toJson()).toList(),
        'followUpSuggested': followUpSuggested,
        'confidenceLabel': confidenceLabel,
        'safetyFlags': safetyFlags.map((e) => e.name).toList(),
      };

  factory ScreeningResult.fromJson(Map<String, dynamic> json) {
    return ScreeningResult(
      mode: json['mode'] as String? ?? 'stress_support',
      riskLevel: RiskLevel.values.firstWhere(
        (item) => item.name == json['riskLevel'],
        orElse: () => RiskLevel.low,
      ),
      headline: json['headline'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      explanationPoints: List<String>.from(json['explanationPoints'] as List? ?? const []),
      foodFactors: List<String>.from(json['foodFactors'] as List? ?? const []),
      symptomFactors: List<String>.from(json['symptomFactors'] as List? ?? const []),
      stressFactors: List<String>.from(json['stressFactors'] as List? ?? const []),
      recommendations: List<Map<String, dynamic>>.from(
        json['recommendations'] as List? ?? const [],
      ).map(Recommendation.fromJson).toList(),
      followUpSuggested: json['followUpSuggested'] as bool? ?? false,
      confidenceLabel: json['confidenceLabel'] as String? ?? 'preliminary',
      safetyFlags: List<String>.from(json['safetyFlags'] as List? ?? const [])
          .map(
            (flag) => SafetyFlag.values.firstWhere(
              (item) => item.name == flag,
              orElse: () => SafetyFlag.selfHarm,
            ),
          )
          .toList(),
    );
  }
}

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.userId,
    required this.title,
    required this.mode,
    required this.createdAt,
    required this.result,
    required this.preview,
  });

  final String id;
  final String userId;
  final String title;
  final String mode;
  final DateTime createdAt;
  final ScreeningResult result;
  final String preview;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'mode': mode,
        'createdAt': createdAt.toIso8601String(),
        'result': result.toJson(),
        'preview': preview,
      };

  Map<String, dynamic> toFirestoreJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'mode': mode,
        'createdAt': Timestamp.fromDate(createdAt),
        'result': result.toJson(),
        'preview': preview,
      };

  factory SessionSummary.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt'];
    return SessionSummary(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      mode: json['mode'] as String? ?? '',
      createdAt: rawCreatedAt is Timestamp
          ? rawCreatedAt.toDate()
          : DateTime.tryParse(rawCreatedAt as String? ?? '') ?? DateTime.now(),
      result: ScreeningResult.fromJson(Map<String, dynamic>.from(json['result'] as Map? ?? {})),
      preview: json['preview'] as String? ?? '',
    );
  }
}
