import 'safety_flag.dart';

enum QuestionInputType { singleChoice, multiChoice, text, number }

class QuestionOption {
  const QuestionOption({
    required this.value,
    required this.label,
    this.tags = const [],
    this.safetyFlags = const [],
  });

  final String value;
  final String label;
  final List<String> tags;
  final List<SafetyFlag> safetyFlags;

  Map<String, dynamic> toJson() => {
        'value': value,
        'label': label,
        'tags': tags,
        'safetyFlags': safetyFlags.map((e) => e.name).toList(),
      };

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      value: json['value'] as String,
      label: json['label'] as String? ?? '',
      tags: List<String>.from(json['tags'] as List? ?? const []),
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

class Question {
  const Question({
    required this.id,
    required this.prompt,
    required this.category,
    required this.inputType,
    this.options = const [],
    this.placeholder,
    this.conditionQuestionId,
    this.conditionValues = const [],
    this.order = 0,
    this.required = true,
  });

  final String id;
  final String prompt;
  final String category;
  final QuestionInputType inputType;
  final List<QuestionOption> options;
  final String? placeholder;
  final String? conditionQuestionId;
  final List<String> conditionValues;
  final int order;
  final bool required;

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'category': category,
        'inputType': inputType.name,
        'options': options.map((e) => e.toJson()).toList(),
        'placeholder': placeholder,
        'conditionQuestionId': conditionQuestionId,
        'conditionValues': conditionValues,
        'order': order,
        'required': required,
      };

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      prompt: json['prompt'] as String? ?? '',
      category: json['category'] as String? ?? '',
      inputType: QuestionInputType.values.firstWhere(
        (element) => element.name == json['inputType'],
        orElse: () => QuestionInputType.singleChoice,
      ),
      options: List<Map<String, dynamic>>.from(json['options'] as List? ?? const [])
          .map(QuestionOption.fromJson)
          .toList(),
      placeholder: json['placeholder'] as String?,
      conditionQuestionId: json['conditionQuestionId'] as String?,
      conditionValues:
          List<String>.from(json['conditionValues'] as List? ?? const []),
      order: json['order'] as int? ?? 0,
      required: json['required'] as bool? ?? true,
    );
  }
}
