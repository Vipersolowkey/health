import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/voice_preferences.dart';
import '../controllers/voice_preferences_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voicePreferences = ref.watch(voicePreferencesProvider);
    final controller = ref.read(voicePreferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Product scope'),
                subtitle: Text(AppStrings.medicalDisclaimer),
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data mode'),
                subtitle: Text(
                  AppConfig.useMockServices
                      ? 'Running with local development storage and fallback voice responses'
                      : AppConfig.useDirectLlmFromClient
                          ? 'Running with Firebase Auth, Firestore, and direct ${AppConfig.directLlmProviderLabel} web requests for local testing'
                          : 'Running with Firebase Auth, Firestore, Cloud Functions, and API-backed voice orchestration',
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assistant voice', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text('Choose the playback tone the assistant uses for spoken replies.'),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: VoiceTonePreset.values.map((preset) {
                      final selected = preset == voicePreferences.preset;
                      return ChoiceChip(
                        label: Text(_presetLabel(preset)),
                        selected: selected,
                        onSelected: (_) => controller.setPreset(preset),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Text('Speech speed: ${voicePreferences.speechRate.toStringAsFixed(2)}'),
                  Slider(
                    value: voicePreferences.speechRate,
                    min: 0.35,
                    max: 0.7,
                    divisions: 7,
                    label: voicePreferences.speechRate.toStringAsFixed(2),
                    onChanged: (value) => controller.setSpeechRate(value),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Auto-speak assistant replies'),
                    subtitle: const Text('Turn this off if you only want text replies on screen.'),
                    value: voicePreferences.autoSpeakResponses,
                    onChanged: controller.setAutoSpeakResponses,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assistant style', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text('Choose how the assistant sounds in conversation.'),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: AssistantStyle.values.map((style) {
                      final selected = style == voicePreferences.assistantStyle;
                      return ChoiceChip(
                        label: Text(_assistantStyleLabel(style)),
                        selected: selected,
                        onSelected: (_) => controller.setAssistantStyle(style),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Text('Response preference', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text('Choose what the assistant should usually do next.'),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: ResponseModePreference.values.map((mode) {
                      final selected = mode == voicePreferences.responseMode;
                      return ChoiceChip(
                        label: Text(_responseModeLabel(mode)),
                        selected: selected,
                        onSelected: (_) => controller.setResponseMode(mode),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Urgent safety note'),
                subtitle: Text(AppStrings.urgentDisclaimer),
              ),
            ),
            const SizedBox(height: 12),
            const AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Voice fallback'),
                subtitle: Text(AppStrings.voiceBetaDisclaimer),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonal(
              onPressed: () async {
                await ref.read(authControllerProvider).signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }

  static String _presetLabel(VoiceTonePreset preset) {
    return switch (preset) {
      VoiceTonePreset.warm => 'Warm',
      VoiceTonePreset.balanced => 'Balanced',
      VoiceTonePreset.clear => 'Clear',
    };
  }

  static String _assistantStyleLabel(AssistantStyle style) {
    return switch (style) {
      AssistantStyle.supportive => 'Supportive',
      AssistantStyle.clinical => 'More clinical',
      AssistantStyle.casual => 'More casual',
    };
  }

  static String _responseModeLabel(ResponseModePreference mode) {
    return switch (mode) {
      ResponseModePreference.auto => 'Auto',
      ResponseModePreference.reflect => 'Just respond',
      ResponseModePreference.askFollowUp => 'Ask follow-up',
      ResponseModePreference.suggest => 'Give suggestion',
      ResponseModePreference.summarize => 'Move to summary',
    };
  }
}
