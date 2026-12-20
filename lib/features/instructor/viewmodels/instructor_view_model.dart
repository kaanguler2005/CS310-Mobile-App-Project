import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/models/course_member.dart';
import '../../../data/models/instructor_course.dart';
import '../../../data/models/instructor_question.dart';
import '../../../data/repositories/instructor_repository.dart';

class InstructorViewModel extends ChangeNotifier {
  InstructorViewModel(this._repository) {
    _listenToCourses();
  }

  final InstructorRepository _repository;
  StreamSubscription<List<InstructorCourse>>? _subscription;
  List<InstructorCourse> _courses = const [];

  bool loading = true;
  String? error;

  List<InstructorCourse> get courses => _courses;

  InstructorCourse? courseFor(String id) {
    return _courses.where((course) => course.joinCode == id).firstOrNull;
  }

  void retry() {
    _subscription?.cancel();
    loading = true;
    error = null;
    _listenToCourses();
    notifyListeners();
  }

  void _listenToCourses() {
    _subscription = _repository.watchCourses().listen(
      (courses) {
        _courses = List.unmodifiable(courses);
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (Object failure) {
        loading = false;
        error = 'Courses could not be loaded.';
        notifyListeners();
      },
    );
  }

  Stream<List<InstructorQuestion>> watchQuestions(String courseId) =>
      _repository.watchQuestions(courseId);

  Stream<List<CourseMember>> watchMembers(String courseId) =>
      _repository.watchMembers(courseId);

  Future<InstructorCourse> createCourse(String title, String description) =>
      _repository.createCourse(title: title, description: description);

  Future<void> addQuestion(
    String courseId, {
    required String topic,
    required String prompt,
    required Set<String>? recipients,
  }) => _repository.createQuestion(
    courseId,
    topic: topic,
    prompt: prompt,
    recipientIds: recipients,
  );

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
