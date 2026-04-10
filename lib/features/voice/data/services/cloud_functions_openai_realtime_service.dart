import '../../domain/services/voice_services.dart';

class CloudFunctionsOpenAIRealtimeService implements OpenAIRealtimeService {
  CloudFunctionsOpenAIRealtimeService(this._client);

  final dynamic _client;

  @override
  Future<String> createEphemeralToken() async {
    final response = await _client.invokeCallable('createRealtimeSession', {});
    return response['client_secret'] as String? ?? '';
  }

  @override
  Future<void> connect({required String sessionId}) async {
    // WebRTC / websocket client wiring is intentionally isolated here.
  }

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> sendAudioChunk(List<int> audioBytes) async {}
}
