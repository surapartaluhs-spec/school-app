# School App (Flutter, Android)

An offline school companion app. All data is stored on the phone, so no internet or server is needed.

## Features

| Tab | What it does |
|-----|--------------|
| Records | Student list (add/remove) and daily attendance with per-student attendance % |
| Homework | Homework list with due dates, students can tick them done; weekly timetable |
| Notices | School announcements for parents and students |
| Quiz | Multiple-choice quiz with score; staff can add or delete questions |

Roles (chosen on first launch, switch with the arrows icon in the top bar):

- School Admin and Teacher: can add, edit and delete everything, and take attendance.
- Parent: read-only view of attendance, homework, timetable and notices.
- Student: read-only, can tick homework done and take quizzes.

There is no login yet. The role picker only changes what the screens allow. See "Next steps".

## Build it

1. Install Flutter: https://docs.flutter.dev/get-started/install (include Android Studio / Android SDK).
2. Create the Android scaffolding, then copy this project's files over it:

   ```bash
   flutter create --org com.example --project-name school_app school_app_build
   cp -r school_app/lib/* school_app_build/lib/
   cp school_app/pubspec.yaml school_app_build/pubspec.yaml
   cd school_app_build
   flutter pub get
   ```

3. Run on a connected phone or emulator: `flutter run`
4. Build an installable APK: `flutter build apk --release`
   The file is at `build/app/outputs/flutter-apk/app-release.apk`.

## Next steps (if you want them)

- Real login with PINs or Firebase so each parent only sees their own child.
- Cloud sync so teacher updates reach parents' phones.
- Push notifications for notices and homework.
- Fee tracking and exam results.
