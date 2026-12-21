import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_nav.dart';
import '../../../app/theme/colors.dart';
import '../../../models/flashcard.dart';
import '../../../providers/flashcard_provider.dart';
import 'new_flashcard_page.dart';

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key});

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  bool _mine = true; // local UI state only
  String? _revealedId; // local UI state only

  void _openForm([Flashcard? card]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => NewFlashcardPage(existing: card)),
    );
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _delete(FlashcardProvider p, Flashcard card) async {
    final ok = await p.remove(card);
    if (mounted) _snack(ok ? 'Flashcard deleted.' : 'Could not delete the card.');
  }

  Future<void> _toggleShare(FlashcardProvider p, Flashcard card) async {
    final ok = await p.setShared(card, !card.isShared);
    if (!mounted) return;
    _snack(
      !ok
          ? 'Could not update the card.'
          : card.isShared
          ? 'Card is no longer shared.'
          : 'Card shared with everyone.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FlashcardProvider>();
    final cards = _mine ? p.mine : p.shared;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flashcards',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Home',
            onPressed: () => AppNav.goHome?.call(),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () => AppNav.openProfile?.call(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _tab('Mine', true)),
                  const SizedBox(width: 8),
                  Expanded(child: _tab('Shared', false)),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(child: _body(p, cards)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _mine = true;
                      _revealedId = null;
                    });
                    _openForm();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(150, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('Add a new card'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, bool mine) {
    final selected = _mine == mine;
    return ElevatedButton(
      onPressed: () => setState(() {
        _mine = mine;
        _revealedId = null;
      }),
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? AppColors.primary : Colors.grey.shade200,
        foregroundColor: selected ? Colors.white : Colors.grey,
        minimumSize: const Size(100, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      child: Text(label),
    );
  }

  /// Loading, error and empty states, then the list.
  Widget _body(FlashcardProvider p, List<Flashcard> cards) {
    if (p.status == LoadStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (p.status == LoadStatus.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: p.retry, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (cards.isEmpty) {
      return Center(
        child: Text(
          _mine
              ? 'You have no flashcards yet.\nTap "Add a new card" to create one.'
              : 'Nobody has shared a flashcard yet.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.builder(
      itemCount: cards.length,
      itemBuilder: (context, i) => _card(p, cards[i]),
    );
  }

  Widget _card(FlashcardProvider p, Flashcard card) {
    final revealed = _revealedId == card.id;
    final bold = const TextStyle(
      color: AppColors.primary,
      fontWeight: FontWeight.bold,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              card.question,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () =>
                  setState(() => _revealedId = revealed ? null : card.id),
              child: Text(revealed ? card.answer : 'tap to see the answer'),
            ),
            if (_mine)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _toggleShare(p, card),
                    child: Text(card.isShared ? 'Unshare' : 'Share', style: bold),
                  ),
                  TextButton(
                    onPressed: () => _openForm(card),
                    child: Text('Edit', style: bold),
                  ),
                  TextButton(
                    onPressed: () => _delete(p, card),
                    child: Text('Delete', style: bold),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
