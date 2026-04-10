import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/assessment.dart';
import '../../domain/repositories/assessment_repository.dart';

class FirestoreAssessmentRepository implements AssessmentRepository {
  FirestoreAssessmentRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<Assessment?> fetchAssessment(String userId, String assessmentId) async {
    final snapshot = await _firestore.collection('assessments').doc(assessmentId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    final data = snapshot.data()!;
    if (data['userId'] != userId) {
      return null;
    }

    return Assessment.fromJson(data);
  }

  @override
  Future<List<Assessment>> fetchAssessments(String userId) async {
    final snapshot = await _firestore
        .collection('assessments')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => Assessment.fromJson(doc.data())).toList();
  }

  @override
  Future<Assessment?> fetchLatestAssessment(String userId) async {
    final snapshot = await _firestore
        .collection('assessments')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      return null;
    }
    return Assessment.fromJson(snapshot.docs.first.data());
  }

  @override
  Future<void> saveAssessment(Assessment assessment) async {
    await _firestore.collection('assessments').doc(assessment.id).set(
          assessment.toFirestoreJson(),
          SetOptions(merge: true),
        );
  }
}
