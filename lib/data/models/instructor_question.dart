import 'document_fields.dart';

class InstructorQuestion {
  InstructorQuestion({
    required this.id,
    required this.topic,
    required this.prompt,
    required this.number,
    required this.allStudents,
    Iterable<String> recipientIds = const [],
  }) : recipientIds = Set.unmodifiable(
         allStudents ? const <String>[] : recipientIds,
       );

  final String id;
  final String topic;
  final String prompt;
  final int number;
  final bool allStudents;
  final Set<String> recipientIds;

  factory InstructorQuestion.fromMap(
    String documentId,
    Map<String, Object?> map,
  ) {
    final recipients = map['recipientIds'];
    return InstructorQuestion(
      id: documentId,
      topic: textField(map['topic']),
      prompt: textField(map['prompt'], fallback: 'Untitled question'),
      number: countField(map['number']),
      allStudents: map['allStudents'] == true,
      recipientIds: recipients is List
          ? recipients.whereType<String>().where((id) => id.trim().isNotEmpty)
          : const [],
    );
  }

  Map<String, Object?> toMap() => {
    'topic': topic,
    'prompt': prompt,
    'number': number,
    'allStudents': allStudents,
    'recipientIds': recipientIds.toList()..sort(),
  };

  String get audienceLabel => switch ((allStudents, recipientIds.length)) {
    (true, _) => 'all students',
    (false, 1) => '1 student',
    (false, final count) => '$count students',
  };
}
