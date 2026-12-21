import 'package:flutter/material.dart';

import '../../../app/theme/colors.dart';

import 'package:provider/provider.dart';

import '../../../app/app_nav.dart';
import '../../../models/flashcard.dart';
import '../../../providers/flashcard_provider.dart';

class NewFlashcardPage extends StatefulWidget {
  const NewFlashcardPage({super.key, this.existing});

  /// null = create a new card, otherwise edit this one.
  final Flashcard? existing;

  @override
  State<NewFlashcardPage> createState() => _NewFlashcardPageState();
}

class _NewFlashcardPageState extends State<NewFlashcardPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _questionController.text = widget.existing?.question ?? '';
    _answerController.text = widget.existing?.answer ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<FlashcardProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    setState(() => _saving = true);
    final ok = existing == null
        ? await provider.add(_questionController.text, _answerController.text)
        : await provider.edit(
      existing,
      _questionController.text,
      _answerController.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(existing == null ? 'Card saved.' : 'Card updated.')),
      );
      navigator.pop();
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the card. Try again.')),
      );
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'New flashcard' : 'Edit flashcard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Home',
            onPressed: () {
              AppNav.goHome?.call();
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () {
              AppNav.openProfile?.call();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    Container(
                      alignment: Alignment.bottomLeft,
                      child: const Text(
                        "Question",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _questionController,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: 'What does setState() do?',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade200,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please write a question';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Container(
                      alignment: Alignment.bottomLeft,
                      child: const Text(
                        "Answer",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _answerController,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: 'Write the answer here',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade200,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please write an answer';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(150, 55),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: _saving
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                              : const Text('Save'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
