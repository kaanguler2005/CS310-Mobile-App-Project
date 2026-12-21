import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/app/app.dart';
import 'package:studytrack/data/models/study_profile.dart';
import 'package:studytrack/data/services/firebase_session_service.dart';
import 'package:studytrack/features/auth/viewmodels/login_view_model.dart';

class _TestSession implements FirebaseSessionService {
  @override
  Stream<User?> get sessionChanges => Stream.value(null);

  @override
  Stream<StudyProfile> watchProfile(User user) => const Stream.empty();

  @override
  Future<void> signIn(String email, String password) async {
    throw FirebaseAuthException(code: 'invalid-credential');
  }

  @override
  Future<void> changePassword(String password) async {}

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> updateProfile(String uid, String name, String photoUrl) async {}
}

Widget _buildApp() => StudyTrackApp(
  sessionService: _TestSession(),
  repositoryFor: (_) => throw StateError('No instructor is signed in.'),
);

void main() {
  group('LoginViewModel', () {
    late LoginViewModel viewModel;

    setUp(() {
      viewModel = LoginViewModel(_TestSession());
    });
    tearDown(() => viewModel.dispose());

    test('validates email', () {
      expect(viewModel.validateEmail(''), 'Enter your email.');
      expect(
        viewModel.validateEmail('not-an-email'),
        'Enter a valid email address.',
      );
      expect(viewModel.validateEmail(' student@example.com '), isNull);
    });

    test('validates password', () {
      expect(viewModel.validatePassword(''), 'Enter your password.');
      expect(viewModel.validatePassword('secret'), isNull);
    });
  });

  testWidgets('shows login screen after auth state loads', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text('StudyTrack'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
  });

  testWidgets('shows validation errors for empty form', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('shows error for Firebase invalid credentials', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong email or password. Try again.'), findsOneWidget);
  });
}
