/// One flashcard. Plain Dart (no Firestore types) so it can be built from any
/// data source. Missing or null fields fall back to safe defaults.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.ownerId,
    required this.question,
    required this.answer,
    this.isShared = false,
    this.createdAt = 0,
  });

  final String id;
  final String ownerId;
  final String question;
  final String answer;
  final bool isShared;
  final int createdAt; // milliseconds since epoch

  factory Flashcard.fromMap(String id, Map<String, dynamic>? map) {
    final data = map ?? const <String, dynamic>{};
    return Flashcard(
      id: id,
      ownerId: (data['ownerId'] as String?) ?? '',
      question: (data['question'] as String?) ?? '',
      answer: (data['answer'] as String?) ?? '',
      isShared: (data['isShared'] as bool?) ?? false,
      createdAt: (data['createdAt'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'question': question,
    'answer': answer,
    'isShared': isShared,
    'createdAt': createdAt,
  };

  Flashcard copyWith({String? question, String? answer, bool? isShared}) {
    return Flashcard(
      id: id,
      ownerId: ownerId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isShared: isShared ?? this.isShared,
      createdAt: createdAt,
    );
  }
}
