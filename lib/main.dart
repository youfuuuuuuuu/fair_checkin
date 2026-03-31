import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const CareerFairApp());
}

class CareerFairApp extends StatelessWidget {
  const CareerFairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Career Fair Tracker',
      theme: ThemeData(
        // Using a modern Seed Color for Material 3
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // Global styling for a cleaner UI
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}
