import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/questionnaire_controller.dart';
import '../models/question_model.dart';

class QuestionnaireScreen extends GetView<QuestionnaireController> {
  const QuestionnaireScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.questionnaire.title,
          overflow: TextOverflow.ellipsis,
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.questions.isEmpty) {
          return _EmptyState(onRetry: controller.loadQuestions);
        }

        if (!controller.hasExactlyFiveQuestions) {
          return _ErrorState(
            message: controller.errorMessage.value,
            onRetry: controller.loadQuestions,
          );
        }

        return Column(
          children: [
            // Progress bar: X of Y answered
            _ProgressHeader(controller: controller),

            // Questions list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: controller.questions.length,
                itemBuilder: (context, index) {
                  final q = controller.questions[index];
                  return Obx(
                    () => _QuestionCard(
                      questionNumber: index + 1,
                      question: q,
                      selectedIndex: controller.getSelectedIndex(q.id),
                      isUnanswered: controller.unansweredIds.contains(q.id),
                      onSelect: (i) => controller.selectAnswer(q.id, i),
                    ),
                  );
                },
              ),
            ),

            // Error message + Submit button
            _SubmitSection(controller: controller),
          ],
        );
      }),
    );
  }
}

// ─── Progress Header ──────────────────────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  final QuestionnaireController controller;
  const _ProgressHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    final answered = controller.selectedAnswers.length;
    final total = controller.questions.length;
    final progress = total == 0 ? 0.0 : answered / total;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$answered of $total answered',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.outline.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Question Card ────────────────────────────────────────────────────────────

class _QuestionCard extends StatelessWidget {
  final int questionNumber;
  final QuestionModel question;
  final int? selectedIndex;
  final bool isUnanswered;
  final ValueChanged<int> onSelect;

  const _QuestionCard({
    required this.questionNumber,
    required this.question,
    required this.selectedIndex,
    required this.isUnanswered,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isUnanswered
        ? Theme.of(context).colorScheme.error
        : Colors.transparent;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question number + text
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: selectedIndex != null
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline,
                  child: Text(
                    '$questionNumber',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question.question,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            if (isUnanswered) ...[
              const SizedBox(height: 6),
              Text(
                'Please select an answer',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],

            const SizedBox(height: 8),

            // Options
            ...List.generate(question.options.length, (i) {
              return RadioListTile<int>(
                value: i,
                groupValue: selectedIndex,
                onChanged: (val) {
                  if (val != null) onSelect(val);
                },
                title: Text(question.options[i]),
                dense: true,
                contentPadding: EdgeInsets.zero,
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─── Submit Section ───────────────────────────────────────────────────────────

class _SubmitSection extends StatelessWidget {
  final QuestionnaireController controller;
  const _SubmitSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.errorMessage.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.submit,
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Submit Answers',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onRetry;
  const _EmptyState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.quiz_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('No questions found'),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

// ─── Error State (e.g. not exactly 5 questions) ─────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
