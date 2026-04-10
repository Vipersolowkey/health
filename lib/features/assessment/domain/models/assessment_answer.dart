class AssessmentAnswer {
  const AssessmentAnswer({
    required this.questionId,
    required this.value,
    required this.label,
    this.questionPrompt,
    this.category,
    this.metadata = const {},
  });

  final String questionId;
  final String value;
  final String label;
  final String? questionPrompt;
  final String? category;
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'value': value,
        'label': label,
        'questionPrompt': questionPrompt,
        'category': category,
        'metadata': metadata,
      };

  factory AssessmentAnswer.fromJson(Map<String, dynamic> json) {
    return AssessmentAnswer(
      questionId: json['questionId'] as String? ?? '',
      value: json['value'] as String? ?? '',
      label: json['label'] as String? ?? '',
      questionPrompt: json['questionPrompt'] as String?,
      category: json['category'] as String?,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
    );
  }
}
