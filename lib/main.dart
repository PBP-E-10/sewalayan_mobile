import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'home.dart';

void main() {
  runApp(const SewalayanApp());
}

class SewalayanApp extends StatelessWidget {
  const SewalayanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sewalayan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}