import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/flashcard.dart';
import '../services/flashcard_repository.dart';

enum LoadStatus { loading, ready, error }

/// Shared flashcard state. Every screen that reads it rebuilds when a card is
/// added, edited, shared or deleted, so no manual refresh is needed.
class FlashcardProvider extends ChangeNotifier {
  FlashcardProvider(this._repo, Stream<String?> userChanges) {
    _userSub = userChanges.listen(_onUserChanged);
  }

  final FlashcardRepository _repo;
  late final StreamSubscription<String?> _userSub;
  StreamSubscription<List<Flashcard>>? _mineSub;
  StreamSubscription<List<Flashcard>>? _sharedSub;

  String? _uid;
  List<Flashcard> _mine = const [];
  List<Flashcard> _shared = const [];
  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';
  bool _sharedLoaded = false;
  bool _mineLoaded = false;

  String? get uid => _uid;
  List<Flashcard> get mine => _mine;
  List<Flashcard> get shared => _shared;
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;

  void _onUserChanged(String? uid) {
    _cancelCardSubs();
    _uid = uid;
    _mine = const [];
    _shared = const [];
    _mineLoaded = false;
    _sharedLoaded = false;
    if (uid == null) {
      _status = LoadStatus.ready; // signed out: nothing to show
      notifyListeners();
      return;
    }
    _status = LoadStatus.loading;
    notifyListeners();
    _mineSub = _repo.watchMine(uid).listen((cards) {
      _mine = cards;
      _mineLoaded = true;
      _refreshStatus();
    }, onError: _onError);
    _sharedSub = _repo.watchShared().listen((cards) {
      _shared = cards;
      _sharedLoaded = true;
      _refreshStatus();
    }, onError: _onError);
  }

  void _refreshStatus() {
    if (_mineLoaded && _sharedLoaded) {
      _status = LoadStatus.ready;
      _errorMessage = '';
    }
    notifyListeners();
  }

  void _onError(Object error) {
    _status = LoadStatus.error;
    _errorMessage = 'Could not load flashcards. Check your connection.';
    notifyListeners();
  }

  /// Re-subscribes after an error ("Try again" button).
  void retry() => _onUserChanged(_uid);

  // ---- CRUD. Each returns true on success so the UI can show a SnackBar. ----

  Future<bool> add(String question, String answer) {
    final uid = _uid;
    if (uid == null) return Future.value(false);
    return _run(
      () => _repo.create(
        Flashcard(
          id: '',
          ownerId: uid,
          question: question.trim(),
          answer: answer.trim(),
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      ),
    );
  }

  Future<bool> edit(Flashcard card, String question, String answer) => _run(
    () => _repo.update(
      card.copyWith(question: question.trim(), answer: answer.trim()),
    ),
  );

  Future<bool> setShared(Flashcard card, bool value) =>
      _run(() => _repo.update(card.copyWith(isShared: value)));

  Future<bool> remove(Flashcard card) => _run(() => _repo.delete(card.id));

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (e) {
      debugPrint('Flashcard action failed: $e');
      return false;
    }
  }

  void _cancelCardSubs() {
    _mineSub?.cancel();
    _sharedSub?.cancel();
    _mineSub = null;
    _sharedSub = null;
  }

  @override
  void dispose() {
    _userSub.cancel();
    _cancelCardSubs();
    super.dispose();
  }
}
