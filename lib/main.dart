import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'data/services/firebase_session_service.dart';
import 'data/services/firestore_instructor_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    const local = bool.fromEnvironment('USE_FIREBASE_EMULATORS');
    if (local && !kDebugMode) {
      throw StateError(
        'Firebase emulators are available in debug builds only.',
      );
    }
    final app = local
        ? await Firebase.initializeApp(demoProjectId: 'demo-studytrack')
        : await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
    final auth = FirebaseAuth.instanceFor(app: app);
    final database = FirebaseFirestore.instanceFor(app: app);
    if (local) {
      await auth.useAuthEmulator('localhost', 9099);
      database.settings = const Settings(persistenceEnabled: false);
      database.useFirestoreEmulator('localhost', 8080);
    }
    runApp(
      StudyTrackApp(
        sessionService: FirebaseSessionService(auth, database),
        repositoryFor: (uid) => FirestoreInstructorRepository(database, uid),
      ),
    );
  } catch (error) {
    debugPrint('Firebase setup failed: $error');
    runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Firebase could not start. Configure the StudyTrack Firebase '
                'project and restart the app.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
