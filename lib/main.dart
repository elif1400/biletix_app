import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screens.dart';

void main() {
  runApp(const BiletixxApp());
}

class BiletixxApp extends StatelessWidget {
  const BiletixxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BİLETİXX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}