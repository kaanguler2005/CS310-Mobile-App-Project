import 'document_fields.dart';

enum StudyRole {
  student('Student'),
  instructor('Instructor');

  const StudyRole(this.label);
  final String label;
}

class StudyProfile {
  const StudyProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.role,
    this.photoUrl = '',
  });

  final String uid;
  final String displayName;
  final String email;
  final StudyRole role;
  final String photoUrl;

  factory StudyProfile.fromMap(String uid, Map<String, Object?> map) {
    return StudyProfile(
      uid: uid,
      displayName: textField(map['displayName'], fallback: 'StudyTrack user'),
      email: textField(map['email']),
      role: map['role'] == 'instructor'
          ? StudyRole.instructor
          : StudyRole.student,
      photoUrl: textField(map['photoUrl']),
    );
  }

  Map<String, Object?> toMap() => {
    'displayName': displayName,
    'email': email,
    'role': role.name,
    'photoUrl': photoUrl,
  };
}
