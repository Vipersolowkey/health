import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../settings/domain/models/voice_preferences.dart';
import '../../domain/services/voice_services.dart';
import 'web/browser_speech_output_stub.dart'
    if (dart.library.html) 'web/browser_speech_output_web.dart';

class FlutterTtsSpeechOutputService implements SpeechOutputService {
  FlutterTtsSpeechOutputService(this._tts, this._preferences);

  final FlutterTts _tts;
  final VoicePreferences _preferences;
  final BrowserSpeechOutputAdapter _browserOutput = BrowserSpeechOutputAdapter();

  Future<void> configureEnglishVoice() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(_preferences.speechRate);
    await _tts.setPitch(_preferences.pitch);
    await _tts.setVolume(1.0);
  }

  @override
  Future<void> speak(String text) async {
    if (!_preferences.autoSpeakResponses) {
      return;
    }

    if (kIsWeb) {
      await _browserOutput.speak(
        text,
        speechRate: _preferences.webRate,
        pitch: _preferences.pitch,
      );
      return;
    }

    try {
      await configureEnglishVoice();
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // TTS support differs across platforms. Text chat should keep working.
    }
  }

  @override
  Future<void> stop() async {
    if (kIsWeb) {
      await _browserOutput.stop();
      return;
    }

    try {
      await _tts.stop();
    } catch (_) {
      // Ignore stop errors so voice capability does not block the session.
    }
  }
}
