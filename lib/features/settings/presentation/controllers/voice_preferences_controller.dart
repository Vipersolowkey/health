import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../voice/domain/models/voice_enums.dart';
import '../../domain/models/voice_preferences.dart';

final voicePreferencesProvider =
    StateNotifierProvider<VoicePreferencesController, VoicePreferences>((ref) {
  return VoicePreferencesController(ref)..load();
});

class VoicePreferencesController extends StateNotifier<VoicePreferences> {
  VoicePreferencesController(this._ref) : super(const VoicePreferences());

  static const _storageKey = 'voice_preferences';
  final Ref _ref;

  Future<void> load() async {
    final json = await _ref.read(localStorageServiceProvider).readJsonMap(_storageKey);
    if (json == null) {
      return;
    }
    state = VoicePreferences.fromJson(json);
  }

  Future<void> applyModePreset(SessionMode mode) async {
    final override = state.overrideFor(mode);
    if (override == null) {
      return;
    }

    state = state.copyWith(
      preset: override.preset ?? state.preset,
      assistantStyle: override.assistantStyle ?? state.assistantStyle,
      responseMode: override.responseMode ?? state.responseMode,
    );
    await _persist();
  }

  Future<void> setPreset(VoiceTonePreset preset, {SessionMode? mode}) async {
    state = state.copyWith(
      preset: preset,
      modeOverrides: _updatedModeOverrides(mode, (existing) => existing.copyWith(preset: preset)),
    );
    await _persist();
  }

  Future<void> setSpeechRate(double speechRate) async {
    state = state.copyWith(speechRate: (speechRate.clamp(0.35, 0.7) as num).toDouble());
    await _persist();
  }

  Future<void> setAutoSpeakResponses(bool enabled) async {
    state = state.copyWith(autoSpeakResponses: enabled);
    await _persist();
  }

  Future<void> setAssistantStyle(AssistantStyle style, {SessionMode? mode}) async {
    state = state.copyWith(
      assistantStyle: style,
      modeOverrides: _updatedModeOverrides(
        mode,
        (existing) => existing.copyWith(assistantStyle: style),
      ),
    );
    await _persist();
  }

  Future<void> setResponseMode(ResponseModePreference mode, {SessionMode? sessionMode}) async {
    state = state.copyWith(
      responseMode: mode,
      modeOverrides: _updatedModeOverrides(
        sessionMode,
        (existing) => existing.copyWith(responseMode: mode),
      ),
    );
    await _persist();
  }

  Map<String, VoiceModePreferenceOverride> _updatedModeOverrides(
    SessionMode? mode,
    VoiceModePreferenceOverride Function(VoiceModePreferenceOverride existing) transform,
  ) {
    if (mode == null) {
      return state.modeOverrides;
    }

    final updated = Map<String, VoiceModePreferenceOverride>.from(state.modeOverrides);
    final existing = updated[mode.name] ?? const VoiceModePreferenceOverride();
    updated[mode.name] = transform(existing);
    return updated;
  }

  Future<void> _persist() async {
    await _ref.read(localStorageServiceProvider).writeJson(_storageKey, state.toJson());
  }
}