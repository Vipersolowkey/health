import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/question.dart';
import '../../domain/repositories/question_repository.dart';
import '../seed/question_seed.dart';

class FirestoreQuestionRepository implements QuestionRepository {
  FirestoreQuestionRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<Question>> fetchQuestions() async {
    final snapshot = await _firestore
        .collection('questions')
        .orderBy('order')
        .get();

    if (snapshot.docs.isEmpty) {
      return QuestionSeed.all();
    }

    return snapshot.docs.map((doc) => Question.fromJson(doc.data())).toList();
  }
}
