import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class RecordsScreen extends StatelessWidget {
  final AppStore store;
  const RecordsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Students'), Tab(text: 'Attendance')]),
          Expanded(
            child: TabBarView(
              children: [
                _StudentsTab(store: store),
                _AttendanceTab(store: store),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentsTab extends StatelessWidget {
  final AppStore store;
  const _StudentsTab({required this.store});

  Future<void> _add(BuildContext context) async {
    final v = await promptFields(context, 'Add student', ['Name', 'Class (e.g. 8-A)', 'Roll number']);
    if (v != null) store.addStudent(v[0], v[1], v[2]);
  }

  @override
  Widget build(BuildContext context) {
    final staff = store.role?.isStaff ?? false;
    return Scaffold(
      floatingActionButton: staff
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.person_add),
              label: const Text('Add student'),
            )
          : null,
      body: store.students.isEmpty
          ? const EmptyState(icon: Icons.groups, message: 'No students yet.')
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: store.students.length,
              itemBuilder: (context, i) {
                final s = store.students[i];
                final pct = store.attendancePercent(s.id);
                return ListTile(
                  leading: CircleAvatar(child: Text(s.name.isEmpty ? '?' : s.name[0].toUpperCase())),
                  title: Text(s.name),
                  subtitle: Text('Class ${s.className}  •  Roll ${s.rollNo}'
                      '${pct == null ? '' : '  •  ${pct.toStringAsFixed(0)}% attendance'}'),
                  trailing: staff
                      ? IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            if (await confirmDialog(context, 'Remove ${s.name}?')) {
                              store.removeStudent(s.id);
                            }
                          },
                        )
                      : null,
                );
              },
            ),
    );
  }
}

class _AttendanceTab extends StatefulWidget {
  final AppStore store;
  const _AttendanceTab({required this.store});

  @override
  State<_AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<_AttendanceTab> {
  DateTime date = DateTime.now();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final staff = store.role?.isStaff ?? false;
    final key = dateKey(date);
    final presentCount = store.students.where((s) => store.isPresent(key, s.id)).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(prettyDate(date)),
              ),
              const Spacer(),
              Text(
                store.hasRecord(key) ? '$presentCount / ${store.students.length} present' : 'Not taken',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
        if (staff && store.students.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                TextButton(onPressed: () => store.markAll(key, true), child: const Text('Mark all present')),
                TextButton(onPressed: () => store.markAll(key, false), child: const Text('Mark all absent')),
              ],
            ),
          ),
        Expanded(
          child: store.students.isEmpty
              ? const EmptyState(icon: Icons.fact_check, message: 'Add students first to take attendance.')
              : ListView.builder(
                  itemCount: store.students.length,
                  itemBuilder: (context, i) {
                    final s = store.students[i];
                    return CheckboxListTile(
                      value: store.isPresent(key, s.id),
                      onChanged: staff ? (v) => store.setAttendance(key, s.id, v ?? false) : null,
                      title: Text(s.name),
                      subtitle: Text('Roll ${s.rollNo}  •  Class ${s.className}'),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
