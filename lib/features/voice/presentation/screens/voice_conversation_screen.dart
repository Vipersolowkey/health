import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../settings/domain/models/voice_preferences.dart';
import '../../../settings/presentation/controllers/voice_preferences_controller.dart';
import '../../domain/models/conversation_message.dart';
import '../../domain/models/voice_enums.dart';
import '../controllers/voice_controller.dart';
import '../widgets/transcript_bubble.dart';
import '../widgets/voice_orb_button.dart';
import '../widgets/voice_state_pill.dart';

class VoiceConversationScreen extends ConsumerStatefulWidget {
  const VoiceConversationScreen({
    super.key,
    required this.mode,
  });

  final SessionMode mode;

  @override
  ConsumerState<VoiceConversationScreen> createState() => _VoiceConversationScreenState();
}

class _VoiceConversationScreenState extends ConsumerState<VoiceConversationScreen> {
  final _textController = TextEditingController();
  bool _initialized = false;
  bool _isTextBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_initialized || !mounted) {
        return;
      }
      _initialized = true;
      await ref.read(voicePreferencesProvider.notifier).applyModePreset(widget.mode);
      await ref.read(voiceConversationControllerProvider.notifier).initialize(widget.mode);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submitText([String? seededText]) async {
    final text = (seededText ?? _textController.text).trim();
    if (text.isEmpty || _isTextBusy) return;
    setState(() => _isTextBusy = true);
    _textController.clear();
    try {
      final summary = await ref.read(voiceConversationControllerProvider.notifier).sendTextTurn(text);
      if (!mounted) return;
      if (summary != null) {
        _routeToSummary(summary.mode, summary.id, summary.result.riskLevel.name == 'urgent');
      }
    } finally {
      if (mounted) {
        setState(() => _isTextBusy = false);
      }
    }
  }

  Future<void> _toggleMic() async {
    final controller = ref.read(voiceConversationControllerProvider.notifier);
    final state = ref.read(voiceConversationControllerProvider);

    if (state.uiState == VoiceUiState.listening) {
      final summary = await controller.stopListeningAndSend();
      if (!mounted || summary == null) {
        return;
      }
      _routeToSummary(summary.mode, summary.id, summary.result.riskLevel.name == 'urgent');
      return;
    }

    await controller.beginListening();
  }

  Future<void> _finishSession() async {
    final summary = await ref.read(voiceConversationControllerProvider.notifier).finalizeSession();
    if (!mounted || summary == null) {
      return;
    }
    _routeToSummary(summary.mode, summary.id, summary.result.riskLevel.name == 'urgent');
  }

  Future<void> _startFreshSession() async {
    _textController.clear();
    await ref.read(voicePreferencesProvider.notifier).applyModePreset(widget.mode);
    await ref.read(voiceConversationControllerProvider.notifier).startFresh(widget.mode);
  }

  void _routeToSummary(String mode, String sessionId, bool urgent) {
    if (urgent) {
      context.go('/voice/safety/$sessionId');
      return;
    }
    if (mode == SessionMode.foodSymptomCheck.name) {
      context.go('/voice/summary/food/$sessionId');
      return;
    }
    context.go('/voice/summary/stress/$sessionId');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(voiceConversationControllerProvider);
    final preferences = ref.watch(voicePreferencesProvider);
    final session = state.session;
    final messages = session?.messages ?? const [];
    final quickReplies = _quickRepliesFor(widget.mode, messages);
    final sectionColor = _sectionColor(widget.mode, colorScheme);

    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle(widget.mode)),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _HeroStrip(
                sectionLabel: _sectionLabel(widget.mode),
                sectionColor: sectionColor,
                title: _intro(widget.mode),
                state: state.uiState,
                error: state.error,
              ),
            ),
            Expanded(
              child: messages.isEmpty && state.liveTranscript.isEmpty
                  ? _EmptyConversation(
                      sectionColor: sectionColor,
                      hint: _emptyHint(widget.mode),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      itemCount: messages.length + (state.liveTranscript.isNotEmpty ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < messages.length) {
                          final message = messages[index];
                          return TranscriptBubble(
                            role: message.role,
                            content: message.content,
                          );
                        }
                        return TranscriptBubble(
                          role: ConversationRole.user,
                          content: state.liveTranscript,
                        );
                      },
                    ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.45)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120A3B35),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 330),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          VoiceOrbButton(
                            state: state.uiState,
                            onTap: _toggleMic,
                            isBusy: state.isBusy && state.uiState != VoiceUiState.listening,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _statusHeadline(state.uiState),
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _statusCaption(state.uiState),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _ControlRow(
                        title: 'Mode',
                        children: [
                          _infoChip(Icons.tune_rounded, preferences.assistantStyleLabel, sectionColor),
                          _infoChip(Icons.chat_bubble_outline_rounded, preferences.responseModeLabel, sectionColor),
                          _infoChip(Icons.graphic_eq_rounded, preferences.label, sectionColor),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ControlRow(
                        title: 'Reply style',
                        children: [
                          _responseModeChip(preferences, 'Auto', ResponseModePreference.auto),
                          _responseModeChip(preferences, 'Respond', ResponseModePreference.reflect),
                          _responseModeChip(preferences, 'Ask', ResponseModePreference.askFollowUp),
                          _responseModeChip(preferences, 'Suggest', ResponseModePreference.suggest),
                          _responseModeChip(preferences, 'Summary', ResponseModePreference.summarize),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ControlRow(
                        title: 'Tone',
                        children: [
                          _assistantStyleChip(preferences, 'Supportive', AssistantStyle.supportive),
                          _assistantStyleChip(preferences, 'Clinical', AssistantStyle.clinical),
                          _assistantStyleChip(preferences, 'Casual', AssistantStyle.casual),
                          _toneChip(preferences, 'Warm', VoiceTonePreset.warm),
                          _toneChip(preferences, 'Balanced', VoiceTonePreset.balanced),
                          _toneChip(preferences, 'Clear', VoiceTonePreset.clear),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ideas to start',
                        style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: quickReplies.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final reply = quickReplies[index];
                            return ActionChip(
                              label: Text(reply),
                              onPressed: _isTextBusy ? null : () => _submitText(reply),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              minLines: 1,
                              maxLines: 4,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _submitText(),
                              decoration: InputDecoration(
                                hintText: _inputHint(widget.mode),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.filled(
                            onPressed: _isTextBusy ? null : _submitText,
                            icon: _isTextBusy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: state.isBusy ? null : _startFreshSession,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('New'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: state.isBusy ? null : _finishSession,
                              icon: const Icon(Icons.summarize_outlined),
                              label: const Text('Summary'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _responseModeChip(
    VoicePreferences preferences,
    String label,
    ResponseModePreference mode,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: preferences.responseMode == mode,
      onSelected: (_) {
        ref.read(voicePreferencesProvider.notifier).setResponseMode(mode, sessionMode: widget.mode);
      },
    );
  }

  Widget _assistantStyleChip(
    VoicePreferences preferences,
    String label,
    AssistantStyle style,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: preferences.assistantStyle == style,
      onSelected: (_) {
        ref.read(voicePreferencesProvider.notifier).setAssistantStyle(style, mode: widget.mode);
      },
    );
  }

  Widget _toneChip(
    VoicePreferences preferences,
    String label,
    VoiceTonePreset preset,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: preferences.preset == preset,
      onSelected: (_) {
        ref.read(voicePreferencesProvider.notifier).setPreset(preset, mode: widget.mode);
      },
    );
  }

  List<String> _quickRepliesFor(SessionMode mode, List<ConversationMessage> messages) {
    final hasConversation = messages.where((item) => item.role == ConversationRole.user).isNotEmpty;

    if (mode == SessionMode.foodSymptomCheck) {
      return hasConversation
          ? const [
              'It started this morning after breakfast.',
              'I ate spicy noodles and iced coffee.',
              'Does that meal sound healthy?',
              'What might be causing this?',
              'I want a realistic weight loss plan.',
            ]
          : const [
              'My stomach feels upset after eating spicy food.',
              'I feel bloated and nauseous after lunch.',
              'Is what I ate actually healthy?',
              'Can you explain a possible cause?',
              'Can you suggest a simple weight loss routine?',
            ];
    }

    if (mode == SessionMode.calming) {
      return hasConversation
          ? const [
              'Guide me through one minute of breathing.',
              'My thoughts keep racing right now.',
              'Help me slow down before I go back to work.',
            ]
          : const [
              'I feel tense and need to slow down.',
              'Can you guide a short breathing reset?',
              'I need a gentler check-in right now.',
            ];
    }

    return hasConversation
        ? const [
            'Work pressure is the biggest trigger right now.',
            'I have been sleeping about 4 to 5 hours a night.',
            'I feel tired all day and cannot focus well.',
          ]
        : const [
            'I feel overwhelmed at work lately.',
            'I have been sleeping poorly and waking up tired.',
            'I feel emotionally drained and low on energy.',
          ];
  }

  String _screenTitle(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport => 'Stress support',
      SessionMode.foodSymptomCheck => 'Food + symptom',
      SessionMode.calming => 'Calming mode',
    };
  }

  String _sectionLabel(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport => 'Stress support',
      SessionMode.foodSymptomCheck => 'Food + symptom',
      SessionMode.calming => 'Calming mode',
    };
  }

  Color _sectionColor(SessionMode mode, ColorScheme colorScheme) {
    return switch (mode) {
      SessionMode.stressSupport => colorScheme.primary,
      SessionMode.foodSymptomCheck => const Color(0xFFB96810),
      SessionMode.calming => const Color(0xFF5865C3),
    };
  }

  String _intro(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport => 'Talk about stress, sleep, pressure, or fatigue.',
      SessionMode.foodSymptomCheck => 'Talk about symptoms, meals, food quality, or a weight goal.',
      SessionMode.calming => 'Slow down, breathe, and reset gently.',
    };
  }

  String _emptyHint(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport => 'Start with what feels heaviest lately.',
      SessionMode.foodSymptomCheck => 'Start with what you ate or how your body feels now.',
      SessionMode.calming => 'Start with what feels tense right now.',
    };
  }

  String _inputHint(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport => 'Type how you have been feeling...',
      SessionMode.foodSymptomCheck => 'Type what you ate or what you are feeling...',
      SessionMode.calming => 'Type what is going on right now...',
    };
  }

  String _statusHeadline(VoiceUiState state) {
    return switch (state) {
      VoiceUiState.listening => 'Listening',
      VoiceUiState.processing => 'Thinking',
      VoiceUiState.speaking => 'Speaking',
      VoiceUiState.error => 'Needs attention',
      VoiceUiState.idle => 'Ready',
    };
  }

  String _statusCaption(VoiceUiState state) {
    return switch (state) {
      VoiceUiState.listening => 'Tap the mic again when you are done.',
      VoiceUiState.processing => 'Building the next reply now.',
      VoiceUiState.speaking => 'The reply is being played out loud.',
      VoiceUiState.error => 'You can keep going with text input.',
      VoiceUiState.idle => 'Speak naturally or type below.',
    };
  }
}

class _HeroStrip extends StatelessWidget {
  const _HeroStrip({
    required this.sectionLabel,
    required this.sectionColor,
    required this.title,
    required this.state,
    required this.error,
  });

  final String sectionLabel;
  final Color sectionColor;
  final String title;
  final VoiceUiState state;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: sectionColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  sectionLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: sectionColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              VoiceStatePill(state: state),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Support only, not a diagnosis.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
          if (kIsWeb && error == null) ...[
            const SizedBox(height: 10),
            Text(
              'Mic works best in Chrome or Edge.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation({
    required this.sectionColor,
    required this.hint,
  });

  final Color sectionColor;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: sectionColor.withOpacity(0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chat_bubble_outline_rounded, color: sectionColor, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              'Start the conversation',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hint,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: children,
        ),
      ],
    );
  }
}