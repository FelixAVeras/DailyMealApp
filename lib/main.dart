import 'package:dailymeal/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const DailyMealApp());
}

class DailyMealApp extends StatelessWidget {
  const DailyMealApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DailyMeal - Daily Meal Tracker & Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        textTheme: GoogleFonts.ralewayTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        appBarTheme: AppBarThemeData(
          elevation: 2,
          scrolledUnderElevation: 4
        )
      ),
      home: LoginPage()
    );
  }
}