import 'package:firebase_core/firebase_core.dart';

class AppConfig {
  static const useMockServices =
      bool.fromEnvironment('USE_MOCK_SERVICES', defaultValue: true);

  static const functionsRegion =
      String.fromEnvironment('FUNCTIONS_REGION', defaultValue: 'us-central1');

  static const llmProvider =
      String.fromEnvironment('LLM_PROVIDER', defaultValue: 'openai');

  static const openAIApiKey =
      String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

  static const groqApiKey =
      String.fromEnvironment('GROQ_API_KEY', defaultValue: '');

  static const llmModel =
      String.fromEnvironment('LLM_MODEL', defaultValue: '');

  static const openAIModel =
      String.fromEnvironment('OPENAI_MODEL', defaultValue: 'gpt-5-mini');

  static bool get useDirectLlmFromClient => directLlmApiKey.isNotEmpty;

  static String get directLlmApiKey {
    if (_normalizedProvider == 'groq') {
      return groqApiKey;
    }
    if (_normalizedProvider == 'openai') {
      return openAIApiKey;
    }
    if (groqApiKey.isNotEmpty) {
      return groqApiKey;
    }
    return openAIApiKey;
  }

  static String get directLlmBaseUrl {
    if (_resolvedProvider == 'groq') {
      return 'https://api.groq.com/openai/v1';
    }
    return 'https://api.openai.com/v1';
  }

  static String get directLlmModel {
    if (llmModel.isNotEmpty) {
      return llmModel;
    }
    if (_resolvedProvider == 'groq') {
      return 'llama-3.3-70b-versatile';
    }
    return openAIModel;
  }

  static String get directLlmProviderLabel {
    return _resolvedProvider == 'groq' ? 'Groq' : 'OpenAI';
  }

  static String get _normalizedProvider => llmProvider.trim().toLowerCase();

  static String get _resolvedProvider {
    if (_normalizedProvider == 'groq' && groqApiKey.isNotEmpty) {
      return 'groq';
    }
    if (_normalizedProvider == 'openai' && openAIApiKey.isNotEmpty) {
      return 'openai';
    }
    if (groqApiKey.isNotEmpty) {
      return 'groq';
    }
    return 'openai';
  }

  static FirebaseOptions? get firebaseOptions {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const messagingSenderId =
        String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

    if ([apiKey, appId, messagingSenderId, projectId].any((e) => e.isEmpty)) {
      return null;
    }

    return const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
      storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
      iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
    );
  }
}
