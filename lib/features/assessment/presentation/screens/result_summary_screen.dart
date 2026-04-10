import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../controllers/assessment_history_controller.dart';

class ResultSummaryScreen extends ConsumerWidget {
  const ResultSummaryScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assessmentAsync = ref.watch(assessmentDetailProvider(assessmentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Tong hop ket qua')),
      body: SafeArea(
        child: assessmentAsync.when(
          data: (assessment) {
            if (assessment == null) {
              return EmptyStateView(
                title: 'Khong tim thay ket qua',
                subtitle: 'Vui long thu lai tu lich su danh gia.',
              );
            }

            final result = assessment.result;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Muc do sang loc hien tai',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 8),
                                RiskBadge(result.riskLevel),
                              ],
                            ),
                          ),
                          Text(DateFormatter.short(assessment.createdAt)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        result.summary,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        result.followUpSuggested
                            ? 'He thong goi y ban nen theo doi tiep hoac tim ho tro phu hop neu trieu chung con keo dai.'
                            : 'Hien chua thay nhu cau theo doi khan, nhung ban van nen tiep tuc quan sat tinh trang cua minh.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vi sao ra ket qua nay',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...result.why.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text('- $item'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yeu to dong gop duoc nhan dien',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...result.detectedFactors.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text('- $item'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buoc tiep theo duoc goi y',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...result.recommendations.map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            item.isUrgent
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline_rounded,
                          ),
                          title: Text(item.title),
                          subtitle: Text(item.description),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Quay lai trang chu'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push('/history/${assessment.id}'),
                  child: const Text('Xem ban ghi day du'),
                ),
              ],
            );
          },
          loading: () => const LoadingView(),
          error: (error, _) => ErrorStateView(
            message: error.toString(),
            onRetry: () => ref.invalidate(assessmentDetailProvider(assessmentId)),
          ),
        ),
      ),
    );
  }
}
