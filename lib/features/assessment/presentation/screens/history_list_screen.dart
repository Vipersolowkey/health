import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../controllers/assessment_history_controller.dart';

class HistoryListScreen extends ConsumerWidget {
  const HistoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(assessmentHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Lich su danh gia')),
      body: SafeArea(
        child: historyAsync.when(
          data: (items) {
            if (items.isEmpty) {
              return const EmptyStateView(
                title: 'Chua co lich su danh gia',
                subtitle: 'Hoan thanh buoi check-in dau tien de bat dau theo doi.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemBuilder: (context, index) {
                final item = items[index];
                return AppCard(
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(DateFormatter.short(item.createdAt)),
                        subtitle: Text(item.result.summary),
                        trailing: RiskBadge(item.result.riskLevel),
                        onTap: () => context.push('/history/${item.id}'),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: item.result.detectedFactors
                              .take(2)
                              .map(
                                (factor) => Chip(
                                  label: Text(factor),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: items.length,
            );
          },
          loading: () => const LoadingView(),
          error: (error, _) => ErrorStateView(
            message: error.toString(),
            onRetry: () => ref.invalidate(assessmentHistoryProvider),
          ),
        ),
      ),
    );
  }
}
