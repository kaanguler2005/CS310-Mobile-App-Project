import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/study_profile.dart';
import '../../../data/services/firebase_session_service.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._service) {
    _listenToSession();
  }

  final FirebaseSessionService _service;
  StreamSubscription<User?>? _sessionSubscription;
  StreamSubscription<StudyProfile>? _profileSubscription;
  StudyProfile? _profile;
  String? _profileUid;
  String? _passwordError;
  bool _loading = true;
  bool _signingIn = false;
  bool _disposed = false;
  String? _sessionError;

  StudyProfile? get activeProfile => _profile;
  String? get passwordError => _passwordError;
  String? get sessionError => _sessionError;
  bool get loading => _loading;
  bool get signingIn => _signingIn;

  void _listenToSession() {
    _sessionSubscription = _service.sessionChanges.listen(
      _onUserChanged,
      onError: (Object error) => _onSessionError(),
    );
  }

  void retry() {
    _sessionSubscription?.cancel();
    _profileSubscription?.cancel();
    _profileUid = null;
    _profile = null;
    _sessionError = null;
    _loading = true;
    _listenToSession();
    _notify();
  }

  void _onUserChanged(User? user) {
    if (user != null && _profileUid == user.uid) return;
    _profileSubscription?.cancel();
    _profileUid = user?.uid;
    _profile = null;
    _sessionError = null;
    _loading = user != null;
    if (user != null) {
      _profileSubscription = _service.watchProfile(user).listen((profile) {
        _profile = profile;
        _sessionError = null;
        _loading = false;
        _notify();
      }, onError: (Object error) => _onSessionError());
    }
    _notify();
  }

  void _onSessionError() {
    _sessionError = 'Your account could not be loaded.';
    _loading = false;
    _notify();
  }

  String? validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Enter your email.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? validatePassword(String? value) {
    return value == null || value.isEmpty ? 'Enter your password.' : null;
  }

  Future<void> signIn(String email, String password) async {
    if (_signingIn) return;
    _signingIn = true;
    _passwordError = null;
    _notify();
    try {
      await _service.signIn(email.trim(), password);
    } on FirebaseAuthException catch (error) {
      _passwordError = switch (error.code) {
        'wrong-password' ||
        'invalid-credential' ||
        'user-not-found' => 'Wrong email or password. Try again.',
        'user-disabled' => 'This account is disabled.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        _ => 'Could not log in. Check your connection and try again.',
      };
    } catch (_) {
      _passwordError = 'Could not log in. Please try again.';
    } finally {
      _signingIn = false;
      _notify();
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _service.sendPasswordReset(email.trim());
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  }

  Future<void> changePassword(String password) =>
      _service.changePassword(password);

  Future<void> updateActiveProfile(String name, String photoUrl) async {
    final profile = _profile;
    if (profile == null) throw StateError('Sign in to edit your profile.');
    await _service.updateProfile(profile.uid, name, photoUrl);
  }

  Future<void> signOut() => _service.signOut();

  void clearPasswordError() {
    if (_passwordError == null) return;
    _passwordError = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
