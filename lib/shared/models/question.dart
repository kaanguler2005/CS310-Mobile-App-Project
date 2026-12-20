import '../../data/models/document_fields.dart';

class Question {
  Question({
    required this.code,
    required this.title,
    required this.topic,
    required this.text,
    required this.status,
    this.myAnswer = '',
    this.grade = '',
    this.comments = '',
    this.gradedBy = '',
  });

  final String code;
  final String title;
  final String topic;
  final String text;

  String status;
  String myAnswer;

  String grade;
  String comments;
  String gradedBy;

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      code: storedTextField(json['code']),
      title: storedTextField(json['title'], fallback: 'Untitled question'),
      topic: storedTextField(json['topic']),
      text: storedTextField(json['text']),
      status: storedTextField(json['status'], fallback: 'To do'),
      myAnswer: storedTextField(json['myAnswer']),
      grade: storedTextField(json['grade']),
      comments: storedTextField(json['comments']),
      gradedBy: storedTextField(json['gradedBy']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'title': title,
      'topic': topic,
      'text': text,
      'status': status,
      'myAnswer': myAnswer,
      'grade': grade,
      'comments': comments,
      'gradedBy': gradedBy,
    };
  }
}
