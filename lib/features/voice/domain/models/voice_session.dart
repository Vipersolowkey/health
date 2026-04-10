import 'package:cloud_firestore/cloud_firestore.dart';

import 'conversation_message.dart';
import 'screening_result.dart';
import 'voice_enums.dart';

class VoiceSession {
  const VoiceSession({
    required this.id,
    required this.userId,
    required this.mode,
    required this.createdAt,
    required this.updatedAt,
    this.title = '',
    this.messages = const [],
    this.summary,
  });

  final String id;
  final String userId;
  final SessionMode mode;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final List<ConversationMessage> messages;
  final SessionSummary? summary;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'mode': mode.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'title': title,
        'messages': messages.map((e) => e.toJson()).toList(),
        'summary': summary?.toJson(),
      };

  Map<String, dynamic> toFirestoreJson() => {
        'id': id,
        'userId': userId,
        'mode': mode.name,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'title': title,
        'summary': summary?.toFirestoreJson(),
      };

  factory VoiceSession.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt'];
    final rawUpdatedAt = json['updatedAt'];
    return VoiceSession(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      mode: SessionMode.values.firstWhere(
        (item) => item.name == json['mode'],
        orElse: () => SessionMode.stressSupport,
      ),
      createdAt: rawCreatedAt is Timestamp
          ? rawCreatedAt.toDate()
          : DateTime.tryParse(rawCreatedAt as String? ?? '') ?? DateTime.now(),
      updatedAt: rawUpdatedAt is Timestamp
          ? rawUpdatedAt.toDate()
          : DateTime.tryParse(rawUpdatedAt as String? ?? '') ?? DateTime.now(),
      title: json['title'] as String? ?? '',
      messages: List<Map<String, dynamic>>.from(json['messages'] as List? ?? const [])
          .map(ConversationMessage.fromJson)
          .toList(),
      summary: json['summary'] == null
          ? null
          : SessionSummary.fromJson(Map<String, dynamic>.from(json['summary'] as Map)),
    );
  }
}
