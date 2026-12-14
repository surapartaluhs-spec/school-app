import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class NoticesScreen extends StatelessWidget {
  final AppStore store;
  const NoticesScreen({super.key, required this.store});

  Future<void> _add(BuildContext context) async {
    final v = await promptFields(context, 'New notice', ['Title', 'Message']);
    if (v != null) store.addNotice(v[0], v[1]);
  }

  @override
  Widget build(BuildContext context) {
    final staff = store.role?.isStaff ?? false;
    return Scaffold(
      floatingActionButton: staff
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.campaign),
              label: const Text('Post notice'),
            )
          : null,
      body: store.notices.isEmpty
          ? const EmptyState(icon: Icons.campaign, message: 'No notices right now.')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              itemCount: store.notices.length,
              itemBuilder: (context, i) {
                final n = store.notices[i];
                return Card(
                  child: ListTile(
                    title: Text(n.title),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (n.body.isNotEmpty) Text(n.body),
                          const SizedBox(height: 6),
                          Text(prettyDate(n.date), style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    isThreeLine: true,
                    trailing: staff
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (await confirmDialog(context, 'Delete this notice?')) {
                                store.removeNotice(n.id);
                              }
                            },
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }
}
