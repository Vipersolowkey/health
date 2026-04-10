import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../controllers/voice_controller.dart';

class VoiceHistoryListScreen extends ConsumerWidget {
  const VoiceHistoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(sessionSummariesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Conversation History')),
      body: SafeArea(
        child: summariesAsync.when(
          data: (items) {
            if (items.isEmpty) {
              return const EmptyStateView(
                title: 'No saved summaries yet',
                subtitle: 'Complete a voice conversation to see your saved history here.',
              );
            }

            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(sessionSummariesProvider),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return AppCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.title),
                      subtitle: Text('${DateFormatter.short(item.createdAt)}\n${item.preview}'),
                      isThreeLine: true,
                      trailing: RiskBadge(item.result.riskLevel),
                      onTap: () => context.push('/voice/sessions/${item.id}'),
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemCount: items.length,
              ),
            );
          },
          loading: () => const LoadingView(message: 'Loading history...'),
          error: (error, _) => ErrorStateView(
            message: error.toString(),
            onRetry: () => ref.invalidate(sessionSummariesProvider),
          ),
        ),
      ),
    );
  }
}
