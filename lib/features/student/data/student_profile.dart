class SelectedCourse {
  String courseCode;
  String courseName;
  String status;
  SelectedCourse(this.courseCode, this.courseName, this.status);
}

class Profile {
  String? photoURL;
  String displayName = "Kaan";
  String role = "Student";
  List<SelectedCourse> selectedCourses = [
    SelectedCourse("CS310", "Mobile App Dev", "2 questions to answer"),
    SelectedCourse("MATH203", "Introduction to Probability", "nothing new"),
  ];
  int sessionsToday() {
    return 2;
  }
}