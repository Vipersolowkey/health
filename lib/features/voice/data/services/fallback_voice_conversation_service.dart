import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../settings/domain/models/voice_preferences.dart';
import '../../domain/models/conversation_message.dart';
import '../../domain/models/voice_enums.dart';
import '../../domain/services/voice_services.dart';
import 'support/conversation_stage_planner.dart';

class FallbackVoiceConversationService implements VoiceConversationService {
  FallbackVoiceConversationService({
    required this.functionsClient,
    required this.speechOutputService,
    required this.speechInputService,
    required this.preferences,
  });

  final dynamic functionsClient;
  final SpeechOutputService speechOutputService;
  final dynamic speechInputService;
  final VoicePreferences preferences;
  final _uuid = const Uuid();

  @override
  Future<void> prepare() async {
    if (speechInputService != null) {
      await speechInputService.initialize();
    }
  }

  @override
  Future<String?> startListening() async {
    await prepare();
    return null;
  }

  @override
  Future<void> stopListening() async {
    if (speechInputService != null) {
      await speechInputService.stop();
    }
  }

  @override
  Future<ConversationMessage> sendTurn({
    required String sessionId,
    required SessionMode mode,
    required String userText,
    List<ConversationMessage> conversationHistory = const [],
  }) async {
    String assistantText;

    try {
      if (AppConfig.useMockServices) {
        assistantText = _buildLocalReply(mode, userText, conversationHistory);
      } else {
        final response = await functionsClient.invokeCallable('voiceConversationTurn', {
          'sessionId': sessionId,
          'mode': mode.name,
          'userText': userText,
          'conversationHistory': conversationHistory.takeLast(8).map((item) {
            return {
              'role': item.role.name,
              'content': item.content,
            };
          }).toList(),
        });
        assistantText = response['assistantText'] as String? ?? _buildLocalReply(mode, userText, conversationHistory);
      }
    } catch (_) {
      assistantText = _buildLocalReply(mode, userText, conversationHistory);
    }

    await speak(assistantText);

    return ConversationMessage(
      id: _uuid.v4(),
      sessionId: sessionId,
      role: ConversationRole.assistant,
      content: assistantText,
      createdAt: DateTime.now(),
    );
  }

  String _buildLocalReply(SessionMode mode, String text, List<ConversationMessage> conversationHistory) {
    final stageSnapshot = ConversationStagePlanner.analyze(
      mode: mode,
      userText: text,
      history: conversationHistory,
    );

    return switch (mode) {
      SessionMode.stressSupport => _stressReply(stageSnapshot),
      SessionMode.foodSymptomCheck => _foodReply(text, conversationHistory, stageSnapshot),
      SessionMode.calming => _calmingReply(stageSnapshot),
    };
  }

  String _stressReply(ConversationStageSnapshot stageSnapshot) {
    if (preferences.responseMode == ResponseModePreference.summarize) {
      return 'So far, this feels like a stress pattern with pressure building around sleep, energy, or daily strain. We can keep clarifying it gently from here.';
    }
    if (preferences.responseMode == ResponseModePreference.suggest) {
      return 'One helpful next step may be easing just one pressure point today, even if it is something small.';
    }
    if (preferences.responseMode == ResponseModePreference.reflect) {
      return 'That does sound heavy, and it makes sense that it is wearing on you.';
    }
    if (stageSnapshot.stage == 'stress_sleep') {
      return 'That sounds draining. Sleep often makes stress feel heavier too. About how many hours are you getting lately?';
    }
    if (stageSnapshot.stage == 'stress_trigger') {
      return 'That sounds like a lot to carry. What feels like the biggest source of pressure right now?';
    }
    if (stageSnapshot.stage == 'stress_duration') {
      return 'I can hear that this has been wearing on you. Has it been building for days, weeks, or longer?';
    }
    if (stageSnapshot.stage == 'stress_impact') {
      return 'Sleeping that little can hit hard. Is it affecting your focus, patience, or energy during the day?';
    }
    return 'That does sound heavy. We can take this one step at a time if you want.';
  }

  String _foodReply(
    String text,
    List<ConversationMessage> conversationHistory,
    ConversationStageSnapshot stageSnapshot,
  ) {
    final combined = [...conversationHistory.map((e) => e.content), text].join(' ').toLowerCase();

    if (_mentionsWeightLoss(combined)) {
      return 'If your goal is weight loss, a steadier plan usually works better than a harsh one: aim for regular meals, keep protein high enough to stay full, add vegetables or fruit most days, reduce sugary drinks and easy snacking, and build in walking or strength work. If you want, I can help turn that into a simple weekly routine.';
    }
    if (_asksFoodHealth(combined)) {
      return 'I would judge it by balance, not by a perfect-or-bad label. Meals with protein, fiber, fruit or vegetables, and less added sugar usually support health better, while heavily fried, sugary, salty, or highly processed choices can be tougher on energy and digestion. Tell me exactly what you ate and I can break it down.';
    }
    if (_asksCause(combined)) {
      return 'A few possible contributors could be spice, oil, caffeine, portion size, low hydration, or how quickly you ate. Timing is usually the best clue, so I would compare what you ate with when the symptoms started.';
    }
    if (preferences.responseMode == ResponseModePreference.summarize) {
      return 'So far, this sounds more like a symptom-and-exposure pattern than a conclusion. Timing, severity, and recent food or drink are the key pieces we are narrowing down.';
    }
    if (preferences.responseMode == ResponseModePreference.suggest) {
      return 'A useful next step is to notice timing, hydration, and what you ate right before the symptoms started.';
    }
    if (preferences.responseMode == ResponseModePreference.reflect) {
      return 'That sounds uncomfortable, and it helps to sort the pattern out one piece at a time.';
    }
    if (stageSnapshot.stage == 'food_timing') {
      return 'That sounds uncomfortable. When did it start, and did it begin soon after eating or drinking something?';
    }
    if (stageSnapshot.stage == 'food_severity') {
      return 'That helps a bit. How strong does it feel right now: mild, moderate, or severe?';
    }
    if (stageSnapshot.stage == 'food_exposure') {
      return 'Got it. What did you eat or drink shortly before this started?';
    }
    if (stageSnapshot.stage == 'food_related_symptoms') {
      return 'Thanks, that gives more shape to it. Are you also having vomiting, diarrhea, fever, or strong bloating?';
    }
    return 'That gives me a rough picture already. We can narrow it down with one more detail when you are ready.';
  }

  String _calmingReply(ConversationStageSnapshot stageSnapshot) {
    if (preferences.responseMode == ResponseModePreference.summarize) {
      return 'Right now this sounds like a calming moment focused on slowing the body and mind, not solving everything at once.';
    }
    if (preferences.responseMode == ResponseModePreference.suggest) {
      return 'A gentle next step would be one slow inhale for four counts and one longer exhale for six.';
    }
    if (preferences.responseMode == ResponseModePreference.reflect) {
      return 'I am here with you. We can make this gentler and slower from here.';
    }
    if (stageSnapshot.stage == 'calming_breath') {
      return 'We do not have to rush this. Try one gentle inhale for four counts and a slower exhale for six. You can do that twice.';
    }
    if (stageSnapshot.stage == 'calming_body') {
      return 'As you slow down a little, where do you feel the tension most right now?';
    }
    return 'I am here with you. We can make this gentler and slower from here.';
  }

  bool _mentionsWeightLoss(String text) {
    return _containsAny(text, ['weight loss', 'lose weight', 'fat loss', 'calorie deficit', 'diet plan', 'slim down']);
  }

  bool _asksFoodHealth(String text) {
    return _containsAny(text, ['healthy', 'good for health', 'good for me', 'is this good', 'is it healthy', 'tot cho suc khoe']);
  }

  bool _asksCause(String text) {
    return _containsAny(text, ['why', 'reason', 'cause', 'what caused', 'nguyen nhan']);
  }

  bool _containsAny(String text, List<String> needles) {
    for (final needle in needles) {
      if (text.contains(needle)) {
        return true;
      }
    }
    return false;
  }

  @override
  Future<void> speak(String text) => speechOutputService.speak(text);

  @override
  Future<void> stopSpeaking() => speechOutputService.stop();
}

extension on List<ConversationMessage> {
  List<ConversationMessage> takeLast(int count) {
    if (length <= count) {
      return this;
    }
    return sublist(length - count);
  }
}