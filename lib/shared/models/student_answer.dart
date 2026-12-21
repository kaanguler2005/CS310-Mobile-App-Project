import '../../data/models/document_fields.dart';

class StudentAnswer {
  StudentAnswer({
    required this.studentName,
    required this.sentAt,
    required this.answerText,
    this.grade = '',
    this.comments = '',
  });

  final String studentName;
  final String sentAt;
  final String answerText;

  String grade;
  String comments;

  factory StudentAnswer.fromJson(Map<String, Object?> json) {
    return StudentAnswer(
      studentName: storedTextField(json['studentName'], fallback: 'Student'),
      sentAt: storedTextField(json['sentAt']),
      answerText: storedTextField(json['answerText']),
      grade: storedTextField(json['grade']),
      comments: storedTextField(json['comments']),
    );
  }

  Map<String, Object?> toJson() => {
    'studentName': studentName,
    'sentAt': sentAt,
    'answerText': answerText,
    'grade': grade,
    'comments': comments,
  };

  String statusLabel() {
    if (grade.isEmpty) {
      return 'Not graded';
    }
    return '$grade / 100';
  }
}
