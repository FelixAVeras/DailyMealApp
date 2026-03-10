import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializar locale español para fechas
  await initializeDateFormatting('es', null);
  runApp(const DailyMealApp());
}

class DailyMealApp extends StatelessWidget {
  const DailyMealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DailyMeal',
      debugShowCheckedModeBanner: false,

      // ── Localización en español ─────────────────────────────────────
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // ── Tema global ─────────────────────────────────────────────────
      theme: ThemeData(
        useMaterial3            : true,
        scaffoldBackgroundColor : AppColors.background,
        textTheme               : GoogleFonts.ralewayTextTheme(),
        colorScheme             : ColorScheme.fromSeed(
          seedColor  : AppColors.moss,
          primary    : AppColors.moss,
          secondary  : AppColors.brown,
          background : AppColors.background,
          surface    : Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          elevation              : 0,
          scrolledUnderElevation : 2,
          centerTitle            : true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled        : true,
          fillColor     : Colors.white,
          border        : OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        cardTheme: CardThemeData(
          elevation    : 1,
          color        : Colors.white,
          shape        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape   : RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
      ),

      home: const HomePage(),
      // home: const LoginPage(), // Descomentar cuando tengas auth
    );
  }
}