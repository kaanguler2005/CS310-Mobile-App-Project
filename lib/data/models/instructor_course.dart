import 'document_fields.dart';

class InstructorCourse {
  const InstructorCourse({
    required this.joinCode,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.studentCount,
    required this.questionCount,
  });

  final String joinCode;
  final String ownerId;
  final String title;
  final String description;
  final int studentCount;
  final int questionCount;

  factory InstructorCourse.fromMap(
    String documentId,
    Map<String, Object?> map,
  ) {
    return InstructorCourse(
      joinCode: documentId,
      ownerId: textField(map['ownerId']),
      title: textField(map['title'], fallback: 'Untitled course'),
      description: textField(map['description']),
      studentCount: countField(map['studentCount']),
      questionCount: countField(map['questionCount']),
    );
  }

  Map<String, Object?> toMap() => {
    'ownerId': ownerId,
    'title': title,
    'description': description,
    'studentCount': studentCount,
    'questionCount': questionCount,
  };
}
