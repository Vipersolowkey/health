import 'package:cloud_firestore/cloud_firestore.dart';

import 'voice_enums.dart';

class ConversationMessage {
  const ConversationMessage({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.createdAt,
    this.modality = ConversationModality.text,
  });

  final String id;
  final String sessionId;
  final ConversationRole role;
  final String content;
  final DateTime createdAt;
  final ConversationModality modality;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sessionId': sessionId,
        'role': role.name,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'modality': modality.name,
      };

  Map<String, dynamic> toFirestoreJson() => {
        'id': id,
        'sessionId': sessionId,
        'role': role.name,
        'content': content,
        'createdAt': Timestamp.fromDate(createdAt),
        'modality': modality.name,
      };

  factory ConversationMessage.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt'];
    return ConversationMessage(
      id: json['id'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      role: ConversationRole.values.firstWhere(
        (item) => item.name == json['role'],
        orElse: () => ConversationRole.user,
      ),
      content: json['content'] as String? ?? '',
      createdAt: rawCreatedAt is Timestamp
          ? rawCreatedAt.toDate()
          : DateTime.tryParse(rawCreatedAt as String? ?? '') ?? DateTime.now(),
      modality: ConversationModality.values.firstWhere(
        (item) => item.name == json['modality'],
        orElse: () => ConversationModality.text,
      ),
    );
  }
}
