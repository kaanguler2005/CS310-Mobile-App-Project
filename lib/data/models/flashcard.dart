import 'document_fields.dart';

class Flashcard {
  Flashcard(this.question, this.answer);

  String question;
  String answer;

  factory Flashcard.fromJson(Map<String, Object?> json) => Flashcard(
    storedTextField(json['question']),
    storedTextField(json['answer']),
  );

  Map<String, Object?> toJson() => {'question': question, 'answer': answer};
}
