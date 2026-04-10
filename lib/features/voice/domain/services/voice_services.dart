import '../models/conversation_message.dart';
import '../models/screening_input.dart';
import '../models/screening_result.dart';
import '../models/voice_enums.dart';

abstract class VoiceConversationService {
  Future<void> prepare();
  Future<String?> startListening();
  Future<void> stopListening();
  Future<void> speak(String text);
  Future<void> stopSpeaking();
  Future<ConversationMessage> sendTurn({
    required String sessionId,
    required SessionMode mode,
    required String userText,
    List<ConversationMessage> conversationHistory = const [],
  });
}

abstract class OpenAIRealtimeService {
  Future<String> createEphemeralToken();
  Future<void> connect({required String sessionId});
  Future<void> disconnect();
  Future<void> sendAudioChunk(List<int> audioBytes);
}

abstract class HealthScreeningService {
  ScreeningResult screen(ScreeningInput input);
}

abstract class StressSupportService {
  ScreeningResult screenStress(ScreeningInput input);
}

abstract class SpeechOutputService {
  Future<void> speak(String text);
  Future<void> stop();
}

abstract class SafetyService {
  bool hasUrgentFlags(ScreeningInput input);
}
