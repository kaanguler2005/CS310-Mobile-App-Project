import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/flashcard.dart';

/// Data access for flashcards. Widgets never talk to Firestore directly;
/// they go through FlashcardProvider, which goes through this class.
abstract class FlashcardRepository {
  Stream<List<Flashcard>> watchMine(String uid);
  Stream<List<Flashcard>> watchShared();
  Future<void> create(Flashcard card);
  Future<void> update(Flashcard card);
  Future<void> delete(String id);
}

/// Firestore collection `flashcards`. Every document carries `ownerId`,
/// so each user only reads and writes their own cards (plus shared ones).
class FirestoreFlashcardRepository implements FlashcardRepository {
  FirestoreFlashcardRepository({FirebaseFirestore? firestore})
    : _col = (firestore ?? FirebaseFirestore.instance).collection('flashcards');

  final CollectionReference<Map<String, dynamic>> _col;

  List<Flashcard> _toList(QuerySnapshot<Map<String, dynamic>> snap) {
    final cards = snap.docs
        .map((d) => Flashcard.fromMap(d.id, d.data()))
        .toList();
    // Sorted here so no composite Firestore index is needed.
    cards.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return cards;
  }

  @override
  Stream<List<Flashcard>> watchMine(String uid) =>
      _col.where('ownerId', isEqualTo: uid).snapshots().map(_toList);

  @override
  Stream<List<Flashcard>> watchShared() =>
      _col.where('isShared', isEqualTo: true).snapshots().map(_toList);

  @override
  Future<void> create(Flashcard card) => _col.add(card.toMap());

  @override
  Future<void> update(Flashcard card) => _col.doc(card.id).update({
    'question': card.question,
    'answer': card.answer,
    'isShared': card.isShared,
  });

  @override
  Future<void> delete(String id) => _col.doc(id).delete();
}
