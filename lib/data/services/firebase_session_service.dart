import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/study_profile.dart';

class FirebaseSessionService {
  FirebaseSessionService(this._auth, this._database);

  final FirebaseAuth _auth;
  final FirebaseFirestore _database;

  Stream<User?> get sessionChanges => _auth.authStateChanges();

  Stream<StudyProfile> watchProfile(User user) {
    return _database.collection('users').doc(user.uid).snapshots().map((
      snapshot,
    ) {
      final profile = snapshot.data() ?? const <String, dynamic>{};
      return StudyProfile.fromMap(user.uid, {
        'displayName': profile['displayName'] ?? user.displayName,
        'email': user.email,
        'role': profile['role'],
        'photoUrl': profile['photoUrl'] ?? user.photoURL,
      });
    });
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> changePassword(String password) {
    return _auth.currentUser!.updatePassword(password);
  }

  Future<void> updateProfile(String uid, String name, String photoUrl) async {
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Sign in to edit your profile.');
    }
    await _database.collection('users').doc(uid).set({
      'displayName': name.trim(),
      'photoUrl': photoUrl.trim(),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();
}
