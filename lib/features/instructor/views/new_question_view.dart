import 'package:flutter/material.dart';

import '../../../app/theme/spacing.dart';
import '../../../data/models/course_member.dart';
import '../../../data/repositories/instructor_repository.dart';
import '../../../shared/widgets/data_load_error.dart';
import '../../../shared/widgets/my_text_field.dart';
import '../../../shared/widgets/study_page.dart';
import '../viewmodels/instructor_view_model.dart';

enum _Audience { all, selected }

class NewQuestionView extends StatefulWidget {
  const NewQuestionView({
    super.key,
    required this.viewModel,
    required this.joinCode,
    required this.onHome,
    required this.onProfile,
  });

  final InstructorViewModel viewModel;
  final String joinCode;
  final VoidCallback onHome;
  final VoidCallback onProfile;

  @override
  State<NewQuestionView> createState() => _NewQuestionViewState();
}

class _NewQuestionViewState extends State<NewQuestionView> {
  final _form = GlobalKey<FormState>();
  final _topic = TextEditingController();
  final _question = TextEditingController();
  final _selectedStudents = <String>{};
  late Stream<List<CourseMember>> _members = widget.viewModel.watchMembers(
    widget.joinCode,
  );
  bool _saving = false;
  _Audience _audience = _Audience.all;
  String? _audienceError;

  @override
  void dispose() {
    _topic.dispose();
    _question.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_saving) return;
    final validPrompt = _form.currentState!.validate();
    final missingStudents =
        _audience == _Audience.selected && _selectedStudents.isEmpty;
    setState(() {
      _audienceError = missingStudents ? 'Select at least one student.' : null;
    });
    if (!validPrompt || missingStudents) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await widget.viewModel.addQuestion(
        widget.joinCode,
        topic: _topic.text,
        prompt: _question.text,
        recipients: _audience == _Audience.all ? null : _selectedStudents,
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is CourseDataException
          ? error.message
          : 'Could not save the question. Check your connection and try again.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      setState(() => _saving = false);
      return;
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Question saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final audienceError = _audienceError;

    return StudyPage(
      title: 'New question',
      onHome: widget.onHome,
      onProfile: widget.onProfile,
      child: StudyForm(
        formKey: _form,
        children: [
          MyTextField(
            label: 'Topic',
            hint: 'Widgets',
            controller: _topic,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.medium),
          MyTextField(
            label: 'Question',
            hint:
                'What is the difference between a StatelessWidget and '
                'a StatefulWidget?',
            controller: _question,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a question.' : null,
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.large),
          Text('WHO GETS THIS QUESTION?', style: theme.textTheme.labelMedium),
          RadioGroup<_Audience>(
            groupValue: _audience,
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _audience = value;
                _audienceError = null;
              });
            },
            child: Column(
              children: [
                const RadioListTile<_Audience>(
                  value: _Audience.all,
                  title: Text('All students in the course'),
                  contentPadding: EdgeInsets.zero,
                ),
                const RadioListTile<_Audience>(
                  value: _Audience.selected,
                  title: Text('Only the students I pick'),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          if (_audience == _Audience.selected)
            StreamBuilder<List<CourseMember>>(
              stream: _members,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return DataLoadError(
                    message: 'Students could not be loaded.',
                    onRetry: () => setState(() {
                      _members = widget.viewModel.watchMembers(widget.joinCode);
                    }),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final members = snapshot.data ?? const [];
                if (members.isEmpty) {
                  return const Text('No students have joined yet.');
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    shrinkWrap: true,
                    primary: false,
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final member = members[index];
                      return CheckboxListTile(
                        title: Text(member.displayName),
                        value: _selectedStudents.contains(member.uid),
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedStudents.add(member.uid);
                            } else {
                              _selectedStudents.remove(member.uid);
                            }
                            _audienceError = null;
                          });
                        },
                      );
                    },
                  ),
                );
              },
            ),
          if (audienceError != null)
            Text(
              audienceError,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          const SizedBox(height: AppSpacing.large),
          FilledButton(
            onPressed: _saving ? null : _send,
            child: Text(_saving ? 'Saving…' : 'Send to students'),
          ),
        ],
      ),
    );
  }
}
