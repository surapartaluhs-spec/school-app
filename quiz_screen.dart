import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class QuizScreen extends StatefulWidget {
  final AppStore store;
  const QuizScreen({super.key, required this.store});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int score = 0;
  int? picked;
  bool finished = false;

  void _restart() => setState(() {
        index = 0;
        score = 0;
        picked = null;
        finished = false;
      });

  Future<void> _addQuestion() async {
    final v = await promptFields(
      context,
      'Add question',
      ['Question', 'Option 1', 'Option 2', 'Option 3', 'Option 4', 'Correct option (1-4)'],
      keyboards: {5: TextInputType.number},
    );
    if (v == null || !mounted) return;
    final answer = int.tryParse(v[5]);
    final options = v.sublist(1, 5);
    if (answer == null || answer < 1 || answer > 4 || options.any((o) => o.isEmpty)) {
      showSnack(context, 'Fill all 4 options and a correct option between 1 and 4.');
      return;
    }
    widget.store.addQuestion(v[0], options, answer - 1);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final staff = store.role?.isStaff ?? false;
    final qs = store.questions;
    final scheme = Theme.of(context).colorScheme;

    Widget body;
    if (qs.isEmpty) {
      body = const EmptyState(icon: Icons.quiz, message: 'No quiz questions yet.');
    } else if (finished || index >= qs.length) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 72, color: scheme.primary),
            const SizedBox(height: 12),
            Text('You scored $score / ${qs.length}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.replay), label: const Text('Try again')),
          ],
        ),
      );
    } else {
      final q = qs[index];
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text('Question ${index + 1} of ${qs.length}', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (index + 1) / qs.length),
          const SizedBox(height: 20),
          Text(q.question, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                  backgroundColor: picked == null
                      ? null
                      : i == q.answer
                          ? Colors.green.withValues(alpha: 0.2)
                          : i == picked
                              ? Colors.red.withValues(alpha: 0.2)
                              : null,
                ),
                onPressed: picked != null
                    ? null
                    : () => setState(() {
                          picked = i;
                          if (i == q.answer) score++;
                        }),
                child: Text('${String.fromCharCode(65 + i)}.  ${q.options[i]}'),
              ),
            ),
          if (picked != null)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => setState(() {
                  picked = null;
                  if (index + 1 >= qs.length) {
                    finished = true;
                  } else {
                    index++;
                  }
                }),
                child: Text(index + 1 >= qs.length ? 'See result' : 'Next'),
              ),
            ),
          if (staff) ...[
            const Divider(height: 40),
            Text('Manage questions', style: Theme.of(context).textTheme.titleSmall),
            for (final item in qs)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(item.question, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (await confirmDialog(context, 'Delete this question?')) {
                      store.removeQuestion(item.id);
                      _restart();
                    }
                  },
                ),
              ),
          ],
        ],
      );
    }

    return Scaffold(
      floatingActionButton: staff
          ? FloatingActionButton.extended(
              onPressed: _addQuestion,
              icon: const Icon(Icons.add),
              label: const Text('Add question'),
            )
          : null,
      body: body,
    );
  }
}
