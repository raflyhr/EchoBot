import 'package:flutter/material.dart';

/// Widget logo EcoBot yang memuat asset `assets/logo/logo.png`
/// dengan latar kontras agar tetap jelas pada tema terang maupun gelap.
class EcoBotLogo extends StatelessWidget {
  final double size;
  final BorderRadiusGeometry? borderRadius;
  final bool showGlow;

  const EcoBotLogo({
    super.key,
    required this.size,
    this.borderRadius,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final isCircle = borderRadius == null;
    final padding = size * 0.16;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F4),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: borderRadius,
        border: Border.all(
          color: const Color(0xFF2D6A4F).withValues(alpha: 0.22),
          width: size >= 60 ? 1.5 : 1.0,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFF2D6A4F).withValues(alpha: 0.28),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Image.asset(
        'assets/logo/logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => Icon(
          Icons.eco_rounded,
          color: const Color(0xFF1B4332),
          size: size * 0.52,
        ),
      ),
    );
  }
}
