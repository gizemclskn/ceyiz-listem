import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Açılış (Splash) Ekranı
///
/// Konum: lib/features/splash/presentation/screens/splash_screen.dart
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.cream,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 58,
                height: 52,
                child: CustomPaint(
                  painter: _HeartPainter(
                    fillColor: colors.iconBg,
                    strokeColor: colors.terracottaDark,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Çeyiz Listem',
                style: GoogleFonts.fraunces(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '& Bütçe Takibim',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.label,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Küçük, yuvarlak hatlı yüzlü kalp ikonu.
///
/// Kalbin üst bölümleri yuvarlak tutulur.
/// Alt bölüm yumuşak bir şekilde tek noktaya iner.
class _HeartPainter extends CustomPainter {
  const _HeartPainter({required this.fillColor, required this.strokeColor});

  final Color fillColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      // Üst orta çentik
      ..moveTo(w * 0.50, h * 0.30)
      // Sol üst yuvarlaklık
      ..cubicTo(w * 0.43, h * 0.16, w * 0.23, h * 0.12, w * 0.14, h * 0.25)
      // Sol dış kenar
      ..cubicTo(w * 0.02, h * 0.43, w * 0.13, h * 0.68, w * 0.50, h * 0.94)
      // Sağ dış kenar
      ..cubicTo(w * 0.87, h * 0.68, w * 0.98, h * 0.43, w * 0.86, h * 0.25)
      // Sağ üst yuvarlaklık
      ..cubicTo(w * 0.77, h * 0.12, w * 0.57, h * 0.16, w * 0.50, h * 0.30)
      ..close();

    // Kalbin dolgusu
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    // İnce ve yuvarlak dış çizgi
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Gözler
    final eyePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(w * 0.40, h * 0.42), 1.5, eyePaint);

    canvas.drawCircle(Offset(w * 0.60, h * 0.42), 1.5, eyePaint);
  }

  @override
  bool shouldRepaint(covariant _HeartPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor;
}
