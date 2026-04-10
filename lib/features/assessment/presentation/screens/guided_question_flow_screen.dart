import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/models/question.dart';
import '../controllers/assessment_session_controller.dart';

class GuidedQuestionFlowScreen extends ConsumerStatefulWidget {
  const GuidedQuestionFlowScreen({super.key});

  @override
  ConsumerState<GuidedQuestionFlowScreen> createState() =>
      _GuidedQuestionFlowScreenState();
}

class _GuidedQuestionFlowScreenState
    extends ConsumerState<GuidedQuestionFlowScreen> {
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final controller = ref.read(assessmentSessionControllerProvider.notifier);
      controller.start();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assessmentSessionControllerProvider);
    final controller = ref.read(assessmentSessionControllerProvider.notifier);
    final question = state.currentQuestion;

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in co cau truc')),
      body: SafeArea(
        child: state.isLoading
            ? const LoadingView()
            : state.error != null && state.questions.isEmpty
                ? ErrorStateView(
                    message: state.error!,
                    onRetry: () => controller.start(forceRestart: true),
                  )
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: state.hasUrgentFlag
                        ? Center(
                            child: PrimaryButton(
                              label: 'Xem huong dan khan cap',
                              onPressed: () async {
                                final result = await controller.submit();
                                if (!mounted || result == null) {
                                  return;
                                }
                                context.push('/assessment/safety');
                              },
                              isLoading: state.isSubmitting,
                              icon: Icons.warning_amber_rounded,
                            ),
                          )
                        : question == null
                            ? Center(
                                child: PrimaryButton(
                                  label: 'Xem ket qua',
                                  onPressed: () async {
                                    final result = await controller.submit();
                                    final savedAssessment = ref
                                        .read(assessmentSessionControllerProvider)
                                        .savedAssessment;
                                    if (!mounted || result == null || savedAssessment == null) {
                                      return;
                                    }
                                    context.push(
                                      result.safetyFlags.isNotEmpty
                                          ? '/assessment/safety'
                                          : '/assessment/result/${savedAssessment.id}',
                                    );
                                  },
                                  isLoading: state.isSubmitting,
                                ),
                              )
                            : ListView(
                                children: [
                                  Text(
                                    'Buoc ${state.answeredCount + 1}',
                                    style: Theme.of(context).textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(value: state.progress),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${state.answeredCount}/${state.totalRequiredQuestions == 0 ? state.visibleQuestions.length : state.totalRequiredQuestions} cau hoi da hoan thanh',
                                  ),
                                  const SizedBox(height: 16),
                                  AppCard(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          question.category.toUpperCase(),
                                          style: Theme.of(context).textTheme.labelMedium,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          question.prompt,
                                          style: Theme.of(context).textTheme.titleLarge,
                                        ),
                                        const SizedBox(height: 20),
                                        if (question.inputType == QuestionInputType.text)
                                          TextField(
                                            controller: _textController,
                                            maxLines: 3,
                                            decoration: InputDecoration(
                                              labelText: question.placeholder ??
                                                  'Cau tra loi cua ban',
                                            ),
                                            onSubmitted: (value) {
                                              if (value.trim().isEmpty) {
                                                return;
                                              }
                                              controller.answerCurrentQuestion(
                                                value.trim(),
                                                label: value.trim(),
                                              );
                                              _textController.clear();
                                            },
                                          )
                                        else
                                          ...question.options.map(
                                            (option) => Padding(
                                              padding: const EdgeInsets.only(bottom: 10),
                                              child: SizedBox(
                                                width: double.infinity,
                                                child: OutlinedButton(
                                                  onPressed: () =>
                                                      controller.answerCurrentQuestion(
                                                    option.value,
                                                    label: option.label,
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                    ),
                                                    child: Text(option.label),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (question.inputType == QuestionInputType.text) ...[
                                          const SizedBox(height: 12),
                                          PrimaryButton(
                                            label: 'Luu cau tra loi',
                                            onPressed: () {
                                              if (_textController.text.trim().isEmpty) {
                                                return;
                                              }
                                              controller.answerCurrentQuestion(
                                                _textController.text.trim(),
                                                label: _textController.text.trim(),
                                              );
                                              _textController.clear();
                                            },
                                            icon: Icons.arrow_forward_rounded,
                                          ),
                                        ],
                                        if (!question.required) ...[
                                          const SizedBox(height: 8),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: controller.skipOptionalQuestion,
                                              child: const Text('Bo qua'),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (state.error != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      state.error!,
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.error,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                  ),
      ),
    );
  }
}
