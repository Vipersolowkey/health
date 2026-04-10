import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../controllers/voice_controller.dart';

class VoiceSummaryScreen extends ConsumerWidget {
  const VoiceSummaryScreen({
    super.key,
    required this.sessionId,
    required this.title,
  });

  final String sessionId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionDetailProvider(sessionId));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: sessionAsync.when(
          data: (session) {
            final summary = session?.summary;
            if (session == null || summary == null) {
              return ErrorStateView(
                message: 'We could not load this summary yet.',
                onRetry: () => ref.invalidate(sessionDetailProvider(sessionId)),
              );
            }

            final result = summary.result;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RiskBadge(result.riskLevel),
                          const Spacer(),
                          Text(DateFormatter.short(summary.createdAt)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(result.headline, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 10),
                      Text(result.summary),
                      const SizedBox(height: 10),
                      Text(
                        'Confidence: ${result.confidenceLabel}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Why this result', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      ...result.explanationPoints.map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Icon(Icons.circle, size: 8),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(point)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (result.stressFactors.isNotEmpty) ...[
                  _FactorCard(title: 'Stress signals', items: result.stressFactors),
                  const SizedBox(height: 16),
                ],
                if (result.symptomFactors.isNotEmpty) ...[
                  _FactorCard(title: 'Symptom signals', items: result.symptomFactors),
                  const SizedBox(height: 16),
                ],
                if (result.foodFactors.isNotEmpty) ...[
                  _FactorCard(title: 'Food or trigger factors', items: result.foodFactors),
                  const SizedBox(height: 16),
                ],
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recommended next steps', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      ...result.recommendations.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 4),
                              Text(item.description),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'View full session',
                  onPressed: () => context.push('/voice/sessions/$sessionId'),
                  icon: Icons.history_rounded,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Back to dashboard'),
                ),
              ],
            );
          },
          loading: () => const LoadingView(message: 'Loading summary...'),
          error: (error, _) => ErrorStateView(
            message: error.toString(),
            onRetry: () => ref.invalidate(sessionDetailProvider(sessionId)),
          ),
        ),
      ),
    );
  }
}

class StressSupportSummaryScreen extends StatelessWidget {
  const StressSupportSummaryScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return VoiceSummaryScreen(
      sessionId: sessionId,
      title: 'Stress Support Summary',
    );
  }
}

class FoodSymptomSummaryScreen extends StatelessWidget {
  const FoodSymptomSummaryScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return VoiceSummaryScreen(
      sessionId: sessionId,
      title: 'Food + Symptom Summary',
    );
  }
}

class _FactorCard extends StatelessWidget {
  const _FactorCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((item) => Chip(label: Text(item))).toList(),
          ),
        ],
      ),
    );
  }
}
