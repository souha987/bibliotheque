import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'screens/welcome_screen.dart';
import 'widgets/biblio_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de la localisation française pour les dates
  try {
    await initializeDateFormatting('fr_FR', null);
  } catch (_) {}

  // Initialisation SQLite sur PC (Windows)
  if (Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Configuration de la barre de statut système
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const BibliothequeApp());
}

class BibliothequeApp extends StatelessWidget {
  const BibliothequeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.playfairDisplayTextTheme();
    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(fontWeight: FontWeight.w900, color: Colors.black),
      displayMedium: baseTextTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      displaySmall: baseTextTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      titleLarge: baseTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      titleMedium: baseTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      titleSmall: baseTextTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Colors.black),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
      bodySmall: baseTextTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
      labelLarge: baseTextTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
      labelMedium: baseTextTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
      labelSmall: baseTextTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
    ).apply(
      bodyColor: Colors.black,
      displayColor: Colors.black,
    );

    return MaterialApp(
      title: 'Bibliothèque Manager',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: false,
      ),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: BiblioTheme.background,
        textTheme: textTheme,
        colorScheme: ColorScheme.fromSeed(
          seedColor: BiblioTheme.primary,
          primary: BiblioTheme.primary,
          secondary: BiblioTheme.secondary,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: BiblioTheme.textDark,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: BiblioTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          iconTheme: IconThemeData(color: BiblioTheme.textDark, size: 20),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: BiblioTheme.border, width: 1),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: BiblioTheme.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              letterSpacing: 0.1,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: BiblioTheme.textDark,
            side: const BorderSide(color: BiblioTheme.border, width: 1.2),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13.5, fontWeight: FontWeight.w600),
          labelStyle: const TextStyle(color: BiblioTheme.textDark, fontSize: 13.5, fontWeight: FontWeight.w700),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: BiblioTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: BiblioTheme.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: BiblioTheme.primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEF4444)),
          ),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
