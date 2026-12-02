import 'package:flutter/material.dart';
import 'screens/chat_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const AbotApp());
}

/// Aplikasi frontend Flutter untuk chatbot `abot`.
class AbotApp extends StatefulWidget {
  const AbotApp({super.key});

  @override
  State<AbotApp> createState() => _AbotAppState();
}

class _AbotAppState extends State<AbotApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _showSplash = true;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4F46E5),
      brightness: Brightness.light,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1),
      brightness: Brightness.dark,
      surface: const Color(0xFF121827),
    );

    return MaterialApp(
      title: 'EcoBot Assistant',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 520),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onFinished: () {
                  if (!mounted) return;
                  setState(() => _showSplash = false);
                },
              )
            : ChatScreen(
                key: const ValueKey('chat'),
                isDarkMode: _themeMode == ThemeMode.dark,
                onToggleTheme: _toggleTheme,
              ),
      ),
    );
  }
}
