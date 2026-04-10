import 'package:cloud_firestore/cloud_firestore.dart';

import 'assessment_answer.dart';
import 'assessment_result.dart';

class Assessment {
  const Assessment({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.answers,
    required this.result,
  });

  final String id;
  final String userId;
  final DateTime createdAt;
  final List<AssessmentAnswer> answers;
  final AssessmentResult result;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'createdAt': createdAt.toIso8601String(),
        'answers': answers.map((e) => e.toJson()).toList(),
        'result': result.toJson(),
      };

  Map<String, dynamic> toFirestoreJson() => {
        'id': id,
        'userId': userId,
        'createdAt': Timestamp.fromDate(createdAt),
        'answers': answers.map((e) => e.toJson()).toList(),
        'result': result.toJson(),
      };

  factory Assessment.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = json['createdAt'];
    final createdAt = switch (createdAtRaw) {
      Timestamp() => createdAtRaw.toDate(),
      String() => DateTime.tryParse(createdAtRaw) ?? DateTime.now(),
      _ => DateTime.now(),
    };

    return Assessment(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      createdAt: createdAt,
      answers: List<Map<String, dynamic>>.from(json['answers'] as List? ?? const [])
          .map(AssessmentAnswer.fromJson)
          .toList(),
      result: AssessmentResult.fromJson(
        Map<String, dynamic>.from(json['result'] as Map? ?? {}),
      ),
    );
  }
}
