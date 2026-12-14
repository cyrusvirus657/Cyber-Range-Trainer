import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const CyberRangeTrainerApp());
}

class CyberRangeTrainerApp extends StatelessWidget {
  const CyberRangeTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0B1017);
    const accent = Color(0xFF38D9A9);

    return MaterialApp(
      title: 'Cyber Range Trainer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: Color(0xFF67A8FF),
          surface: Color(0xFF131B25),
          onSurface: Color(0xFFE9F0F7),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Color(0xFFE9F0F7),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
