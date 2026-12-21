import 'package:flutter/material.dart';

import '../../../app/theme/spacing.dart';
import '../../../shared/widgets/my_text_field.dart';
import '../../../shared/widgets/study_page.dart';
import '../viewmodels/login_view_model.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    if (_sending || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    try {
      await widget.viewModel.sendPasswordReset(_email.text);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Check your email'),
          content: const Text(
            'If an account uses that address, Firebase will send a reset link.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send the link. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StudyPage(
      title: 'Forgot password',
      child: StudyForm(
        formKey: _form,
        children: [
          const Text(
            'Type the email on your account. We will send you a link '
            'to make a new password.',
          ),
          const SizedBox(height: AppSpacing.large),
          MyTextField(
            label: 'Email',
            hint: 'name@sabanciuniv.edu',
            controller: _email,
            validator: widget.viewModel.validateEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _sendLink(),
          ),
          const SizedBox(height: AppSpacing.large),
          FilledButton(
            onPressed: _sending ? null : _sendLink,
            child: const Text('Send the link'),
          ),
        ],
      ),
    );
  }
}
