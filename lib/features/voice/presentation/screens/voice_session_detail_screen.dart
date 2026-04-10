import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../../domain/models/voice_enums.dart';
import '../controllers/voice_controller.dart';
import '../widgets/transcript_bubble.dart';

class VoiceSessionDetailScreen extends ConsumerWidget {
  const VoiceSessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionDetailProvider(sessionId));

    return Scaffold(
      appBar: AppBar(title: const Text('Session Detail')),
      body: SafeArea(
        child: sessionAsync.when(
          data: (session) {
            if (session == null) {
              return ErrorStateView(
                message: 'We could not load this session.',
                onRetry: () => ref.invalidate(sessionDetailProvider(sessionId)),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(session.title, style: Theme.of(context).textTheme.titleLarge),
                          ),
                          if (session.summary != null) RiskBadge(session.summary!.result.riskLevel),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_modeLabel(session.mode)),
                      const SizedBox(height: 4),
                      Text('Created ${DateFormatter.short(session.createdAt)}'),
                    ],
                  ),
                ),
                if (session.summary != null) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Saved summary', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Text(session.summary!.result.headline, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Text(session.summary!.result.summary),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Transcript', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      ...session.messages.map(
                        (message) => TranscriptBubble(
                          role: message.role,
                          content: '${message.content}\n${DateFormatter.short(message.createdAt)}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => const LoadingView(message: 'Loading session...'),
          error: (error, _) => ErrorStateView(
            message: error.toString(),
            onRetry: () => ref.invalidate(sessionDetailProvider(sessionId)),
          ),
        ),
      ),
    );
  }

  String _modeLabel(SessionMode mode) {
    return switch (mode) {
      SessionMode.stressSupport => 'Mode: Stress support',
      SessionMode.foodSymptomCheck => 'Mode: Food + symptom screening',
      SessionMode.calming => 'Mode: Calming support',
    };
  }
}
