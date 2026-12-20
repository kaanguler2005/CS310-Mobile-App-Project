import '../models/course_member.dart';
import '../models/instructor_course.dart';
import '../models/instructor_question.dart';

abstract interface class InstructorRepository {
  Stream<List<InstructorCourse>> watchCourses();
  Stream<List<InstructorQuestion>> watchQuestions(String courseId);
  Stream<List<CourseMember>> watchMembers(String courseId);

  Future<InstructorCourse> createCourse({
    required String title,
    required String description,
  });

  Future<void> createQuestion(
    String courseId, {
    required String topic,
    required String prompt,
    required Set<String>? recipientIds,
  });
}

class CourseDataException implements Exception {
  const CourseDataException(this.message);

  final String message;
}
