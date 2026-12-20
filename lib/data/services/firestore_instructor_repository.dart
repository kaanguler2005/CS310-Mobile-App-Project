import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/course_member.dart';
import '../models/instructor_course.dart';
import '../models/instructor_question.dart';
import '../repositories/instructor_repository.dart';

class FirestoreInstructorRepository implements InstructorRepository {
  FirestoreInstructorRepository(FirebaseFirestore database, this.ownerId)
    : _courses = database
          .collection('courses')
          .withConverter<InstructorCourse>(
            fromFirestore: (snapshot, _) => InstructorCourse.fromMap(
              snapshot.id,
              snapshot.data() ?? const {},
            ),
            toFirestore: (course, _) => course.toMap(),
          ),
      _database = database;

  final FirebaseFirestore _database;
  final String ownerId;
  final CollectionReference<InstructorCourse> _courses;

  CollectionReference<InstructorQuestion> _questions(String courseId) {
    return _courses
        .doc(courseId)
        .collection('questions')
        .withConverter<InstructorQuestion>(
          fromFirestore: (snapshot, _) => InstructorQuestion.fromMap(
            snapshot.id,
            snapshot.data() ?? const {},
          ),
          toFirestore: (question, _) => question.toMap(),
        );
  }

  CollectionReference<Map<String, dynamic>> _members(String courseId) {
    return _courses.doc(courseId).collection('members');
  }

  @override
  Stream<List<InstructorCourse>> watchCourses() {
    return _courses
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) => doc.data()).toList()
            ..sort(
              (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
            ),
        );
  }

  @override
  Stream<List<InstructorQuestion>> watchQuestions(String courseId) {
    return _questions(courseId).snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => doc.data()).toList()..sort((a, b) {
            final order = a.number.compareTo(b.number);
            return order == 0 ? a.id.compareTo(b.id) : order;
          }),
    );
  }

  @override
  Stream<List<CourseMember>> watchMembers(String courseId) {
    return _members(courseId).snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map((doc) => CourseMember.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) => a.displayName.compareTo(b.displayName)),
    );
  }

  @override
  Future<InstructorCourse> createCourse({
    required String title,
    required String description,
  }) async {
    if (title.trim().isEmpty) {
      throw const CourseDataException('Enter a course title.');
    }
    final document = _courses.doc();
    final course = InstructorCourse(
      joinCode: document.id,
      ownerId: ownerId,
      title: title.trim(),
      description: description.trim(),
      studentCount: 0,
      questionCount: 0,
    );
    // A transaction requires acknowledgement from Firestore before the UI
    // displays a join code. A failed write can be retried using the form.
    await _database.runTransaction((transaction) async {
      transaction.set(document, course);
    });
    return course;
  }

  @override
  Future<void> createQuestion(
    String courseId, {
    required String topic,
    required String prompt,
    required Set<String>? recipientIds,
  }) async {
    if (prompt.trim().isEmpty) {
      throw const CourseDataException('Enter a question.');
    }
    final recipients = recipientIds == null
        ? null
        : Set<String>.of(recipientIds);
    if (recipients != null && recipients.isEmpty) {
      throw const CourseDataException('Select at least one student.');
    }
    final courseReference = _courses.doc(courseId);
    final questionReference = _questions(courseId).doc();

    await _database.runTransaction((transaction) async {
      final course = (await transaction.get(courseReference)).data();
      if (course == null || course.ownerId != ownerId) {
        throw const CourseDataException('This course is unavailable.');
      }
      for (final uid in recipients ?? const <String>{}) {
        final member = await transaction.get(_members(courseId).doc(uid));
        if (!member.exists) {
          throw const CourseDataException(
            'A selected student is no longer in the course. Check the selection.',
          );
        }
      }
      final number = course.questionCount + 1;
      transaction.set(
        questionReference,
        InstructorQuestion(
          id: questionReference.id,
          topic: topic.trim(),
          prompt: prompt.trim(),
          number: number,
          allStudents: recipients == null,
          recipientIds: recipients ?? const [],
        ),
      );
      transaction.update(courseReference, {'questionCount': number});
    });
  }
}
