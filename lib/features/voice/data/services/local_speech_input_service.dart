import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'web/browser_speech_input_stub.dart'
    if (dart.library.html) 'web/browser_speech_input_web.dart';

class LocalSpeechInputService {
  LocalSpeechInputService(this._speech);

  final SpeechToText _speech;
  final BrowserSpeechInputAdapter _browserSpeech = BrowserSpeechInputAdapter();
  bool _initialized = false;

  Future<bool> initialize() async {
    if (kIsWeb) {
      return _browserSpeech.initialize();
    }

    if (_initialized) {
      return true;
    }

    final available = await _speech.initialize(
      debugLogging: true,
      onStatus: (status) => debugPrint('STT_STATUS: $status'),
      onError: (error) => debugPrint('STT_ERROR: ${error.errorMsg} permanent=${error.permanent}'),
    );

    _initialized = available;
    return available;
  }

  Future<void> ensureInitialized() async {
    final available = await initialize();
    if (!available) {
      throw Exception(
        kIsWeb
            ? 'Speech recognition is not available in this browser session. Use Chrome or Edge on localhost/https and allow microphone permission.'
            : 'Speech recognition is not available on this device.',
      );
    }
  }

  Future<void> start({required void Function(String words) onResult}) async {
    await ensureInitialized();

    if (kIsWeb) {
      await _browserSpeech.start(onResult: onResult);
      return;
    }

    await _speech.listen(
      localeId: 'en-US',
      onResult: (result) => onResult(result.recognizedWords),
      listenMode: ListenMode.dictation,
      cancelOnError: true,
      partialResults: true,
      pauseFor: const Duration(seconds: 4),
      listenFor: const Duration(minutes: 1),
    );
  }

  Future<void> stop() async {
    if (kIsWeb) {
      await _browserSpeech.stop();
      return;
    }
    if (!_initialized) {
      return;
    }
    await _speech.stop();
  }
}
