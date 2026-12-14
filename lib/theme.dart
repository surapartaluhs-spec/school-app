import 'package:flutter/material.dart';

/// Classic school palette: deep navy, antique gold, warm cream paper.
const navy = Color(0xFF1B2A4A);
const gold = Color(0xFFB8913A);
const cream = Color(0xFFFAF6EC);
const ink = Color(0xFF2B2B2B);

ThemeData classicTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: navy,
    brightness: Brightness.light,
  ).copyWith(
    primary: navy,
    onPrimary: cream,
    secondary: gold,
    onSecondary: Colors.white,
    surface: cream,
    onSurface: ink,
    outline: gold,
  );

  const serif = 'serif';

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: serif,
    scaffoldBackgroundColor: cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: cream,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: serif,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: cream,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: gold, width: 0.8),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Color(0x33B8913A)),
    listTileTheme: const ListTileThemeData(
      iconColor: navy,
      textColor: ink,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: navy,
      unselectedLabelColor: Color(0xFF6B6B6B),
      indicatorColor: gold,
      dividerColor: Color(0x33B8913A),
      labelStyle: TextStyle(fontFamily: serif, fontWeight: FontWeight.w700, fontSize: 15),
      unselectedLabelStyle: TextStyle(fontFamily: serif, fontSize: 15),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: navy,
      indicatorColor: gold,
      height: 68,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: serif, fontSize: 12, color: cream, letterSpacing: 0.4),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? navy : cream,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: navy,
      foregroundColor: cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        side: BorderSide(color: gold, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: navy,
        foregroundColor: cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: navy,
        side: const BorderSide(color: gold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: navy),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: navy, width: 1.6),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: gold, width: 0.8),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? navy : null,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: gold,
      linearTrackColor: Color(0x33B8913A),
    ),
  );
}

/// Thin gold rule shown under app bars and headings.
class GoldRule extends StatelessWidget {
  final double height;
  const GoldRule({super.key, this.height = 3});

  @override
  Widget build(BuildContext context) => Container(height: height, color: gold);
}

/// Round crest-style badge for the welcome screen.
class Crest extends StatelessWidget {
  final IconData icon;
  final double size;
  const Crest({super.key, this.icon = Icons.school, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: navy,
        border: Border.all(color: gold, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Icon(icon, color: cream, size: size * 0.5),
    );
  }
}
