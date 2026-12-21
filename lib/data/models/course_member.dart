import 'document_fields.dart';

class CourseMember {
  const CourseMember({required this.uid, required this.displayName});

  final String uid;
  final String displayName;

  factory CourseMember.fromMap(String uid, Map<String, Object?> map) {
    return CourseMember(
      uid: uid,
      displayName: textField(map['displayName'], fallback: 'Student'),
    );
  }

  Map<String, Object?> toMap() => {'displayName': displayName};
}
