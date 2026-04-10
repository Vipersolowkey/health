import '../models/conversation_message.dart';
import '../models/screening_result.dart';
import '../models/voice_session.dart';

abstract class SessionRepository {
  Future<VoiceSession> createSession(VoiceSession session);
  Future<void> appendMessage(String sessionId, ConversationMessage message);
  Future<void> saveSummary(String sessionId, SessionSummary summary);
  Future<List<SessionSummary>> fetchSummaries(String userId);
  Future<VoiceSession?> fetchSession(String userId, String sessionId);
}
