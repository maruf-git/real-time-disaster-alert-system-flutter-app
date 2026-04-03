import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'providers/app_provider.dart';
import 'screens/main_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppProvider())],
      child: const DisasterAlertApp(),
    ),
  );
}

class DisasterAlertApp extends StatelessWidget {
  const DisasterAlertApp({super.key});

  // ─── Light Theme ───────────────────────────────────────────────
  static ThemeData lightTheme(TextTheme base) => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF4F46E5),
      secondary: Color(0xFF059669),
      tertiary: Color(0xFFD97706),
      error: Color(0xFFDC2626),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1E293B),
      surfaceContainerHighest: Color(0xFFE2E8F0),
    ),
    scaffoldBackgroundColor: const Color(0xFFF1F5F9),
    textTheme: base.copyWith(
      displayLarge: GoogleFonts.outfit(
        fontWeight: FontWeight.w900,
        color: const Color(0xFF0F172A),
      ),
      displayMedium: GoogleFonts.outfit(
        fontWeight: FontWeight.bold,
        color: const Color(0xFF0F172A),
      ),
      titleLarge: GoogleFonts.outfit(
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F172A),
      ),
      titleMedium: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        color: const Color(0xFF334155),
      ),
      bodyLarge: GoogleFonts.inter(color: const Color(0xFF334155)),
      bodyMedium: GoogleFonts.inter(color: const Color(0xFF64748B)),
      bodySmall: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFFF1F5F9),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      titleTextStyle: GoogleFonts.outfit(
        color: const Color(0xFF0F172A),
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFE2E8F0), space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFE2E8F0),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      prefixIconColor: const Color(0xFF94A3B8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );

  // ─── Dark Theme ────────────────────────────────────────────────
  static ThemeData darkTheme(TextTheme base) => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF6366F1),
      secondary: Color(0xFF10B981),
      tertiary: Color(0xFFF59E0B),
      error: Color(0xFFEF4444),
      surface: Color(0xFF1A1F2E),
      onSurface: Color(0xFFE2E8F0),
      surfaceContainerHighest: Color(0xFF1E2535),
    ),
    scaffoldBackgroundColor: const Color(0xFF0F1117),
    textTheme: base.copyWith(
      displayLarge: GoogleFonts.outfit(
        fontWeight: FontWeight.w900,
        color: const Color(0xFFE2E8F0),
      ),
      displayMedium: GoogleFonts.outfit(
        fontWeight: FontWeight.bold,
        color: const Color(0xFFE2E8F0),
      ),
      titleLarge: GoogleFonts.outfit(
        fontWeight: FontWeight.w700,
        color: const Color(0xFFE2E8F0),
      ),
      titleMedium: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        color: const Color(0xFFCBD5E1),
      ),
      bodyLarge: GoogleFonts.inter(color: const Color(0xFFCBD5E1)),
      bodyMedium: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
      bodySmall: GoogleFonts.inter(color: const Color(0xFF64748B)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: Color(0xFFE2E8F0)),
      titleTextStyle: GoogleFonts.outfit(
        color: const Color(0xFFE2E8F0),
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1A1F2E),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFF1E2535), space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E2535),
      hintStyle: const TextStyle(color: Color(0xFF4B5563)),
      prefixIconColor: const Color(0xFF6B7280),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.interTextTheme();

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        // Keep status bar icons correct for the current theme
        final isDark = provider.isDarkMode;
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
          ),
        );

        return MaterialApp(
          title: '11th Hour Alert',
          debugShowCheckedModeBanner: false,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          theme: lightTheme(baseTextTheme),
          darkTheme: darkTheme(baseTextTheme),
          home: const MainScreen(),
        );
      },
    );
  }
}
