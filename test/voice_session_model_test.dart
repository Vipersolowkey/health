import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/recommendation.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/risk_level.dart';
import 'package:smart_health_assistant/features/voice/domain/models/conversation_message.dart';
import 'package:smart_health_assistant/features/voice/domain/models/screening_result.dart';
import 'package:smart_health_assistant/features/voice/domain/models/voice_enums.dart';
import 'package:smart_health_assistant/features/voice/domain/models/voice_session.dart';

void main() {
  test('voice session serializes for Firestore timestamps and local json', () {
    final session = VoiceSession(
      id: 'session_1',
      userId: 'user_1',
      mode: SessionMode.stressSupport,
      createdAt: DateTime(2026, 1, 2, 10, 30),
      updatedAt: DateTime(2026, 1, 2, 10, 45),
      title: 'Stress support screening',
      messages: [
        ConversationMessage(
          id: 'msg_1',
          sessionId: 'session_1',
          role: ConversationRole.assistant,
          content: 'Hello',
          createdAt: DateTime(2026, 1, 2, 10, 31),
        ),
      ],
      summary: SessionSummary(
        id: 'session_1',
        userId: 'user_1',
        title: 'Stress support summary',
        mode: SessionMode.stressSupport.name,
        createdAt: DateTime(2026, 1, 2, 10, 46),
        preview: 'Preview',
        result: const ScreeningResult(
          mode: 'stress_support',
          riskLevel: RiskLevel.medium,
          headline: 'Moderate stress support need',
          summary: 'Preliminary summary',
          explanationPoints: ['Sleep disruption mattered'],
          foodFactors: [],
          symptomFactors: [],
          stressFactors: ['poor sleep'],
          recommendations: [
            Recommendation(
              title: 'Reduce pressure',
              description: 'Reduce one pressure point.',
              isUrgent: false,
            ),
          ],
          followUpSuggested: true,
        ),
      ),
    );

    final firestoreJson = session.toFirestoreJson();
    expect(firestoreJson['createdAt'], isA<Timestamp>());
    expect((firestoreJson['summary'] as Map<String, dynamic>)['createdAt'], isA<Timestamp>());

    final localRoundTrip = VoiceSession.fromJson(session.toJson());
    expect(localRoundTrip.id, session.id);
    expect(localRoundTrip.summary?.result.riskLevel, RiskLevel.medium);
  });
}
