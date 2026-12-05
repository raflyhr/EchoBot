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
      seedColor: const Color(0xFF2D6A4F),
      brightness: Brightness.light,
      primary: const Color(0xFF1F513B),
      secondary: const Color(0xFF2D6A4F),
      surface: const Color(0xFFF6FAF7),
    );

    const darkScheme = ColorScheme.dark(
      primary: Color(0xFFE5E5E5),
      onPrimary: Color(0xFF111111),
      primaryContainer: Color(0xFF262626),
      onPrimaryContainer: Color(0xFFF5F5F5),
      secondary: Color(0xFFA3A3A3),
      onSecondary: Color(0xFF111111),
      secondaryContainer: Color(0xFF242424),
      onSecondaryContainer: Color(0xFFE5E5E5),
      surface: Color(0xFF141414),
      onSurface: Color(0xFFF3F3F3),
      surfaceContainerLowest: Color(0xFF0A0A0A),
      surfaceContainerLow: Color(0xFF121212),
      surfaceContainer: Color(0xFF181818),
      surfaceContainerHigh: Color(0xFF1F1F1F),
      surfaceContainerHighest: Color(0xFF262626),
      outline: Color(0xFF333333),
      outlineVariant: Color(0xFF242424),
      error: Color(0xFFFCA5A5),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF3B1D22),
      onErrorContainer: Color(0xFFFECACA),
    );

    return MaterialApp(
      title: 'Echo Bot Assistant',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: const Color(0xFFF3F8F4),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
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
