import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/chat_bubble.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/models/question.dart';
import '../controllers/assessment_session_controller.dart';

class ChatAssessmentScreen extends ConsumerStatefulWidget {
  const ChatAssessmentScreen({super.key});

  @override
  ConsumerState<ChatAssessmentScreen> createState() =>
      _ChatAssessmentScreenState();
}

class _ChatAssessmentScreenState extends ConsumerState<ChatAssessmentScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final notifier = ref.read(assessmentSessionControllerProvider.notifier);
      notifier.start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assessmentSessionControllerProvider);
    final controller = ref.read(assessmentSessionControllerProvider.notifier);
    final question = state.currentQuestion;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-in tro chuyen'),
        actions: [
          TextButton(
            onPressed: () => context.push('/assessment/guided'),
            child: const Text('Dang form'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tien do danh gia',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: state.progress),
                    const SizedBox(height: 8),
                    Text(
                      '${state.answeredCount}/${state.totalRequiredQuestions == 0 ? state.visibleQuestions.length : state.totalRequiredQuestions} cau hoi da hoan thanh',
                    ),
                    const SizedBox(height: 4),
                    const Text(AppStrings.medicalDisclaimer),
                  ],
                ),
              ),
            ),
            Expanded(
              child: state.isLoading
                  ? const LoadingView()
                  : state.error != null && state.questions.isEmpty
                      ? ErrorStateView(
                          message: state.error!,
                          onRetry: () => controller.start(forceRestart: true),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            ...state.messages.map(
                              (message) => ChatBubble(
                                text: message.text,
                                isAssistant: message.isAssistant,
                              ),
                            ),
                            if (state.hasUrgentFlag)
                              const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: AppCard(
                                  child: Text(
                                    'He thong da phat hien dau hieu can uu tien an toan. Vui long xem huong dan khan cap thay vi tiep tuc tong hop stress thong thuong.',
                                  ),
                                ),
                              ),
                            if (state.error != null && state.questions.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  state.error!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
            ),
            if (state.hasUrgentFlag)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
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
                ),
              )
            else if (question != null)
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.prompt,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...question.options.map(
                        (option) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => controller.answerCurrentQuestion(
                                option.value,
                                label: option.label,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: Text(option.label),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (question.inputType == QuestionInputType.text)
                        _TextAnswerComposer(
                          onSend: (value) =>
                              controller.answerCurrentQuestion(value, label: value),
                        ),
                      if (!question.required && question.inputType == QuestionInputType.text)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: controller.skipOptionalQuestion,
                            child: const Text('Bo qua'),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PrimaryButton(
                    label: state.isSubmitting ? 'Dang tong hop...' : 'Xem ket qua',
                    onPressed: () async {
                      final result = await controller.submit();
                      final savedAssessment =
                          ref.read(assessmentSessionControllerProvider).savedAssessment;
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
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TextAnswerComposer extends StatefulWidget {
  const _TextAnswerComposer({required this.onSend});

  final ValueChanged<String> onSend;

  @override
  State<_TextAnswerComposer> createState() => _TextAnswerComposerState();
}

class _TextAnswerComposerState extends State<_TextAnswerComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(labelText: 'Cau tra loi cua ban'),
            onSubmitted: (value) {
              if (value.trim().isEmpty) {
                return;
              }
              widget.onSend(value.trim());
              _controller.clear();
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: () {
            if (_controller.text.trim().isEmpty) {
              return;
            }
            widget.onSend(_controller.text.trim());
            _controller.clear();
          },
          icon: const Icon(Icons.send_rounded),
        ),
      ],
    );
  }
}
