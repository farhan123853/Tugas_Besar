import 'package:flutter/material.dart';
import 'data/preferensi.dart';
import 'tampilan/main_shell_page.dart';

void main() {
  runApp(const SilogApp());
}

class SilogApp extends StatefulWidget {
  const SilogApp({super.key});

  @override
  State<SilogApp> createState() => _SilogAppState();
}

class _SilogAppState extends State<SilogApp> {
  final _pref = Preferensi();
  bool _modeGelap = false;

  @override
  void initState() {
    super.initState();
    _muatTema();
  }

  Future<void> _muatTema() async {
    final aktif = await _pref.modeGelap();
    if (!mounted) return;
    setState(() => _modeGelap = aktif);
  }

  Future<void> _ubahModeGelap(bool aktif) async {
    await _pref.setModeGelap(aktif);
    if (!mounted) return;
    setState(() => _modeGelap = aktif);
  }

  ThemeData _temaTerang() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1D4ED8),
      brightness: Brightness.light,
      primary: const Color(0xFF1D4ED8),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFEFF6FF),
      onPrimaryContainer: const Color(0xFF1E3A8A),
      surface: Colors.white,
      onSurface: const Color(0xFF0F172A),
      onSurfaceVariant: const Color(0xFF475569),
      outline: const Color(0xFFCBD5E1),
      outlineVariant: const Color(0xFFE2E8F0),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDBEAFE),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: terpilih ? FontWeight.w700 : FontWeight.w500,
            color: terpilih
                ? const Color(0xFF1D4ED8)
                : const Color(0xFF475569),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return IconThemeData(
            color: terpilih
                ? const Color(0xFF1D4ED8)
                : const Color(0xFF475569),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
        ),
      ),
    );
  }

  ThemeData _temaGelap() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF60A5FA),
      brightness: Brightness.dark,
      primary: const Color(0xFF60A5FA),
      onPrimary: const Color(0xFF0B1120),
      primaryContainer: const Color(0xFF172554),
      onPrimaryContainer: const Color(0xFFBFDBFE),
      surface: const Color(0xFF111827),
      onSurface: const Color(0xFFF8FAFC),
      onSurfaceVariant: const Color(0xFF94A3B8),
      outline: const Color(0xFF334155),
      outlineVariant: const Color(0xFF1F2937),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0B1120),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Color(0xFF111827),
        foregroundColor: Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFFF8FAFC),
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF111827),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF1F2937)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF111827),
        indicatorColor: const Color(0xFF1E3A8A),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: terpilih ? FontWeight.w700 : FontWeight.w500,
            color: terpilih
                ? const Color(0xFF60A5FA)
                : const Color(0xFF94A3B8),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return IconThemeData(
            color: terpilih
                ? const Color(0xFF60A5FA)
                : const Color(0xFF94A3B8),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F172A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF60A5FA), width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiLog',
      debugShowCheckedModeBanner: false,
      themeMode: _modeGelap ? ThemeMode.dark : ThemeMode.light,
      theme: _temaTerang(),
      darkTheme: _temaGelap(),
      home: MainShellPage(
        modeGelap: _modeGelap,
        onUbahModeGelap: _ubahModeGelap,
      ),
    );
  }
}
