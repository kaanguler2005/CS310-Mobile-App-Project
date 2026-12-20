import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/instructor_course.dart';
import '../data/models/study_profile.dart';
import '../data/question_store.dart';
import '../data/repositories/instructor_repository.dart';
import '../data/services/firebase_session_service.dart';
import '../features/auth/viewmodels/login_view_model.dart';
import '../features/auth/views/forgot_password_view.dart';
import '../features/auth/views/login_view.dart';
import '../features/auth/views/new_password_view.dart';
import '../features/instructor/viewmodels/instructor_view_model.dart';
import '../features/instructor/views/instructor_course_view.dart';
import '../features/instructor/views/instructor_home_view.dart';
import '../features/instructor/views/new_course_view.dart';
import '../features/instructor/views/new_question_view.dart';
import '../features/profile/views/profile_view.dart';
import '../features/questions/instructor_answers_screen.dart';
import '../features/questions/student_course_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/student/views/sign_up_page.dart';
import '../features/student/views/student_home_page.dart';
import '../shared/widgets/data_load_error.dart';
import 'app_nav.dart';
import 'theme/styles.dart';

class StudyTrackApp extends StatelessWidget {
  const StudyTrackApp({
    super.key,
    required this.sessionService,
    required this.repositoryFor,
  });

  final FirebaseSessionService sessionService;
  final InstructorRepository Function(String uid) repositoryFor;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(sessionService),
      child: Consumer<LoginViewModel>(
        builder: (context, auth, child) {
          final profile = auth.activeProfile;
          if (auth.loading || auth.sessionError != null) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildStudyTrackTheme(),
              home: Scaffold(
                body: Center(
                  child: auth.loading
                      ? const CircularProgressIndicator()
                      : DataLoadError(
                          message: auth.sessionError!,
                          onRetry: auth.retry,
                        ),
                ),
              ),
            );
          }
          if (profile?.role != StudyRole.instructor) {
            return _StudyTrackRoutes(key: ValueKey(profile?.uid), auth: auth);
          }
          return ChangeNotifierProvider(
            key: ValueKey(profile!.uid),
            create: (_) => InstructorViewModel(repositoryFor(profile.uid)),
            child: _StudyTrackRoutes(auth: auth, instructor: true),
          );
        },
      ),
    );
  }
}

class _StudyTrackRoutes extends StatefulWidget {
  const _StudyTrackRoutes({
    super.key,
    required this.auth,
    this.instructor = false,
  });

  final LoginViewModel auth;
  final bool instructor;

  @override
  State<_StudyTrackRoutes> createState() => _StudyTrackRoutesState();
}

class _StudyTrackRoutesState extends State<_StudyTrackRoutes> {
  final _navigator = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  LoginViewModel get _auth => widget.auth;
  InstructorViewModel get _instructor => context.read<InstructorViewModel>();

  @override
  void initState() {
    super.initState();
    if (_auth.activeProfile == null) return;
    AppNav.goHome = _returnHome;
    AppNav.openProfile = _openProfile;
    if (!widget.instructor) AppNav.openStudentCourse = _openStudentCourse;
  }

  @override
  void dispose() {
    if (AppNav.goHome == _returnHome) AppNav.goHome = null;
    if (AppNav.openProfile == _openProfile) AppNav.openProfile = null;
    if (AppNav.openStudentCourse == _openStudentCourse) {
      AppNav.openStudentCourse = null;
    }
    super.dispose();
  }

  void _open(Widget screen) {
    _navigator.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _returnHome() =>
      _navigator.currentState!.popUntil((route) => route.isFirst);

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      _messenger.currentState?.showSnackBar(
        const SnackBar(content: Text('Could not log out. Try again.')),
      );
    }
  }

  void _openProfile() {
    _open(
      ProfileView(
        viewModel: _auth,
        onHome: _returnHome,
        onLogOut: _signOut,
        onSettings: _openSettings,
      ),
    );
  }

  void _openSettings() {
    _open(
      SettingsScreen(
        onChangePassword: () => _open(
          NewPasswordView(
            onSave: _auth.changePassword,
            onComplete: () => _navigator.currentState?.pop(),
          ),
        ),
      ),
    );
  }

  Future<void> _openStudentCourse(String courseCode, String courseName) async {
    await _navigator.currentState?.push<void>(
      MaterialPageRoute(
        builder: (_) => StudentCourseScreen(
          courseTitle: '$courseCode $courseName',
          instructorName: 'Instructor 1',
          studentCount: 24,
          questions: QuestionStore.forCourse(courseCode),
        ),
      ),
    );
  }

  void _openNewCourse() {
    _open(
      NewCourseView(
        viewModel: _instructor,
        onHome: _returnHome,
        onProfile: _openProfile,
      ),
    );
  }

  void _openCourse(InstructorCourse course) {
    _open(
      InstructorCourseView(
        viewModel: _instructor,
        joinCode: course.joinCode,
        onHome: _returnHome,
        onProfile: _openProfile,
        onNewQuestion: () => _open(
          NewQuestionView(
            viewModel: _instructor,
            joinCode: course.joinCode,
            onHome: _returnHome,
            onProfile: _openProfile,
          ),
        ),
        onAnswers: (question) => _open(
          InstructorAnswersScreen(
            questionCode: 'Q${question.number}',
            questionTitle: question.prompt,
            questionText: question.prompt,
            answers: const [],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget home;
    if (widget.instructor) {
      home = InstructorHomeView(
        auth: _auth,
        onHome: _returnHome,
        onProfile: _openProfile,
        onNewCourse: _openNewCourse,
        onOpenCourse: _openCourse,
      );
    } else if (_auth.activeProfile != null) {
      home = const StudentHomePage();
    } else {
      home = LoginView(
        viewModel: _auth,
        onForgotPassword: () => _open(ForgotPasswordView(viewModel: _auth)),
        onSignUp: () => _open(const SignUpPage()),
      );
    }

    return MaterialApp(
      navigatorKey: _navigator,
      scaffoldMessengerKey: _messenger,
      title: 'StudyTrack',
      debugShowCheckedModeBanner: false,
      theme: buildStudyTrackTheme(),
      home: home,
    );
  }
}
