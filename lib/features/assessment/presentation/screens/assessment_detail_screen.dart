import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../controllers/assessment_history_controller.dart';

class AssessmentDetailScreen extends ConsumerWidget {
  const AssessmentDetailScreen({
    super.key,
    required this.assessmentId,
  });

  final String assessmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assessmentAsync = ref.watch(assessmentDetailProvider(assessmentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiet danh gia')),
      body: SafeArea(
        child: assessmentAsync.when(
          data: (assessment) {
            if (assessment == null) {
              return const EmptyStateView(
                title: 'Khong tim thay ban ghi',
                subtitle: 'Ban ghi co the chua dong bo hoac da bi xoa.',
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RiskBadge(assessment.result.riskLevel),
                          Text(DateFormatter.short(assessment.createdAt)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        assessment.result.summary,
                        style: Theme.of(context).textTheme.titleMedium,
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
                        'Ly do giai thich ket qua',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...assessment.result.why.map(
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
                        'Cau tra loi da ghi nhan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...assessment.answers.map(
                        (answer) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                answer.questionPrompt ?? answer.questionId,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(answer.label),
                            ],
                          ),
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
                      ...assessment.result.recommendations.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(item.description),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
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
