import 'package:flutter/material.dart';

const forest = Color(0xFF16794B);
const mint = Color(0xFFA6E3B9);
const amber = Color(0xFFE5A633);
const ink = Color(0xFF17271D);
const darkBackground = Color(0xFF101813);
const lightBackground = Color(0xFFF7F8F4);

ThemeData basketTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: forest, brightness: brightness).copyWith(
    primary: dark ? mint : forest,
    onPrimary: dark ? ink : Colors.white,
    surface: dark ? const Color(0xFF1B2820) : Colors.white,
    onSurface: dark ? const Color(0xFFE9F4EA) : ink,
    outline: dark ? const Color(0xFF43564A) : const Color(0xFFDCE4DC),
    outlineVariant: dark ? const Color(0xFF35463A) : const Color(0xFFE7EDE6),
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
  return base.copyWith(
    scaffoldBackgroundColor: dark ? darkBackground : lightBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? darkBackground : lightBackground,
      foregroundColor: scheme.onSurface,
      elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
    ),
    textTheme: base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.3),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
      titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.primary, width: 1.6)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(color: scheme.outline), textStyle: const TextStyle(fontWeight: FontWeight.w600),
    )),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? const Color(0xFF1B2820) : lightBackground,
      showDragHandle: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface, indicatorColor: dark ? const Color(0xFF294735) : const Color(0xFFDDF4E5),
      elevation: 0, height: 70,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
  );
}

extension UIContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get fonts => Theme.of(this).textTheme;
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get muted => dark ? const Color(0xFFA5B6A9) : const Color(0xFF647568);
  Color get softGreen => dark ? const Color(0xFF294735) : const Color(0xFFE2F2E6);
}
