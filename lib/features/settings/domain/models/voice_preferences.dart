import '../../../voice/domain/models/voice_enums.dart';

enum VoiceTonePreset { warm, balanced, clear }
enum AssistantStyle { supportive, clinical, casual }
enum ResponseModePreference { auto, reflect, askFollowUp, suggest, summarize }

class VoiceModePreferenceOverride {
  const VoiceModePreferenceOverride({
    this.preset,
    this.assistantStyle,
    this.responseMode,
  });

  final VoiceTonePreset? preset;
  final AssistantStyle? assistantStyle;
  final ResponseModePreference? responseMode;

  VoiceModePreferenceOverride copyWith({
    VoiceTonePreset? preset,
    AssistantStyle? assistantStyle,
    ResponseModePreference? responseMode,
  }) {
    return VoiceModePreferenceOverride(
      preset: preset ?? this.preset,
      assistantStyle: assistantStyle ?? this.assistantStyle,
      responseMode: responseMode ?? this.responseMode,
    );
  }

  Map<String, dynamic> toJson() => {
        if (preset != null) 'preset': preset!.name,
        if (assistantStyle != null) 'assistantStyle': assistantStyle!.name,
        if (responseMode != null) 'responseMode': responseMode!.name,
      };

  factory VoiceModePreferenceOverride.fromJson(Map<String, dynamic> json) {
    final rawPreset = json['preset'] as String?;
    final rawStyle = json['assistantStyle'] as String?;
    final rawMode = json['responseMode'] as String?;

    return VoiceModePreferenceOverride(
      preset: rawPreset == null
          ? null
          : VoiceTonePreset.values.firstWhere(
              (value) => value.name == rawPreset,
              orElse: () => VoiceTonePreset.balanced,
            ),
      assistantStyle: rawStyle == null
          ? null
          : AssistantStyle.values.firstWhere(
              (value) => value.name == rawStyle,
              orElse: () => AssistantStyle.supportive,
            ),
      responseMode: rawMode == null
          ? null
          : ResponseModePreference.values.firstWhere(
              (value) => value.name == rawMode,
              orElse: () => ResponseModePreference.auto,
            ),
    );
  }
}

class VoicePreferences {
  const VoicePreferences({
    this.preset = VoiceTonePreset.balanced,
    this.speechRate = 0.48,
    this.autoSpeakResponses = true,
    this.assistantStyle = AssistantStyle.supportive,
    this.responseMode = ResponseModePreference.auto,
    this.modeOverrides = const {},
  });

  final VoiceTonePreset preset;
  final double speechRate;
  final bool autoSpeakResponses;
  final AssistantStyle assistantStyle;
  final ResponseModePreference responseMode;
  final Map<String, VoiceModePreferenceOverride> modeOverrides;

  double get pitch {
    return switch (preset) {
      VoiceTonePreset.warm => 0.92,
      VoiceTonePreset.balanced => 1.0,
      VoiceTonePreset.clear => 1.08,
    };
  }

  double get webRate {
    return switch (preset) {
      VoiceTonePreset.warm => 0.9,
      VoiceTonePreset.balanced => 0.98,
      VoiceTonePreset.clear => 1.05,
    };
  }

  String get label {
    return switch (preset) {
      VoiceTonePreset.warm => 'Warm',
      VoiceTonePreset.balanced => 'Balanced',
      VoiceTonePreset.clear => 'Clear',
    };
  }

  String get assistantStyleLabel {
    return switch (assistantStyle) {
      AssistantStyle.supportive => 'Supportive',
      AssistantStyle.clinical => 'More clinical',
      AssistantStyle.casual => 'More casual',
    };
  }

  String get responseModeLabel {
    return switch (responseMode) {
      ResponseModePreference.auto => 'Auto',
      ResponseModePreference.reflect => 'Just respond',
      ResponseModePreference.askFollowUp => 'Ask follow-up',
      ResponseModePreference.suggest => 'Give suggestion',
      ResponseModePreference.summarize => 'Move to summary',
    };
  }

  VoiceModePreferenceOverride? overrideFor(SessionMode mode) => modeOverrides[mode.name];

  VoicePreferences copyWith({
    VoiceTonePreset? preset,
    double? speechRate,
    bool? autoSpeakResponses,
    AssistantStyle? assistantStyle,
    ResponseModePreference? responseMode,
    Map<String, VoiceModePreferenceOverride>? modeOverrides,
  }) {
    return VoicePreferences(
      preset: preset ?? this.preset,
      speechRate: speechRate ?? this.speechRate,
      autoSpeakResponses: autoSpeakResponses ?? this.autoSpeakResponses,
      assistantStyle: assistantStyle ?? this.assistantStyle,
      responseMode: responseMode ?? this.responseMode,
      modeOverrides: modeOverrides ?? this.modeOverrides,
    );
  }

  Map<String, dynamic> toJson() => {
        'preset': preset.name,
        'speechRate': speechRate,
        'autoSpeakResponses': autoSpeakResponses,
        'assistantStyle': assistantStyle.name,
        'responseMode': responseMode.name,
        'modeOverrides': modeOverrides.map((key, value) => MapEntry(key, value.toJson())),
      };

  factory VoicePreferences.fromJson(Map<String, dynamic> json) {
    final rawPreset = json['preset'] as String?;
    final preset = VoiceTonePreset.values.firstWhere(
      (value) => value.name == rawPreset,
      orElse: () => VoiceTonePreset.balanced,
    );
    final rawStyle = json['assistantStyle'] as String?;
    final assistantStyle = AssistantStyle.values.firstWhere(
      (value) => value.name == rawStyle,
      orElse: () => AssistantStyle.supportive,
    );
    final rawResponseMode = json['responseMode'] as String?;
    final responseMode = ResponseModePreference.values.firstWhere(
      (value) => value.name == rawResponseMode,
      orElse: () => ResponseModePreference.auto,
    );

    final rawOverrides = json['modeOverrides'];
    final modeOverrides = <String, VoiceModePreferenceOverride>{};
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        final value = entry.value;
        if (entry.key is String && value is Map<String, dynamic>) {
          modeOverrides[entry.key as String] = VoiceModePreferenceOverride.fromJson(value);
        } else if (entry.key is String && value is Map) {
          modeOverrides[entry.key as String] = VoiceModePreferenceOverride.fromJson(
            Map<String, dynamic>.from(value),
          );
        }
      }
    }

    return VoicePreferences(
      preset: preset,
      speechRate: (json['speechRate'] as num?)?.toDouble() ?? 0.48,
      autoSpeakResponses: json['autoSpeakResponses'] as bool? ?? true,
      assistantStyle: assistantStyle,
      responseMode: responseMode,
      modeOverrides: modeOverrides,
    );
  }
}