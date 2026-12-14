import 'package:flutter/material.dart';

import 'models.dart';
import 'screens/homework_screen.dart';
import 'screens/notices_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/records_screen.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.load();
  runApp(SchoolApp(store: store));
}

class SchoolApp extends StatelessWidget {
  final AppStore store;
  const SchoolApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'School App',
        debugShowCheckedModeBanner: false,
        theme: classicTheme(),
        home: store.role == null ? RolePickerScreen(store: store) : HomeShell(store: store),
      ),
    );
  }
}

class RolePickerScreen extends StatelessWidget {
  final AppStore store;
  const RolePickerScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Center(child: Crest()),
            const SizedBox(height: 18),
            Text(
              'SCHOOL APP',
              textAlign: TextAlign.center,
              style: text.headlineMedium?.copyWith(
                color: navy,
                fontWeight: FontWeight.w700,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 10),
            const Center(child: SizedBox(width: 90, child: GoldRule(height: 2))),
            const SizedBox(height: 10),
            Text(
              'Knowledge  •  Discipline  •  Character',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(
                color: gold,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Please select your role',
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: ink),
            ),
            const SizedBox(height: 12),
            for (final r in Role.values)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: navy,
                      border: Border.all(color: gold, width: 1.5),
                    ),
                    child: Icon(r.icon, color: cream, size: 22),
                  ),
                  title: Text(
                    r.label,
                    style: text.titleMedium?.copyWith(color: navy, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(r.blurb),
                  trailing: const Icon(Icons.chevron_right, color: gold),
                  onTap: () => store.setRole(r),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final AppStore store;
  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final role = store.role ?? Role.student;
        final pages = [
          RecordsScreen(store: store),
          HomeworkScreen(store: store),
          NoticesScreen(store: store),
          QuizScreen(store: store),
        ];
        return Scaffold(
          appBar: AppBar(
            title: Text(role.label.toUpperCase()),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(3),
              child: GoldRule(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                tooltip: 'Switch role',
                onPressed: () => store.setRole(null),
              ),
            ],
          ),
          body: IndexedStack(index: tab, children: pages),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GoldRule(height: 2),
              NavigationBar(
                selectedIndex: tab,
                onDestinationSelected: (i) => setState(() => tab = i),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.fact_check_outlined), selectedIcon: Icon(Icons.fact_check), label: 'Records'),
                  NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Homework'),
                  NavigationDestination(icon: Icon(Icons.campaign_outlined), selectedIcon: Icon(Icons.campaign), label: 'Notices'),
                  NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: 'Quiz'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
