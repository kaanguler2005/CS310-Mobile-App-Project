# StudyTrack

CS310 Mobile Application Development, Group 5

StudyTrack is a Flutter app for students and instructors. Students can join courses, answer the questions their instructor gives, see their grades and feedback, and use a study timer and flashcards. Instructors can create courses and questions, read the answers and grade them.

## Team

| Name | Student ID |
|---|---|
| Kaan Güler | 33887 |
| Dilara Uzuner | 31319 |
| Şamil Janok Doğan | 35837 |

## Step 2.2 Contributions

- **Dilara Uzuner:** login, forgot password, new password, profile, instructor home, instructor course, new course and new question screens; theme files (colors, spacing, styles) and the main navigation setup.
- **Kaan Güler:** sign up, student home, join a course, study timer, flashcards and new flashcard screens.
- **Şamil Janok Doğan:** settings, student course, answer a question, feedback, instructor answers and give a grade screens; shared widgets (course card, app bar, section title, confirm dialog); connecting all screens together and flashcard delete.

## How to Run

Flutter version: 3.50.1 (stable channel), Dart 3.14.0

```
git clone https://github.com/kaanguler2005/CS310-Mobile-App-Project.git
cd CS310-Mobile-App-Project
flutter pub get
flutter run
```

## Step 3 Firebase setup

1. Enable **Email/Password** authentication and create the default Cloud Firestore
   database in the shared Firebase project.
2. Run `flutterfire configure` from the repository root and select the target
   platforms. This generates `lib/firebase_options.dart` in place of the starter
   file and adds the platform configuration for the selected apps.
3. Deploy the repository rules using
   `firebase deploy --only firestore:rules --project <project-id>`.
   If the team has deployed additional rules, merge them before deployment.
4. Add the test instructor in Firebase Authentication. In Firestore create
   `users/{uid}` using the Auth UID as the document ID and set the string field
   `role` to `instructor`. The string fields `displayName` and `photoUrl` are
   optional. Provision test students in Firebase Authentication, with role
   `student` or no role document. Put grading account credentials in the
   submission PDF.
5. Run `flutter pub get` and `flutter run`. A fresh instructor sees an empty
   course list. Create a course, open it and save a question. Reopen the app
   and confirm both records are still available.

### Firestore paths

| Path | Data |
| --- | --- |
| `users/{uid}` | User role, display name and photo URL. Email comes from Firebase Auth. |
| `courses/{joinCode}` | Instructor UID in `ownerId`, title, description and student/question counts. The case-sensitive join code is the document ID. |
| `courses/{joinCode}/members/{uid}` | Student UID as document ID and the roster display name. |
| `courses/{joinCode}/questions/{id}` | Topic, prompt, question number, audience flag and selected student UIDs. |

The instructor course and question lists update from Firestore snapshots.
Course creation and question creation persist to Firestore. A question and
its count update are written in one transaction. To verify selected recipients
before student enrollment is integrated, seed a member document in Firebase
Console and set the course's `studentCount` accordingly.

The team's Sign Up screen and student course/answer flows retain their Step 2
implementation. The instructor Answers route opens an empty list for a
Firestore question until the answers repository is connected. Firebase handles
forgot-password email links. In Settings, a signed-in user can open the
Change Password screen.

### Local Firebase demo on Android

The Android Studio emulator runs the Flutter app. Firebase Emulator Suite runs
Auth and Firestore locally on the Mac. This path works before the team shares
its cloud Firebase project. Use a test-only account.

1. Ensure `firebase --version` and `java -version` work. Install the JDK version
   required by your Firebase CLI's Firestore emulator if it reports a mismatch.
2. From the project root, start the local Firebase emulators in Terminal 1.

   ```sh
   firebase emulators:start --only auth,firestore --project demo-studytrack
   ```

3. Open `http://localhost:4000`. In Authentication, add a test email/password
   user and copy its UID. In Firestore, add a document to the `users`
   collection with that UID as the document ID and `role` set to the
   string `instructor`. Optionally add a `displayName` string.
4. Start the Android Studio emulator. In Terminal 2, run:

   ```sh
   flutter pub get
   flutter run --dart-define=USE_FIREBASE_EMULATORS=true
   ```

5. Sign in with the local test account, create a course and add a question.
   In the Emulator Suite UI, open the `courses` collection and the course's
   `questions` subcollection to verify the stored records. Records remain
   available after restarting the Flutter app while the backend is running.
   To retain records across Firebase emulator restarts, add
   `--import=.firebase-emulator-data --export-on-exit=.firebase-emulator-data`
   on subsequent runs after first creating the export with `--export-on-exit`.

The live Firebase setup uses the shared project and runs with plain
`flutter run`. A local Emulator Suite capture should be labeled as such.
