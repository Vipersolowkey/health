class Recommendation {
  const Recommendation({
    required this.title,
    required this.description,
    required this.isUrgent,
  });

  final String title;
  final String description;
  final bool isUrgent;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'isUrgent': isUrgent,
      };

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isUrgent: json['isUrgent'] as bool? ?? false,
    );
  }
}
