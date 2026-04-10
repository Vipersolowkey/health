import 'package:collection/collection.dart';

import '../../../../shared/data/local_storage_service.dart';
import '../../domain/models/conversation_message.dart';
import '../../domain/models/screening_result.dart';
import '../../domain/models/voice_session.dart';
import '../../domain/repositories/session_repository.dart';

class MockSessionRepository implements SessionRepository {
  MockSessionRepository(this._storage);

  final LocalStorageService _storage;

  static const _key = 'voice_sessions';

  @override
  Future<VoiceSession> createSession(VoiceSession session) async {
    final sessions = await _fetchAll();
    final updated = [session, ...sessions.where((item) => item.id != session.id)];
    await _persist(updated);
    return session;
  }

  @override
  Future<void> appendMessage(String sessionId, ConversationMessage message) async {
    final sessions = await _fetchAll();
    final updated = sessions.map((session) {
      if (session.id != sessionId) {
        return session;
      }
      return VoiceSession(
        id: session.id,
        userId: session.userId,
        mode: session.mode,
        createdAt: session.createdAt,
        updatedAt: DateTime.now(),
        title: session.title,
        summary: session.summary,
        messages: [...session.messages, message],
      );
    }).toList();
    await _persist(updated);
  }

  @override
  Future<VoiceSession?> fetchSession(String userId, String sessionId) async {
    final sessions = await _fetchAll();
    return sessions.firstWhereOrNull((item) => item.id == sessionId && item.userId == userId);
  }

  @override
  Future<List<SessionSummary>> fetchSummaries(String userId) async {
    final sessions = await _fetchAll();
    return sessions
        .where((item) => item.userId == userId && item.summary != null)
        .map((item) => item.summary!)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> saveSummary(String sessionId, SessionSummary summary) async {
    final sessions = await _fetchAll();
    final updated = sessions.map((session) {
      if (session.id != sessionId) {
        return session;
      }
      return VoiceSession(
        id: session.id,
        userId: session.userId,
        mode: session.mode,
        createdAt: session.createdAt,
        updatedAt: DateTime.now(),
        title: summary.title,
        summary: summary,
        messages: session.messages,
      );
    }).toList();
    await _persist(updated);
  }

  Future<List<VoiceSession>> _fetchAll() async {
    final items = await _storage.readJsonList(_key);
    return items.map(VoiceSession.fromJson).toList();
  }

  Future<void> _persist(List<VoiceSession> sessions) async {
    await _storage.writeJson(_key, sessions.map((e) => e.toJson()).toList());
  }
}
