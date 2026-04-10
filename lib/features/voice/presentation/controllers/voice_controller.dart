import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../shared/data/local_storage_service.dart';
import '../../../assessment/domain/models/recommendation.dart';
import '../../../assessment/domain/models/risk_level.dart';
import '../../../assessment/domain/models/safety_flag.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../settings/presentation/controllers/voice_preferences_controller.dart';
import '../../data/repositories/firestore_session_repository.dart';
import '../../data/repositories/mock_session_repository.dart';
import '../../data/services/cloud_functions_client.dart';
import '../../data/services/cloud_functions_openai_realtime_service.dart';
import '../../data/services/direct_openai_conversation_service.dart';
import '../../data/services/fallback_voice_conversation_service.dart';
import '../../data/services/flutter_tts_speech_output_service.dart';
import '../../data/services/local_speech_input_service.dart';
import '../../data/services/rule_based_health_screening_service.dart';
import '../../domain/models/conversation_message.dart';
import '../../domain/models/screening_input.dart';
import '../../domain/models/screening_result.dart';
import '../../domain/models/voice_enums.dart';
import '../../domain/models/voice_session.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/services/voice_services.dart';

final firebaseFunctionsProvider = Provider<FirebaseFunctions>((ref) {
  return FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion);
});

final cloudFunctionsClientProvider = Provider<CloudFunctionsClient>((ref) {
  return CloudFunctionsClient(ref.watch(firebaseFunctionsProvider));
});

final speechToTextProvider = Provider<SpeechToText>((ref) => SpeechToText());
final flutterTtsProvider = Provider<FlutterTts>((ref) => FlutterTts());

final localSpeechInputServiceProvider = Provider<LocalSpeechInputService>((ref) {
  return LocalSpeechInputService(ref.watch(speechToTextProvider));
});

final speechOutputServiceProvider = Provider<SpeechOutputService>((ref) {
  return FlutterTtsSpeechOutputService(
    ref.watch(flutterTtsProvider),
    ref.watch(voicePreferencesProvider),
  );
});

final openAIRealtimeServiceProvider = Provider<OpenAIRealtimeService>((ref) {
  return CloudFunctionsOpenAIRealtimeService(ref.watch(cloudFunctionsClientProvider));
});

final healthScreeningServiceProvider = Provider<HealthScreeningService>((ref) {
  return RuleBasedHealthScreeningService();
});

final stressSupportServiceProvider = Provider<StressSupportService>((ref) {
  return RuleBasedHealthScreeningService();
});

final safetyServiceProvider = Provider<SafetyService>((ref) {
  return RuleBasedSafetyService();
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  if (AppConfig.useMockServices) {
    return MockSessionRepository(ref.watch(localStorageServiceProvider));
  }
  return FirestoreSessionRepository(ref.watch(firestoreProvider));
});

final voiceConversationServiceProvider = Provider<VoiceConversationService>((ref) {
  if (AppConfig.useDirectLlmFromClient) {
    return DirectOpenAIConversationService(
      speechOutputService: ref.watch(speechOutputServiceProvider),
      speechInputService: ref.watch(localSpeechInputServiceProvider),
      preferences: ref.watch(voicePreferencesProvider),
    );
  }

  return FallbackVoiceConversationService(
    functionsClient: ref.watch(cloudFunctionsClientProvider),
    speechOutputService: ref.watch(speechOutputServiceProvider),
    speechInputService: ref.watch(localSpeechInputServiceProvider),
    preferences: ref.watch(voicePreferencesProvider),
  );
});

class VoiceConversationState {
  const VoiceConversationState({
    this.uiState = VoiceUiState.idle,
    this.mode = SessionMode.stressSupport,
    this.session,
    this.liveTranscript = '',
    this.error,
    this.isBusy = false,
  });

  final VoiceUiState uiState;
  final SessionMode mode;
  final VoiceSession? session;
  final String liveTranscript;
  final String? error;
  final bool isBusy;

  VoiceConversationState copyWith({
    VoiceUiState? uiState,
    SessionMode? mode,
    VoiceSession? session,
    String? liveTranscript,
    String? error,
    bool clearError = false,
    bool? isBusy,
  }) {
    return VoiceConversationState(
      uiState: uiState ?? this.uiState,
      mode: mode ?? this.mode,
      session: session ?? this.session,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      error: clearError ? null : error ?? this.error,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

class VoiceConversationController extends StateNotifier<VoiceConversationState> {
  VoiceConversationController(this._ref) : super(const VoiceConversationState());

  final Ref _ref;
  final _uuid = const Uuid();

  Future<void> initialize(SessionMode mode) async {
    final currentSession = state.session;
    if (currentSession != null && currentSession.mode == mode) {
      state = state.copyWith(mode: mode, clearError: true, liveTranscript: '');
      return;
    }

    state = VoiceConversationState(
      mode: mode,
      uiState: VoiceUiState.idle,
      liveTranscript: '',
    );
    await _ensureSession(mode: mode, speakOpening: true);
  }

  Future<void> startFresh(SessionMode mode) async {
    state = VoiceConversationState(
      mode: mode,
      uiState: VoiceUiState.idle,
      liveTranscript: '',
    );
    await _ensureSession(mode: mode, speakOpening: true);
  }

  Future<String?> _resolveUserId() async {
    if (state.session != null) {
      return state.session!.userId;
    }

    if (!AppConfig.useMockServices) {
      try {
        await _ref.read(firebaseInitProvider.future);
      } catch (error) {
        debugPrint('VOICE_FIREBASE_INIT_ERROR: $error');
      }
    }

    try {
      final firebaseUser = _ref.read(firebaseAuthProvider).currentUser;
      if (firebaseUser != null) {
        return firebaseUser.uid;
      }
    } catch (error) {
      debugPrint('VOICE_CURRENT_USER_ERROR: $error');
    }

    try {
      final authUser = await _ref.read(authStateProvider.future).timeout(const Duration(seconds: 2));
      if (authUser != null) {
        return authUser.id;
      }
    } catch (error) {
      debugPrint('VOICE_AUTH_FUTURE_ERROR: $error');
    }

    if (AppConfig.useDirectLlmFromClient || AppConfig.useMockServices) {
      return 'guest-web-user';
    }

    return null;
  }

  Future<void> _ensureSession({
    required SessionMode mode,
    bool speakOpening = false,
  }) async {
    if (state.session != null && state.session!.mode == mode) {
      return;
    }

    final userId = await _resolveUserId();
    if (userId == null || userId.isEmpty) {
      state = state.copyWith(
        uiState: VoiceUiState.idle,
        error: 'You need to sign in before starting a conversation.',
      );
      return;
    }

    final opening = _openingLine(mode);
    final now = DateTime.now();
    final sessionId = _uuid.v4();

    final normalized = VoiceSession(
      id: sessionId,
      userId: userId,
      mode: mode,
      createdAt: now,
      updatedAt: now,
      title: mode == SessionMode.foodSymptomCheck
          ? 'Food and symptom screening'
          : mode == SessionMode.calming
              ? 'Calming support session'
              : 'Stress support screening',
      messages: [
        ConversationMessage(
          id: _uuid.v4(),
          sessionId: sessionId,
          role: ConversationRole.assistant,
          content: opening,
          createdAt: now,
        ),
      ],
    );

    state = state.copyWith(
      mode: mode,
      session: normalized,
      uiState: VoiceUiState.idle,
      isBusy: false,
      liveTranscript: '',
      clearError: true,
    );

    try {
      await _ref.read(sessionRepositoryProvider).createSession(normalized);
      _ref.invalidate(sessionSummariesProvider);
    } catch (error, stack) {
      debugPrint('VOICE_INIT_SESSION_PERSIST_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        error: 'Cloud sync is unavailable right now. The conversation will continue locally. Details: $error',
      );
    }

    try {
      await _ref.read(voiceConversationServiceProvider).prepare();
      if (speakOpening) {
        state = state.copyWith(uiState: VoiceUiState.speaking);
        await _ref.read(speechOutputServiceProvider).speak(opening);
        state = state.copyWith(uiState: VoiceUiState.idle);
      }
    } catch (error, stack) {
      debugPrint('VOICE_INIT_CAPABILITY_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        uiState: VoiceUiState.idle,
        error: 'Voice playback or microphone setup is unavailable right now. You can continue with text chat. Details: $error',
      );
    }
  }

  Future<void> beginListening() async {
    if (state.isBusy) {
      return;
    }

    try {
      await _ensureSession(mode: state.mode);
      if (state.session == null) {
        return;
      }

      await _ref.read(voiceConversationServiceProvider).stopSpeaking();
      state = state.copyWith(
        uiState: VoiceUiState.listening,
        isBusy: false,
        liveTranscript: '',
        clearError: true,
      );

      await _ref.read(localSpeechInputServiceProvider).start(
        onResult: (words) {
          debugPrint('VOICE_LIVE_TRANSCRIPT: $words');
          state = state.copyWith(
            liveTranscript: words,
            uiState: VoiceUiState.listening,
            isBusy: false,
          );
        },
      );
    } catch (error, stack) {
      debugPrint('VOICE_MIC_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        uiState: VoiceUiState.idle,
        isBusy: false,
        error: 'Microphone access is unavailable. Details: $error',
      );
    }
  }

  Future<SessionSummary?> stopListeningAndSend() async {
    await _ref.read(localSpeechInputServiceProvider).stop();
    await Future<void>.delayed(const Duration(milliseconds: 260));
    final transcript = state.liveTranscript.trim();

    if (transcript.isEmpty) {
      state = state.copyWith(
        uiState: VoiceUiState.idle,
        isBusy: false,
        error: 'No speech was captured. Try speaking again or type your message.',
      );
      return null;
    }

    return sendTextTurn(transcript);
  }

  Future<SessionSummary?> sendTextTurn(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(error: 'Please enter or speak a message first.');
      return null;
    }

    if (state.isBusy) {
      debugPrint('VOICE_TEXT_SKIPPED_BUSY');
      return null;
    }

    await _ensureSession(mode: state.mode);
    final session = state.session;
    if (session == null) {
      state = state.copyWith(
        uiState: VoiceUiState.idle,
        isBusy: false,
        error: 'No active session is available yet. Please try again.',
      );
      debugPrint('VOICE_TEXT_ERROR: session is null after ensureSession');
      return null;
    }

    final userMessage = ConversationMessage(
      id: _uuid.v4(),
      sessionId: session.id,
      role: ConversationRole.user,
      content: trimmed,
      createdAt: DateTime.now(),
    );

    final optimisticSession = _appendMessageLocally(session, userMessage);
    state = state.copyWith(
      session: optimisticSession,
      uiState: VoiceUiState.processing,
      isBusy: true,
      liveTranscript: '',
      clearError: true,
    );
    debugPrint('VOICE_TEXT_OPTIMISTIC_APPEND: ${optimisticSession.messages.length}');

    try {
      await _persistMessageBestEffort(optimisticSession.id, userMessage, 'VOICE_APPEND_USER_PERSIST_ERROR');

      final urgentInput = ScreeningInput(
        mode: state.mode,
        rawTranscript: trimmed,
      );

      if (_ref.read(safetyServiceProvider).hasUrgentFlags(urgentInput)) {
        final assistantMessage = ConversationMessage(
          id: _uuid.v4(),
          sessionId: optimisticSession.id,
          role: ConversationRole.assistant,
          content:
              'Your message may include urgent warning signs. Please do not rely on routine screening right now. Use the urgent guidance screen and seek immediate help if symptoms are severe.',
          createdAt: DateTime.now(),
        );
        final urgentSession = _appendMessageLocally(optimisticSession, assistantMessage);
        state = state.copyWith(
          session: urgentSession,
          uiState: VoiceUiState.idle,
          isBusy: false,
        );
        await _persistMessageBestEffort(urgentSession.id, assistantMessage, 'VOICE_APPEND_URGENT_PERSIST_ERROR');
        final summary = await _saveUrgentSummary(urgentSession, trimmed);
        return summary;
      }

      final assistantMessage = await _ref.read(voiceConversationServiceProvider).sendTurn(
            sessionId: optimisticSession.id,
            mode: state.mode,
            userText: trimmed,
            conversationHistory: optimisticSession.messages,
          );

      final updatedSession = _appendMessageLocally(optimisticSession, assistantMessage);
      state = state.copyWith(
        session: updatedSession,
        uiState: VoiceUiState.idle,
        isBusy: false,
        liveTranscript: '',
      );
      debugPrint('VOICE_TEXT_ASSISTANT_APPEND: ${updatedSession.messages.length}');

      await _persistMessageBestEffort(updatedSession.id, assistantMessage, 'VOICE_APPEND_ASSISTANT_PERSIST_ERROR');
      _ref.invalidate(sessionDetailProvider(updatedSession.id));
      _ref.invalidate(sessionSummariesProvider);
      return null;
    } catch (error, stack) {
      debugPrint('VOICE_TEXT_SEND_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        uiState: VoiceUiState.idle,
        isBusy: false,
        error: 'The assistant could not respond right now. Details: $error',
      );
      return null;
    }
  }

  Future<void> _persistMessageBestEffort(String sessionId, ConversationMessage message, String tag) async {
    try {
      await _ref.read(sessionRepositoryProvider).appendMessage(sessionId, message);
    } catch (error, stack) {
      debugPrint('$tag: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        error: 'Cloud sync is unavailable right now. The conversation will continue locally. Details: $error',
      );
    }
  }

  VoiceSession _appendMessageLocally(VoiceSession session, ConversationMessage message) {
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
  }

  Future<SessionSummary?> finalizeSession() async {
    final session = state.session;
    if (session == null) {
      state = state.copyWith(error: 'No active session is available to summarize.');
      return null;
    }

    final transcript = session.messages.map((m) => m.content).join(' ');
    final input = _buildInputFromTranscript(transcript, state.mode);
    final result = _ref.read(healthScreeningServiceProvider).screen(input);

    final summary = SessionSummary(
      id: session.id,
      userId: session.userId,
      title: state.mode == SessionMode.foodSymptomCheck
          ? 'Food and symptom screening'
          : state.mode == SessionMode.calming
              ? 'Calming support summary'
              : 'Stress support summary',
      mode: state.mode.name,
      createdAt: DateTime.now(),
      result: result,
      preview: result.summary,
    );

    final updatedSession = VoiceSession(
      id: session.id,
      userId: session.userId,
      mode: session.mode,
      createdAt: session.createdAt,
      updatedAt: DateTime.now(),
      title: session.title,
      messages: session.messages,
      summary: summary,
    );

    state = state.copyWith(session: updatedSession, uiState: VoiceUiState.idle, isBusy: false);

    try {
      await _ref.read(sessionRepositoryProvider).saveSummary(session.id, summary);
      _ref.invalidate(sessionSummariesProvider);
      _ref.invalidate(sessionDetailProvider(session.id));
    } catch (error, stack) {
      debugPrint('VOICE_SUMMARY_PERSIST_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        error: 'Summary was created locally, but cloud sync is unavailable. Details: $error',
      );
    }

    return summary;
  }

  Future<SessionSummary> _saveUrgentSummary(VoiceSession session, String transcript) async {
    final summary = SessionSummary(
      id: session.id,
      userId: session.userId,
      title: 'Urgent safety escalation',
      mode: state.mode.name,
      createdAt: DateTime.now(),
      preview: 'Urgent guidance was triggered from the conversation.',
      result: ScreeningResult(
        mode: state.mode.name,
        riskLevel: RiskLevel.urgent,
        headline: 'Urgent medical attention may be needed',
        summary:
            'This conversation included warning signs that should not be handled as a routine health screening. Please seek emergency help or urgent in-person care now if symptoms are severe or worsening.',
        explanationPoints: const [
          'The conversation included one or more urgent warning signs such as chest pain, severe breathing difficulty, fainting, stroke-like symptoms, allergic reaction, or self-harm language.',
          'The app stopped the normal flow because routine stress or symptom screening is not appropriate in this situation.',
        ],
        foodFactors: const [],
        symptomFactors: [transcript],
        stressFactors: const [],
        recommendations: const [
          Recommendation(
            title: 'Seek urgent help now',
            description: 'Call emergency services or go to the nearest emergency department if symptoms are severe, sudden, or getting worse.',
            isUrgent: true,
          ),
          Recommendation(
            title: 'Do not stay alone if you feel unsafe',
            description: 'Contact a trusted person or crisis resource immediately if you are at risk of harming yourself or feel unable to stay safe.',
            isUrgent: true,
          ),
        ],
        followUpSuggested: true,
        confidenceLabel: 'safety escalation',
        safetyFlags: _extractSafetyFlags(transcript),
      ),
    );

    final updatedSession = VoiceSession(
      id: session.id,
      userId: session.userId,
      mode: session.mode,
      createdAt: session.createdAt,
      updatedAt: DateTime.now(),
      title: session.title,
      messages: session.messages,
      summary: summary,
    );

    state = state.copyWith(session: updatedSession);

    try {
      await _ref.read(sessionRepositoryProvider).saveSummary(session.id, summary);
      _ref.invalidate(sessionSummariesProvider);
      _ref.invalidate(sessionDetailProvider(session.id));
    } catch (error, stack) {
      debugPrint('VOICE_URGENT_SUMMARY_PERSIST_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      state = state.copyWith(
        error: 'Urgent summary was created locally, but cloud sync is unavailable. Details: $error',
      );
    }

    return summary;
  }

  List<SafetyFlag> _extractSafetyFlags(String transcript) {
    final lower = transcript.toLowerCase();
    final flags = <SafetyFlag>[];

    if (lower.contains('chest pain')) {
      flags.add(SafetyFlag.chestPain);
    }
    if (lower.contains('cannot breathe') ||
        lower.contains('can not breathe') ||
        lower.contains('shortness of breath') ||
        lower.contains('kho tho')) {
      flags.add(SafetyFlag.breathingDifficulty);
    }
    if (lower.contains('fainting') || lower.contains('passed out') || lower.contains('ngat')) {
      flags.add(SafetyFlag.fainting);
    }
    if (lower.contains('stroke') ||
        lower.contains('slurred speech') ||
        lower.contains('face drooping') ||
        lower.contains('dot quy')) {
      flags.add(SafetyFlag.strokeLikeSymptoms);
    }
    if (lower.contains('allergic reaction') || lower.contains('swollen throat')) {
      flags.add(SafetyFlag.allergicReaction);
    }
    if (lower.contains('self-harm') ||
        lower.contains('hurt myself') ||
        lower.contains('suicide') ||
        lower.contains('kill myself') ||
        lower.contains('tu lam hai')) {
      flags.add(SafetyFlag.selfHarm);
    }

    return flags;
  }

  ScreeningInput _buildInputFromTranscript(String transcript, SessionMode mode) {
    final lower = transcript.toLowerCase();
    final symptomSignals = <SymptomSignal>[];
    final foodSignals = <FoodSignal>[];
    final stressSignals = <StressSignal>[];

    if (lower.contains('stomach') || lower.contains('nausea') || lower.contains('diarrhea')) {
      symptomSignals.add(const SymptomSignal(label: 'stomach discomfort', severity: 'moderate'));
    }
    if (lower.contains('headache')) {
      symptomSignals.add(const SymptomSignal(label: 'headache', severity: 'moderate'));
    }
    if (lower.contains('dizziness')) {
      symptomSignals.add(const SymptomSignal(label: 'dizziness', severity: 'moderate'));
    }
    if (lower.contains('palpitations')) {
      symptomSignals.add(const SymptomSignal(label: 'palpitations', severity: 'moderate'));
    }
    if (lower.contains('anxiety')) {
      symptomSignals.add(const SymptomSignal(label: 'anxiety', severity: 'moderate'));
    }
    if (lower.contains('spicy')) {
      foodSignals.add(const FoodSignal(label: 'spicy food', timing: 'recent'));
    }
    if (lower.contains('coffee') || lower.contains('caffeine') || lower.contains('energy drink')) {
      foodSignals.add(const FoodSignal(label: 'caffeine', timing: 'recent'));
    }
    if (lower.contains('salty') || lower.contains('processed')) {
      foodSignals.add(const FoodSignal(label: 'salty processed food', timing: 'recent'));
    }
    if (lower.contains('sleep') || lower.contains('insomnia')) {
      stressSignals.add(const StressSignal(label: 'poor sleep', weight: 2));
    }
    if (lower.contains('pressure') || lower.contains('overwhelmed')) {
      stressSignals.add(const StressSignal(label: 'pressure', weight: 2));
    }
    if (lower.contains('fatigue') || lower.contains('tired') || lower.contains('exhausted')) {
      stressSignals.add(const StressSignal(label: 'fatigue', weight: 1));
    }
    if (lower.contains('overthinking') || lower.contains('anxious') || lower.contains('racing thoughts')) {
      stressSignals.add(const StressSignal(label: 'overthinking', weight: 2));
    }
    if (lower.contains('burnout') || lower.contains('emotionally drained')) {
      stressSignals.add(const StressSignal(label: 'emotional overload', weight: 2));
    }

    return ScreeningInput(
      mode: mode,
      rawTranscript: transcript,
      symptomSignals: symptomSignals,
      foodSignals: foodSignals,
      stressSignals: stressSignals,
    );
  }

  String _openingLine(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport =>
        'Hi, I am here to support you. You can speak naturally about stress, sleep, mood, pressure, or fatigue.',
      SessionMode.foodSymptomCheck =>
        'Hi, tell me what you ate recently and what symptoms you are feeling. I will provide a preliminary screening observation, not a diagnosis.',
      SessionMode.calming =>
        'Let us slow down together. Tell me how you are feeling, and I can guide a short calming check-in.',
    };
  }
}

final voiceConversationControllerProvider =
    StateNotifierProvider<VoiceConversationController, VoiceConversationState>((ref) {
  return VoiceConversationController(ref);
});

final sessionSummariesProvider = FutureProvider<List<SessionSummary>>((ref) async {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }
  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    return [];
  }
  return ref.watch(sessionRepositoryProvider).fetchSummaries(user.id);
});

final sessionDetailProvider = FutureProvider.family<VoiceSession?, String>((ref, sessionId) async {
  if (!AppConfig.useMockServices) {
    await ref.watch(firebaseInitProvider.future);
  }
  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    return null;
  }
  return ref.watch(sessionRepositoryProvider).fetchSession(user.id, sessionId);
});








