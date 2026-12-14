import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class HomeworkScreen extends StatelessWidget {
  final AppStore store;
  const HomeworkScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Homework'), Tab(text: 'Timetable')]),
          Expanded(
            child: TabBarView(
              children: [
                _HomeworkTab(store: store),
                _TimetableTab(store: store),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeworkTab extends StatelessWidget {
  final AppStore store;
  const _HomeworkTab({required this.store});

  Future<void> _add(BuildContext context) async {
    final v = await promptFields(context, 'Add homework', ['Subject', 'Task / description']);
    if (v == null || !context.mounted) return;
    final due = await showDatePicker(
      context: context,
      helpText: 'Due date',
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (due != null) store.addHomework(v[0], v[1].isEmpty ? v[0] : v[1], due);
  }

  @override
  Widget build(BuildContext context) {
    final staff = store.role?.isStaff ?? false;
    final canTick = store.role == Role.student;
    final items = [...store.homework]..sort((a, b) => a.due.compareTo(b.due));
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);

    return Scaffold(
      floatingActionButton: staff
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add),
              label: const Text('Add homework'),
            )
          : null,
      body: items.isEmpty
          ? const EmptyState(icon: Icons.menu_book, message: 'No homework. Enjoy!')
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final h = items[i];
                final overdue = !h.done && h.due.isBefore(startOfToday);
                return ListTile(
                  leading: canTick
                      ? Checkbox(value: h.done, onChanged: (_) => store.toggleHomework(h.id))
                      : Icon(h.done ? Icons.check_circle : Icons.assignment_outlined),
                  title: Text(
                    h.subject,
                    style: TextStyle(decoration: h.done ? TextDecoration.lineThrough : null),
                  ),
                  subtitle: Text(
                    '${h.title}\nDue ${prettyDate(h.due)}${overdue ? '  •  Overdue' : ''}',
                    style: TextStyle(color: overdue ? Theme.of(context).colorScheme.error : null),
                  ),
                  isThreeLine: true,
                  trailing: staff
                      ? IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            if (await confirmDialog(context, 'Delete this homework?')) {
                              store.removeHomework(h.id);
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

class _TimetableTab extends StatelessWidget {
  final AppStore store;
  const _TimetableTab({required this.store});

  Future<void> _add(BuildContext context) async {
    var day = 0;
    final period = TextEditingController();
    final subject = TextEditingController();
    final time = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add period'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: day,
                  decoration: const InputDecoration(labelText: 'Day', border: OutlineInputBorder()),
                  items: [
                    for (var i = 0; i < weekDays.length; i++) DropdownMenuItem(value: i, child: Text(weekDays[i])),
                  ],
                  onChanged: (v) => setLocal(() => day = v ?? 0),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: period,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Period number', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subject,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Subject', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: time,
                  decoration: const InputDecoration(labelText: 'Time (e.g. 9:00 - 9:45)', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (subject.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      store.addTimetable(day, int.tryParse(period.text.trim()) ?? 1, subject.text.trim(), time.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final staff = store.role?.isStaff ?? false;
    final days = <int>[
      for (var d = 0; d < weekDays.length; d++)
        if (store.timetable.any((e) => e.day == d)) d,
    ];

    return Scaffold(
      floatingActionButton: staff
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add),
              label: const Text('Add period'),
            )
          : null,
      body: days.isEmpty
          ? const EmptyState(icon: Icons.schedule, message: 'Timetable is empty.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              children: [
                for (final d in days)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                            child: Text(weekDays[d], style: Theme.of(context).textTheme.titleMedium),
                          ),
                          for (final e in (store.timetable.where((e) => e.day == d).toList()
                            ..sort((a, b) => a.period.compareTo(b.period))))
                            ListTile(
                              dense: true,
                              leading: CircleAvatar(radius: 14, child: Text('${e.period}')),
                              title: Text(e.subject),
                              subtitle: e.time.isEmpty ? null : Text(e.time),
                              trailing: staff
                                  ? IconButton(
                                      icon: const Icon(Icons.close),
                                      onPressed: () => store.removeTimetable(e.id),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
