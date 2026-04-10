import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/conversation_message.dart';
import '../../domain/models/screening_result.dart';
import '../../domain/models/voice_session.dart';
import '../../domain/repositories/session_repository.dart';

class FirestoreSessionRepository implements SessionRepository {
  FirestoreSessionRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<VoiceSession> createSession(VoiceSession session) async {
    final sessionRef = _firestore.collection('voice_sessions').doc(session.id);
    await sessionRef.set(session.toFirestoreJson());

    for (final message in session.messages) {
      await sessionRef.collection('messages').doc(message.id).set(message.toFirestoreJson());
    }

    return session;
  }

  @override
  Future<void> appendMessage(String sessionId, ConversationMessage message) async {
    await _firestore
        .collection('voice_sessions')
        .doc(sessionId)
        .collection('messages')
        .doc(message.id)
        .set(message.toFirestoreJson());

    await _firestore.collection('voice_sessions').doc(sessionId).set({
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  @override
  Future<VoiceSession?> fetchSession(String userId, String sessionId) async {
    final sessionDoc = await _firestore.collection('voice_sessions').doc(sessionId).get();
    if (!sessionDoc.exists || sessionDoc.data() == null) {
      return null;
    }

    final sessionData = sessionDoc.data()!;
    if (sessionData['userId'] != userId) {
      return null;
    }

    final messageDocs = await _firestore
        .collection('voice_sessions')
        .doc(sessionId)
        .collection('messages')
        .orderBy('createdAt')
        .get();

    final base = VoiceSession.fromJson(sessionData);
    return VoiceSession(
      id: base.id,
      userId: base.userId,
      mode: base.mode,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
      title: base.title,
      summary: base.summary,
      messages: messageDocs.docs.map((doc) => ConversationMessage.fromJson(doc.data())).toList(),
    );
  }

  @override
  Future<List<SessionSummary>> fetchSummaries(String userId) async {
    final docs = await _firestore
        .collection('voice_sessions')
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .get();

    return docs.docs
        .map((doc) => VoiceSession.fromJson(doc.data()))
        .where((session) => session.summary != null)
        .map((session) => session.summary!)
        .toList();
  }

  @override
  Future<void> saveSummary(String sessionId, SessionSummary summary) async {
    await _firestore.collection('voice_sessions').doc(sessionId).set({
      'summary': summary.toFirestoreJson(),
      'title': summary.title,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }
}
