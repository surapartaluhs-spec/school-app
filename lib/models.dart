import 'package:flutter/material.dart';

enum Role { admin, teacher, parent, student }

extension RoleX on Role {
  String get label => switch (this) {
        Role.admin => 'School Admin',
        Role.teacher => 'Teacher',
        Role.parent => 'Parent',
        Role.student => 'Student',
      };

  IconData get icon => switch (this) {
        Role.admin => Icons.admin_panel_settings,
        Role.teacher => Icons.co_present,
        Role.parent => Icons.family_restroom,
        Role.student => Icons.school,
      };

  String get blurb => switch (this) {
        Role.admin => 'Manage students, notices, timetable',
        Role.teacher => 'Take attendance, set homework, add quiz questions',
        Role.parent => 'See attendance, homework and notices',
        Role.student => 'Homework, timetable and quizzes',
      };

  /// Admins and teachers can add/edit/delete content.
  bool get isStaff => this == Role.admin || this == Role.teacher;
}

int _counter = 0;
String newId() => '${DateTime.now().microsecondsSinceEpoch}${_counter++}';

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String prettyDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

const weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

class Student {
  final String id;
  String name;
  String className;
  String rollNo;

  Student({required this.id, required this.name, required this.className, required this.rollNo});

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'className': className, 'rollNo': rollNo};

  factory Student.fromJson(Map<String, dynamic> j) => Student(
        id: j['id'] as String,
        name: j['name'] as String,
        className: j['className'] as String,
        rollNo: j['rollNo'] as String,
      );
}

class Homework {
  final String id;
  String subject;
  String title;
  DateTime due;
  bool done;

  Homework({required this.id, required this.subject, required this.title, required this.due, this.done = false});

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'title': title,
        'due': due.toIso8601String(),
        'done': done,
      };

  factory Homework.fromJson(Map<String, dynamic> j) => Homework(
        id: j['id'] as String,
        subject: j['subject'] as String,
        title: j['title'] as String,
        due: DateTime.parse(j['due'] as String),
        done: j['done'] as bool? ?? false,
      );
}

class TimetableEntry {
  final String id;
  int day; // 0 = Monday ... 5 = Saturday
  int period;
  String subject;
  String time;

  TimetableEntry({required this.id, required this.day, required this.period, required this.subject, required this.time});

  Map<String, dynamic> toJson() =>
      {'id': id, 'day': day, 'period': period, 'subject': subject, 'time': time};

  factory TimetableEntry.fromJson(Map<String, dynamic> j) => TimetableEntry(
        id: j['id'] as String,
        day: j['day'] as int,
        period: j['period'] as int,
        subject: j['subject'] as String,
        time: j['time'] as String,
      );
}

class Notice {
  final String id;
  String title;
  String body;
  DateTime date;

  Notice({required this.id, required this.title, required this.body, required this.date});

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'body': body, 'date': date.toIso8601String()};

  factory Notice.fromJson(Map<String, dynamic> j) => Notice(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        date: DateTime.parse(j['date'] as String),
      );
}

class QuizQuestion {
  final String id;
  String question;
  List<String> options;
  int answer;

  QuizQuestion({required this.id, required this.question, required this.options, required this.answer});

  Map<String, dynamic> toJson() =>
      {'id': id, 'question': question, 'options': options, 'answer': answer};

  factory QuizQuestion.fromJson(Map<String, dynamic> j) => QuizQuestion(
        id: j['id'] as String,
        question: j['question'] as String,
        options: (j['options'] as List).cast<String>(),
        answer: j['answer'] as int,
      );
}
