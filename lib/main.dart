import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const DeutschLernApp());
}

class DeutschLernApp extends StatelessWidget {
  const DeutschLernApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DeutschLern',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F6E56),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
