import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// All app data lives here and is saved on the phone (no internet needed).
class AppStore extends ChangeNotifier {
  Role? role;
  List<Student> students = [];
  List<Homework> homework = [];
  List<TimetableEntry> timetable = [];
  List<Notice> notices = [];
  List<QuizQuestion> questions = [];

  /// dateKey -> (studentId -> present)
  Map<String, Map<String, bool>> attendance = {};

  late SharedPreferences _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final r = _prefs.getString('role');
    if (r != null) {
      role = Role.values.where((e) => e.name == r).firstOrNull;
    }
    final raw = _prefs.getString('data');
    if (raw == null) {
      _seed();
      await _save();
      return;
    }
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      students = (m['students'] as List).map((e) => Student.fromJson(e as Map<String, dynamic>)).toList();
      homework = (m['homework'] as List).map((e) => Homework.fromJson(e as Map<String, dynamic>)).toList();
      timetable = (m['timetable'] as List).map((e) => TimetableEntry.fromJson(e as Map<String, dynamic>)).toList();
      notices = (m['notices'] as List).map((e) => Notice.fromJson(e as Map<String, dynamic>)).toList();
      questions = (m['questions'] as List).map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>)).toList();
      attendance = (m['attendance'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as Map<String, dynamic>).map((a, b) => MapEntry(a, b as bool))),
      );
    } catch (_) {
      // Corrupt data: start fresh with sample content.
      _seed();
      await _save();
    }
  }

  Future<void> _save() async {
    await _prefs.setString(
      'data',
      jsonEncode({
        'students': students.map((e) => e.toJson()).toList(),
        'homework': homework.map((e) => e.toJson()).toList(),
        'timetable': timetable.map((e) => e.toJson()).toList(),
        'notices': notices.map((e) => e.toJson()).toList(),
        'questions': questions.map((e) => e.toJson()).toList(),
        'attendance': attendance,
      }),
    );
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  void _seed() {
    students = [
      Student(id: newId(), name: 'Aarav Kumar', className: '8-A', rollNo: '1'),
      Student(id: newId(), name: 'Diya Singh', className: '8-A', rollNo: '2'),
      Student(id: newId(), name: 'Rohan Das', className: '8-A', rollNo: '3'),
    ];
    final now = DateTime.now();
    homework = [
      Homework(id: newId(), subject: 'Maths', title: 'Exercise 5.2, questions 1-10', due: now.add(const Duration(days: 2))),
      Homework(id: newId(), subject: 'Science', title: 'Draw and label the plant cell', due: now.add(const Duration(days: 4))),
    ];
    timetable = [
      TimetableEntry(id: newId(), day: 0, period: 1, subject: 'Maths', time: '9:00 - 9:45'),
      TimetableEntry(id: newId(), day: 0, period: 2, subject: 'English', time: '9:45 - 10:30'),
      TimetableEntry(id: newId(), day: 1, period: 1, subject: 'Science', time: '9:00 - 9:45'),
    ];
    notices = [
      Notice(id: newId(), title: 'Welcome!', body: 'Notices from the school will appear here.', date: now),
    ];
    questions = [
      QuizQuestion(id: newId(), question: 'What is 12 x 12?', options: ['124', '144', '154', '164'], answer: 1),
      QuizQuestion(id: newId(), question: 'Which planet is known as the Red Planet?', options: ['Venus', 'Jupiter', 'Mars', 'Saturn'], answer: 2),
      QuizQuestion(id: newId(), question: 'What is the capital of India?', options: ['Mumbai', 'New Delhi', 'Kolkata', 'Chennai'], answer: 1),
    ];
    attendance = {};
  }

  // ---- Role ----
  void setRole(Role? r) {
    role = r;
    if (r == null) {
      _prefs.remove('role');
    } else {
      _prefs.setString('role', r.name);
    }
    notifyListeners();
  }

  // ---- Students ----
  void addStudent(String name, String className, String rollNo) {
    students.add(Student(id: newId(), name: name, className: className, rollNo: rollNo));
    _changed();
  }

  void removeStudent(String id) {
    students.removeWhere((s) => s.id == id);
    for (final day in attendance.values) {
      day.remove(id);
    }
    _changed();
  }

  // ---- Attendance ----
  bool isPresent(String key, String studentId) => attendance[key]?[studentId] ?? false;

  bool hasRecord(String key) => attendance[key]?.isNotEmpty ?? false;

  void setAttendance(String key, String studentId, bool present) {
    attendance.putIfAbsent(key, () => {})[studentId] = present;
    _changed();
  }

  void markAll(String key, bool present) {
    final day = attendance.putIfAbsent(key, () => {});
    for (final s in students) {
      day[s.id] = present;
    }
    _changed();
  }

  /// Percentage over days where attendance was taken for this student. Null if no data.
  double? attendancePercent(String studentId) {
    var total = 0;
    var present = 0;
    for (final day in attendance.values) {
      if (day.containsKey(studentId)) {
        total++;
        if (day[studentId] == true) present++;
      }
    }
    return total == 0 ? null : present * 100 / total;
  }

  // ---- Homework ----
  void addHomework(String subject, String title, DateTime due) {
    homework.add(Homework(id: newId(), subject: subject, title: title, due: due));
    _changed();
  }

  void toggleHomework(String id) {
    final h = homework.firstWhere((e) => e.id == id);
    h.done = !h.done;
    _changed();
  }

  void removeHomework(String id) {
    homework.removeWhere((e) => e.id == id);
    _changed();
  }

  // ---- Timetable ----
  void addTimetable(int day, int period, String subject, String time) {
    timetable.add(TimetableEntry(id: newId(), day: day, period: period, subject: subject, time: time));
    _changed();
  }

  void removeTimetable(String id) {
    timetable.removeWhere((e) => e.id == id);
    _changed();
  }

  // ---- Notices ----
  void addNotice(String title, String body) {
    notices.insert(0, Notice(id: newId(), title: title, body: body, date: DateTime.now()));
    _changed();
  }

  void removeNotice(String id) {
    notices.removeWhere((e) => e.id == id);
    _changed();
  }

  // ---- Quiz ----
  void addQuestion(String question, List<String> options, int answer) {
    questions.add(QuizQuestion(id: newId(), question: question, options: options, answer: answer));
    _changed();
  }

  void removeQuestion(String id) {
    questions.removeWhere((e) => e.id == id);
    _changed();
  }
}
