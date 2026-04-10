import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../controllers/voice_controller.dart';

class VoiceSafetyEscalationScreen extends ConsumerWidget {
  const VoiceSafetyEscalationScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionDetailProvider(sessionId));

    return Scaffold(
      appBar: AppBar(title: const Text('Urgent Safety Guidance')),
      body: SafeArea(
        child: sessionAsync.when(
          data: (session) {
            final summary = session?.summary;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This conversation may include urgent warning signs.',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      const Text(AppStrings.urgentDisclaimer),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (summary != null)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Why the app escalated', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        ...summary.result.explanationPoints.map(
                          (point) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(point),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recommended action'),
                      SizedBox(height: 10),
                      Text('1. Call your local emergency number now if symptoms are severe, sudden, or getting worse.'),
                      SizedBox(height: 8),
                      Text('2. If you may harm yourself, contact a crisis resource or trusted person immediately and do not stay alone.'),
                      SizedBox(height: 8),
                      Text('3. Go to the nearest emergency department or urgent care when breathing, chest, neurological, or allergic symptoms are involved.'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'View session detail',
                  onPressed: () => context.push('/voice/sessions/$sessionId'),
                  icon: Icons.notes_rounded,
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
          loading: () => const LoadingView(message: 'Loading urgent guidance...'),
          error: (error, _) => ErrorStateView(
            message: error.toString(),
            onRetry: () => ref.invalidate(sessionDetailProvider(sessionId)),
          ),
        ),
      ),
    );
  }
}
