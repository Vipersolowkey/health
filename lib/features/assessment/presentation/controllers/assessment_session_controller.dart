import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/domain/models/user_profile.dart';
import '../../domain/models/assessment.dart';
import '../../domain/models/assessment_answer.dart';
import '../../domain/models/assessment_result.dart';
import '../../domain/models/question.dart';
import 'assessment_history_controller.dart';

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isAssistant,
  });

  final String text;
  final bool isAssistant;
}

class AssessmentSessionState {
  const AssessmentSessionState({
    this.questions = const [],
    this.answers = const {},
    this.messages = const [],
    this.currentQuestion,
    this.result,
    this.savedAssessment,
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
    this.hasUrgentFlag = false,
  });

  final List<Question> questions;
  final Map<String, AssessmentAnswer> answers;
  final List<ChatMessage> messages;
  final Question? currentQuestion;
  final AssessmentResult? result;
  final Assessment? savedAssessment;
  final bool isLoading;
  final bool isSubmitting;
  final String? error;
  final bool hasUrgentFlag;

  List<Question> get visibleQuestions {
    final sorted = [...questions]..sort((a, b) => a.order.compareTo(b.order));
    return sorted.where((question) {
      if (question.conditionQuestionId == null) {
        return true;
      }
      final dependency = answers[question.conditionQuestionId];
      if (dependency == null) {
        return false;
      }
      return question.conditionValues.contains(dependency.value);
    }).toList();
  }

  int get answeredCount => answers.length;

  int get totalRequiredQuestions =>
      visibleQuestions.where((question) => question.required).length;

  double get progress {
    if (totalRequiredQuestions == 0) {
      return 0;
    }
    final answeredRequired = visibleQuestions
        .where((question) => question.required && answers.containsKey(question.id))
        .length;
    return (answeredRequired / totalRequiredQuestions).clamp(0, 1).toDouble();
  }

  AssessmentSessionState copyWith({
    List<Question>? questions,
    Map<String, AssessmentAnswer>? answers,
    List<ChatMessage>? messages,
    Question? currentQuestion,
    AssessmentResult? result,
    Assessment? savedAssessment,
    bool? isLoading,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    bool? hasUrgentFlag,
    bool clearSavedAssessment = false,
  }) {
    return AssessmentSessionState(
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      messages: messages ?? this.messages,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      result: result ?? this.result,
      savedAssessment:
          clearSavedAssessment ? null : savedAssessment ?? this.savedAssessment,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : error ?? this.error,
      hasUrgentFlag: hasUrgentFlag ?? this.hasUrgentFlag,
    );
  }
}

class AssessmentSessionController extends StateNotifier<AssessmentSessionState> {
  AssessmentSessionController(this._ref) : super(const AssessmentSessionState());

  final Ref _ref;

  Future<void> start({bool forceRestart = false}) async {
    if (state.isLoading) {
      return;
    }
    if (!forceRestart && state.questions.isNotEmpty) {
      return;
    }

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSavedAssessment: true,
      result: null,
      hasUrgentFlag: false,
      messages: const [],
      answers: const {},
    );

    try {
      final user = await _ref.read(authStateProvider.future);
      if (user == null) {
        throw Exception('Ban can dang nhap de bat dau danh gia.');
      }

      final profile = await _ref.read(profileRepositoryProvider).fetchProfile(user.id);
      final questions = await _ref.read(questionRepositoryProvider).fetchQuestions();
      final next = _ref.read(questionEngineProvider).nextQuestion(questions, {});

      final opening = _buildWelcomeMessages(profile, next);

      state = state.copyWith(
        questions: questions,
        currentQuestion: next,
        messages: opening,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Khong the tai bo cau hoi ngay bay gio. Vui long thu lai.',
      );
    }
  }

  void answerCurrentQuestion(String value, {String? label}) {
    final question = state.currentQuestion;
    if (question == null) {
      return;
    }

    final selectedLabel =
        label ?? question.options.firstWhereOrNull((option) => option.value == value)?.label ?? value;

    final answers = {
      ...state.answers,
      question.id: AssessmentAnswer(
        questionId: question.id,
        value: value,
        label: selectedLabel,
        questionPrompt: question.prompt,
        category: question.category,
      ),
    };

    final questionMap = {for (final item in state.questions) item.id: item};
    final flags = _ref.read(safetyEngineProvider).detectFlags(answers, questionMap);
    final next = _ref.read(questionEngineProvider).nextQuestion(state.questions, answers);

    final messages = [
      ...state.messages,
      ChatMessage(text: selectedLabel, isAssistant: false),
      ..._buildResponseMessages(
        question: question,
        next: next,
        hasUrgentFlag: flags.isNotEmpty,
      ),
    ];

    state = state.copyWith(
      answers: answers,
      currentQuestion: next,
      messages: messages,
      hasUrgentFlag: flags.isNotEmpty,
      clearError: true,
    );
  }

  void skipOptionalQuestion() {
    final question = state.currentQuestion;
    if (question == null || question.required) {
      return;
    }

    final skippedAnswer = AssessmentAnswer(
      questionId: question.id,
      value: 'skipped',
      label: 'Bo qua',
      questionPrompt: question.prompt,
      category: question.category,
    );

    final updatedAnswers = {
      ...state.answers,
      question.id: skippedAnswer,
    };

    final next = _ref.read(questionEngineProvider).nextQuestion(
      state.questions,
      updatedAnswers,
    );

    state = state.copyWith(
      answers: updatedAnswers,
      currentQuestion: next,
      messages: [
        ...state.messages,
        const ChatMessage(text: 'Bo qua', isAssistant: false),
        if (next != null) ...[
          const ChatMessage(
            text: 'Khong sao, minh se chuyen sang cau tiep theo.',
            isAssistant: true,
          ),
          ChatMessage(text: next.prompt, isAssistant: true),
        ],
      ],
    );
  }

  Future<AssessmentResult?> submit() async {
    if (state.questions.isEmpty) {
      await start();
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final questionMap = {for (final item in state.questions) item.id: item};
      final flags = _ref.read(safetyEngineProvider).detectFlags(state.answers, questionMap);
      final result = _ref.read(assessmentScoringEngineProvider).evaluate(
            answers: state.answers,
            safetyFlags: flags,
          );

      final user = await _ref.read(authStateProvider.future);
      if (user == null) {
        throw Exception('Ban can dang nhap de luu ket qua.');
      }

      final assessment = Assessment(
        id: 'asm_${DateTime.now().millisecondsSinceEpoch}',
        userId: user.id,
        createdAt: DateTime.now(),
        answers: state.answers.values.toList(),
        result: result,
      );

      await _ref.read(assessmentRepositoryProvider).saveAssessment(assessment);
      _ref.invalidate(assessmentHistoryProvider);
      _ref.invalidate(latestAssessmentProvider);
      _ref.invalidate(assessmentDetailProvider(assessment.id));

      state = state.copyWith(
        isSubmitting: false,
        result: result,
        savedAssessment: assessment,
        hasUrgentFlag: flags.isNotEmpty,
      );
      return result;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Khong the luu ket qua danh gia. Vui long thu lai.',
      );
      return null;
    }
  }

  List<ChatMessage> _buildWelcomeMessages(UserProfile? profile, Question? next) {
    final greeting = profile?.name.trim().isNotEmpty == true
        ? 'Chao ${profile!.name}, minh se dan ban qua mot buoi check-in ngan de sang loc dau hieu lien quan den stress.'
        : 'Minh se dan ban qua mot buoi check-in ngan de sang loc dau hieu lien quan den stress.';

    return [
      const ChatMessage(
        text:
            'Day la cong cu ho tro suc khoe, khong phai chan doan y khoa. Neu co dau hieu nguy cap, minh se huong ban sang buoc xu ly khan cap.',
        isAssistant: true,
      ),
      ChatMessage(text: greeting, isAssistant: true),
      if (next != null) ChatMessage(text: next.prompt, isAssistant: true),
    ];
  }

  List<ChatMessage> _buildResponseMessages({
    required Question question,
    required Question? next,
    required bool hasUrgentFlag,
  }) {
    if (hasUrgentFlag) {
      return const [
        ChatMessage(
          text:
              'Cam on ban da chia se. Cac thong tin vua roi co the la dau hieu can uu tien an toan ngay bay gio, nen minh se dua ban sang huong dan khan cap.',
          isAssistant: true,
        ),
      ];
    }

    final acknowledgement = switch (question.category) {
      'emotional' => 'Minh da ghi nhan cach ban dang cam thay.',
      'sleep' => 'Minh da ghi nhan thong tin ve giac ngu cua ban.',
      'physical' => 'Minh da ghi nhan cac dau hieu co the lien quan den cang thang tren co the.',
      'impact' => 'Dieu nay giup minh hieu muc do anh huong den cuoc song hang ngay.',
      'triggers' => 'Cam on, thong tin nay giup xac dinh yeu to kich hoat chinh.',
      _ => 'Cam on, minh da ghi nhan cau tra loi nay.',
    };

    return [
      ChatMessage(text: acknowledgement, isAssistant: true),
      if (next != null) ChatMessage(text: next.prompt, isAssistant: true),
      if (next == null)
        const ChatMessage(
          text:
              'Ban da hoan thanh phan tra loi. Minh co the tong hop muc do nguy co, cac yeu to dong gop va goi y buoc tiep theo an toan cho ban.',
          isAssistant: true,
        ),
    ];
  }

  void reset() {
    state = const AssessmentSessionState();
  }
}

final assessmentSessionControllerProvider = StateNotifierProvider.autoDispose<
    AssessmentSessionController, AssessmentSessionState>((ref) {
  return AssessmentSessionController(ref);
});
