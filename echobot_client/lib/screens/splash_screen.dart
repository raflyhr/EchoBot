import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/ecobot_logo.dart';

/// Layar pembuka (splash screen) beranimasi saat aplikasi Echo Bot dibuka.
class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration duration;

  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _progressValue;

  bool _didFinish = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
      ),
    );

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.24, 0.55, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.24, 0.58, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.38, 0.68, curve: Curves.easeOut),
      ),
    );

    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.32),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.38, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    _progressValue = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.18, 0.96, curve: Curves.easeInOutCubic),
      ),
    );

    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _completeSplash();
      }
    });

    _introController.forward();
  }

  void _completeSplash() {
    if (_didFinish || !mounted) return;
    _didFinish = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
                    Color(0xFF090909),
                    Color(0xFF111111),
                    Color(0xFF161616),
                  ]
                : const [
                    Color(0xFFF3FAF5),
                    Color(0xFFE9F5EE),
                    Color(0xFFF3F8F4),
                  ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Cahaya latar dekoratif halus
              Positioned(
                top: -90,
                right: -70,
                child: _AmbientGlow(
                  size: 260,
                  color: (isDark
                          ? Colors.white
                          : const Color(0xFF2D6A4F))
                      .withValues(alpha: isDark ? 0.08 : 0.12),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -80,
                child: _AmbientGlow(
                  size: 280,
                  color: (isDark
                          ? const Color(0xFFA3A3A3)
                          : const Color(0xFF40916C))
                      .withValues(alpha: isDark ? 0.07 : 0.10),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo dengan animasi ripple & scale
                      SizedBox(
                        width: 176,
                        height: 176,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    _PulseRing(
                                      progress: _pulseController.value,
                                      maxSize: 174,
                                      color: isDark
                                          ? const Color(0xFFD4D4D4)
                                          : const Color(0xFF34D399),
                                    ),
                                    _PulseRing(
                                      progress:
                                          (_pulseController.value + 0.5) % 1.0,
                                      maxSize: 174,
                                      color: isDark
                                          ? const Color(0xFF737373)
                                          : const Color(0xFF2D6A4F),
                                    ),
                                  ],
                                );
                              },
                            ),
                            FadeTransition(
                              opacity: _logoOpacity,
                              child: ScaleTransition(
                                scale: _logoScale,
                                child: const EcoBotLogo(
                                  size: 108,
                                  showGlow: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      FadeTransition(
                        opacity: _titleOpacity,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: ShaderMask(
                            shaderCallback: (bounds) {
                              return LinearGradient(
                                colors: isDark
                                    ? const [
                                        Color(0xFFFFFFFF),
                                        Color(0xFFA3A3A3),
                                      ]
                                    : const [
                                        Color(0xFF1B4332),
                                        Color(0xFF2D6A4F),
                                      ],
                              ).createShader(bounds);
                            },
                            child: Text(
                              'Echo Bot',
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FadeTransition(
                        opacity: _subtitleOpacity,
                        child: SlideTransition(
                          position: _subtitleSlide,
                          child: Text(
                            'Air Quality Fail-Safe & Adaptive Lighting',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.72),
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      AnimatedBuilder(
                        animation: _progressValue,
                        builder: (context, _) {
                          final pct = _progressValue.value.clamp(0.0, 1.0);
                          return Column(
                            children: [
                              Container(
                                width: 170,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: math.max(0.08, pct),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: LinearGradient(
                                        colors: isDark
                                            ? const [
                                                Color(0xFF737373),
                                                Color(0xFFD4D4D4),
                                                Color(0xFFFFFFFF),
                                              ]
                                            : const [
                                                Color(0xFF1B4332),
                                                Color(0xFF2D6A4F),
                                                Color(0xFF52B788),
                                              ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Menyiapkan asisten...',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _subtitleOpacity,
                  child: Text(
                    'ESP32-S3 Smart Assistant',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.38),
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  final double progress;
  final double maxSize;
  final Color color;

  const _PulseRing({
    required this.progress,
    required this.maxSize,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final size = 104 + (maxSize - 104) * progress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.42;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: opacity),
          width: 1.8,
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientGlow({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}
