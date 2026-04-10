import '../../domain/models/question.dart';
import '../../domain/repositories/question_repository.dart';
import '../seed/question_seed.dart';

class MockQuestionRepository implements QuestionRepository {
  @override
  Future<List<Question>> fetchQuestions() async => QuestionSeed.all();
}
