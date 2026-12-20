import 'package:flutter/material.dart';

import '../../../app/theme/spacing.dart';
import '../../../data/models/instructor_question.dart';
import '../../../shared/widgets/data_load_error.dart';
import '../../../shared/widgets/study_page.dart';
import '../viewmodels/instructor_view_model.dart';

class InstructorCourseView extends StatefulWidget {
  const InstructorCourseView({
    super.key,
    required this.viewModel,
    required this.joinCode,
    required this.onHome,
    required this.onProfile,
    required this.onNewQuestion,
    this.onAnswers,
  });

  final InstructorViewModel viewModel;
  final String joinCode;
  final VoidCallback onHome;
  final VoidCallback onProfile;
  final VoidCallback onNewQuestion;
  final ValueChanged<InstructorQuestion>? onAnswers;

  @override
  State<InstructorCourseView> createState() => _InstructorCourseViewState();
}

class _InstructorCourseViewState extends State<InstructorCourseView> {
  late Stream<List<InstructorQuestion>> _questions = widget.viewModel
      .watchQuestions(widget.joinCode);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, child) {
        final course = widget.viewModel.courseFor(widget.joinCode);
        if (course == null) {
          return StudyPage(
            title: 'Course',
            onHome: widget.onHome,
            onProfile: widget.onProfile,
            child: const Center(child: Text('This course is unavailable.')),
          );
        }
        return StudyPage(
          title: course.title,
          onHome: widget.onHome,
          onProfile: widget.onProfile,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.large),
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('JOIN CODE', style: theme.textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.small),
                      Wrap(
                        spacing: AppSpacing.medium,
                        runSpacing: AppSpacing.small,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SelectableText(
                            course.joinCode,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('${course.studentCount} students'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              Text('QUESTIONS', style: theme.textTheme.labelMedium),
              const SizedBox(height: AppSpacing.small),
              StreamBuilder<List<InstructorQuestion>>(
                stream: _questions,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return DataLoadError(
                      message: 'Questions could not be loaded.',
                      onRetry: () => setState(() {
                        _questions = widget.viewModel.watchQuestions(
                          widget.joinCode,
                        );
                      }),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final questions = snapshot.data ?? const [];
                  if (questions.isEmpty) return const Text('No questions yet.');
                  return Column(
                    children: [
                      for (final question in questions)
                        Card.outlined(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            title: Text(
                              'Q${question.number} ${question.prompt}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              [
                                if (question.topic.isNotEmpty) question.topic,
                                question.audienceLabel,
                              ].join(', '),
                            ),
                            onTap: widget.onAnswers == null
                                ? null
                                : () => widget.onAnswers!(question),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.medium),
              FilledButton(
                onPressed: widget.onNewQuestion,
                child: const Text('Add a question'),
              ),
            ],
          ),
        );
      },
    );
  }
}
