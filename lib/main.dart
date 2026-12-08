import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/models/app_models.dart';
import 'core/services/firebase_auth_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screens.dart';
import 'firebase_options.dart';
import 'main_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint('Firebase başlatılamadı (yerel moda geçildi): $e');
    }
  }

  await appState.loadLocalCache();

  final existingUser = authService.currentUser;
  if (existingUser != null) {
    await appState.bindToFirebaseUser(existingUser);
  }

  runApp(BiletixxApp(isLoggedIn: existingUser != null));
}

class BiletixxApp extends StatelessWidget {
  final bool isLoggedIn;
  const BiletixxApp({super.key, this.isLoggedIn = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'BİLETİXX',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: isLoggedIn ? const MainWrapper() : const WelcomeScreen(),
        );
      },
    );
  }
}
