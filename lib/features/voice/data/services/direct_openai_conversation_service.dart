import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../settings/domain/models/voice_preferences.dart';
import '../../domain/models/conversation_message.dart';
import '../../domain/models/voice_enums.dart';
import '../../domain/services/voice_services.dart';
import 'support/conversation_stage_planner.dart';

class DirectOpenAIConversationService implements VoiceConversationService {
  DirectOpenAIConversationService({
    required this.speechOutputService,
    required this.speechInputService,
    required this.preferences,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final SpeechOutputService speechOutputService;
  final dynamic speechInputService;
  final VoicePreferences preferences;
  final http.Client _client;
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
      assistantText = await _requestLlm(mode, userText, conversationHistory);
    } catch (error, stack) {
      debugPrint('DIRECT_LLM_ERROR: $error');
      debugPrintStack(stackTrace: stack);
      assistantText = _localFallback(mode, userText, conversationHistory);
    }

    assistantText = _sanitizeAssistantText(assistantText);
    await speak(assistantText);

    return ConversationMessage(
      id: _uuid.v4(),
      sessionId: sessionId,
      role: ConversationRole.assistant,
      content: assistantText,
      createdAt: DateTime.now(),
    );
  }

  Future<String> _requestLlm(
    SessionMode mode,
    String userText,
    List<ConversationMessage> conversationHistory,
  ) async {
    if (AppConfig.directLlmApiKey.isEmpty) {
      throw Exception('${AppConfig.directLlmProviderLabel} API key is missing from --dart-define.');
    }

    final stageSnapshot = ConversationStagePlanner.analyze(
      mode: mode,
      userText: userText,
      history: conversationHistory,
    );

    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content': _buildSystemBlock(mode, userText, conversationHistory, stageSnapshot),
      },
      ...conversationHistory.takeLast(8).map((message) => {
            'role': message.role == ConversationRole.assistant ? 'assistant' : 'user',
            'content': message.content,
          }),
      {
        'role': 'user',
        'content': userText,
      },
    ];

    final response = await _client
        .post(
          Uri.parse('${AppConfig.directLlmBaseUrl}/chat/completions'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${AppConfig.directLlmApiKey}',
          },
          body: jsonEncode({
            'model': AppConfig.directLlmModel,
            'messages': messages,
            'temperature': 0.45,
            'max_tokens': 220,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('${AppConfig.directLlmProviderLabel} request failed (${response.statusCode}): ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw Exception('${AppConfig.directLlmProviderLabel} returned no choices.');
    }

    final first = choices.first as Map<String, dynamic>;
    final message = first['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    if (content == null || content.trim().isEmpty) {
      throw Exception('${AppConfig.directLlmProviderLabel} returned empty content.');
    }

    return content.trim();
  }

  String _buildSystemBlock(
    SessionMode mode,
    String userText,
    List<ConversationMessage> conversationHistory,
    ConversationStageSnapshot stageSnapshot,
  ) {
    return '${_instructions(mode)}\n\n${_buildContextNote(mode, userText, conversationHistory, stageSnapshot)}';
  }

  String _instructions(SessionMode mode) {
    final toneInstruction = switch (preferences.assistantStyle) {
      AssistantStyle.supportive => 'Use a warm, emotionally supportive, steady tone.',
      AssistantStyle.clinical => 'Use a more structured, clinical, and precise tone while still sounding humane.',
      AssistantStyle.casual => 'Use a more casual, friendly, and conversational tone without becoming sloppy.',
    };

    final responseModeInstruction = switch (preferences.responseMode) {
      ResponseModePreference.auto => 'Choose naturally between reflecting, asking one follow-up, suggesting one next step, or giving a short summary based on the stage.',
      ResponseModePreference.reflect => 'Prefer a reflective response. Do not ask a question unless absolutely necessary.',
      ResponseModePreference.askFollowUp => 'Prefer one short follow-up question after a brief reflection.',
      ResponseModePreference.suggest => 'Prefer one short practical suggestion after a brief reflection.',
      ResponseModePreference.summarize => 'Prefer a short running summary of the current pattern rather than another question.',
    };

    final base = 'You are Smart Health Assistant, a calm and empathetic health support companion. You are not a doctor and must never present a definitive diagnosis. Keep responses concise, supportive, and safe. Use natural conversational English. Sound like a thoughtful human, not a questionnaire. In most turns, start with a short natural reflection before asking anything. Do not ask a question on every single turn. When a question is needed, ask only one short question. If enough context already exists, prefer a reflective response or one practical next step instead of another question. Do not repeat generic disclaimers every turn. Do not sound robotic or overly clinical. Never say the user definitely has a disease or condition. Use wording like possible contributor, possible pattern, or preliminary impression when relevant. If the user explicitly asks for a summary, provide a short summary instead of another question. If the user mentions chest pain, severe breathing difficulty, fainting, stroke-like symptoms, severe allergic reaction, or self-harm, tell them to seek urgent help immediately and stop routine screening. $toneInstruction $responseModeInstruction';

    return switch (mode) {
      SessionMode.stressSupport => '$base You are currently in the STRESS SUPPORT section. Stay mainly on stress, sleep, fatigue, mood, focus, workload pressure, burnout, duration, and daily impact. Do not pivot into food or digestive screening unless the user strongly insists.',
      SessionMode.foodSymptomCheck => '$base You are currently in the FOOD AND SYMPTOM CHECK section. Stay mainly on symptoms, timing, severity, recent foods or drinks, hydration, nausea, diarrhea, vomiting, fever, caffeine, and whether symptoms started soon after eating or drinking. Also support three food-related needs well: 1. if the user says what they ate, you can give a practical non-judgmental read on whether that choice sounds lighter, balanced, highly processed, sugary, salty, fried, oily, high-caffeine, or generally supportive of health, 2. if they ask why symptoms happened, explain possible contributors in plain language without pretending certainty, 3. if they ask for weight loss help, give a safe starter plan with realistic calorie awareness, protein, fiber, hydration, activity, sleep, and consistency, without pushing extreme restriction or crash dieting. Do not pivot into general stress coaching unless stress is clearly a secondary contributor.',
      SessionMode.calming => '$base You are currently in the CALMING MODE section. Stay mainly on grounding, paced breathing, body tension, racing thoughts, overwhelm, and short calming guidance. Do not turn this into a clinical screening unless the user explicitly asks for that.',
    };
  }

  String _buildContextNote(
    SessionMode mode,
    String userText,
    List<ConversationMessage> conversationHistory,
    ConversationStageSnapshot stageSnapshot,
  ) {
    final combined = [...conversationHistory.map((e) => e.content), userText].join(' ').toLowerCase();
    final cues = <String>[];
    if (combined.contains('sleep') || combined.contains('insomnia')) cues.add('sleep difficulty mentioned');
    if (combined.contains('work') || combined.contains('deadline') || combined.contains('pressure')) cues.add('work pressure mentioned');
    if (combined.contains('fatigue') || combined.contains('tired') || combined.contains('exhausted')) cues.add('fatigue mentioned');
    if (combined.contains('anxious') || combined.contains('overthinking') || combined.contains('racing thoughts')) cues.add('mental overload mentioned');
    if (combined.contains('stomach') || combined.contains('nausea') || combined.contains('bloating')) cues.add('digestive symptoms mentioned');
    if (combined.contains('diarrhea') || combined.contains('vomit') || combined.contains('vomiting')) cues.add('gastro symptoms mentioned');
    if (combined.contains('coffee') || combined.contains('caffeine') || combined.contains('energy drink')) cues.add('caffeine mentioned');
    if (combined.contains('spicy') || combined.contains('fried') || combined.contains('oily')) cues.add('food trigger mentioned');
    if (_asksFoodHealth(combined)) cues.add('healthiness of food was asked');
    if (_mentionsWeightLoss(combined)) cues.add('weight-loss support requested');
    if (_asksCause(combined)) cues.add('user wants likely contributors explained');
    if (combined.contains('breathe') || combined.contains('breathing')) cues.add('user may want calming guidance');

    final redirectRule = switch (mode) {
      SessionMode.stressSupport => 'If the user speaks vaguely, guide them back to stress, sleep, fatigue, pressure, or daily impact.',
      SessionMode.foodSymptomCheck => 'If the user speaks vaguely, guide them back to symptoms, timing, severity, food quality, recent foods or drinks, and practical contributors.',
      SessionMode.calming => 'If the user speaks vaguely, guide them back to breathing, body tension, overwhelm, or grounding.',
    };

    return 'Conversation cues: ${cues.isEmpty ? 'none yet' : cues.join(', ')}. Current stage: ${stageSnapshot.stage}. Stage summary: ${stageSnapshot.summary}. Preferred next move: ${stageSnapshot.nextQuestionHint}. Use a natural, human conversational tone and avoid asking more than one question. $redirectRule Keep the reply under 90 words.';
  }

  String _sanitizeAssistantText(String text) {
    var cleaned = text.replaceAll('I cannot diagnose', 'I cannot diagnose here');
    cleaned = cleaned.replaceAll('you have ', 'you may be dealing with ');
    cleaned = cleaned.replaceAll('This is not a diagnosis, but ', '');
    final sentences = cleaned.split(RegExp(r'(?<=[.!?])\s+'));
    if (sentences.length > 4) {
      cleaned = sentences.take(4).join(' ');
    }
    return cleaned.trim();
  }

  String _localFallback(
    SessionMode mode,
    String text,
    List<ConversationMessage> conversationHistory,
  ) {
    final stageSnapshot = ConversationStagePlanner.analyze(
      mode: mode,
      userText: text,
      history: conversationHistory,
    );

    return switch (mode) {
      SessionMode.stressSupport => _stressFallback(stageSnapshot),
      SessionMode.foodSymptomCheck => _foodFallback(text, conversationHistory, stageSnapshot),
      SessionMode.calming => _calmingFallback(stageSnapshot),
    };
  }

  String _stressFallback(ConversationStageSnapshot stageSnapshot) {
    if (preferences.responseMode == ResponseModePreference.summarize) {
      return 'So far, this sounds like a stress pattern with pressure building around sleep, energy, or daily strain. We can keep clarifying it gently from here.';
    }
    if (preferences.responseMode == ResponseModePreference.suggest) {
      return 'A small next step might help here: try easing one pressure point today, even if it is just one task or one expectation.';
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

  String _foodFallback(
    String text,
    List<ConversationMessage> conversationHistory,
    ConversationStageSnapshot stageSnapshot,
  ) {
    final combined = [...conversationHistory.map((e) => e.content), text].join(' ').toLowerCase();

    if (_mentionsWeightLoss(combined)) {
      return 'If weight loss is your goal, a steady plan is usually safer than a strict one: keep protein in each meal, add vegetables or fruit, cut back on sugary drinks and late snacking, aim for regular walking or strength work, and track progress weekly rather than daily. If you want, I can help sketch a simple starter routine.';
    }
    if (_asksFoodHealth(combined)) {
      return 'From what you described, I would look at balance more than labels. Foods with protein, fiber, fruit or vegetables, and lower added sugar usually support health better, while heavily fried, sugary, salty, or highly processed meals can be harder on energy and digestion. Tell me exactly what you ate and I can break it down more clearly.';
    }
    if (_asksCause(combined)) {
      return 'A few possible contributors could be the food itself, portion size, oil or spice level, caffeine, low hydration, or simply eating too fast. The timing and the exact foods matter most here, so I would narrow it down from those first.';
    }
    if (preferences.responseMode == ResponseModePreference.summarize) {
      return 'So far, this sounds more like a symptom-and-exposure pattern than a conclusion. Timing, severity, and recent food or drink are the key pieces we are narrowing down.';
    }
    if (preferences.responseMode == ResponseModePreference.suggest) {
      return 'A useful next step is to notice timing, hydration, and what you ate right before symptoms started.';
    }
    if (preferences.responseMode == ResponseModePreference.reflect) {
      return 'That sounds uncomfortable, and it helps to slow down and sort the pattern out one piece at a time.';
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

  String _calmingFallback(ConversationStageSnapshot stageSnapshot) {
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