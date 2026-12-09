import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../tokens/app_colors.dart';

/// Official Rádio Batista Silva — SEM CENSURA brand mark.
/// Supports full vertical (Splash) and compact (Login, Home, Player) layouts,
/// on both light and dark surfaces.
class RadioBrandLogo extends StatelessWidget {
  const RadioBrandLogo({
    super.key,
    this.isCompact = false,
    this.onDark = false,
    this.showSlogan = true,
  });

  final bool isCompact;
  final bool onDark;
  final bool showSlogan;

  @override
  Widget build(BuildContext context) {
    final batistaColor = onDark ? AppColors.white : AppColors.navy;
    final silvaColor = onDark ? AppColors.luminousBlue : AppColors.primaryBlue;
    final sloganColor = onDark
        ? AppColors.white.withValues(alpha: 0.88)
        : AppColors.navy.withValues(alpha: 0.85);
    final lineColor = onDark ? AppColors.luminousBlue : AppColors.primaryBlue;

    final micSize = isCompact ? 34.0 : 96.0;
    final titleFontSize = isCompact ? 18.0 : 34.0;
    final sloganFontSize = isCompact ? 8.5 : 13.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: micSize * 1.9,
              height: micSize,
              child: CustomPaint(
                painter: _LogoMicrophonePainter(
                  primaryColor:
                      onDark ? AppColors.luminousBlue : AppColors.primaryBlue,
                  accentColor: onDark ? AppColors.white : AppColors.deepBlue,
                ),
              ),
            ),
            Positioned(
              bottom: isCompact ? -4 : -2,
              right: isCompact ? 4 : 16,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 6 : 12,
                  vertical: isCompact ? 2 : 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: onDark ? AppColors.playerDarkBg : AppColors.white,
                    width: isCompact ? 1.2 : 2,
                  ),
                ),
                child: Text(
                  'RÁDIO',
                  style: GoogleFonts.manrope(
                    fontSize: isCompact ? 7.5 : 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.white,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: isCompact ? 6 : 12),
        if (isCompact)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.manrope(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  height: 1.0,
                ),
                children: [
                  TextSpan(
                    text: 'BATISTA ',
                    style: TextStyle(color: batistaColor),
                  ),
                  TextSpan(
                    text: 'SILVA',
                    style: TextStyle(color: silvaColor),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              Text(
                'BATISTA',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  height: 0.98,
                  color: batistaColor,
                ),
              ),
              Text(
                'SILVA',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  height: 1.02,
                  color: silvaColor,
                ),
              ),
            ],
          ),
        if (showSlogan) ...[
          SizedBox(height: isCompact ? 3 : 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: isCompact ? 14 : 26,
                  height: isCompact ? 1.5 : 2,
                  color: lineColor,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isCompact ? 6 : 10),
                  child: Text(
                    'SEM CENSURA',
                    style: GoogleFonts.manrope(
                      fontSize: sloganFontSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: isCompact ? 1.6 : 2.8,
                      color: sloganColor,
                    ),
                  ),
                ),
                Container(
                  width: isCompact ? 14 : 26,
                  height: isCompact ? 1.5 : 2,
                  color: lineColor,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoMicrophonePainter extends CustomPainter {
  _LogoMicrophonePainter({
    required this.primaryColor,
    required this.accentColor,
  });

  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.44;
    final micRadiusW = size.height * 0.21;
    final micHeight = size.height * 0.48;

    // Symmetric broadcast arcs on left & right
    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 1; i <= 3; i++) {
      final radius = micRadiusW + (i * size.height * 0.14);
      wavePaint
        ..color = primaryColor.withValues(alpha: 1.0 - (i * 0.18))
        ..strokeWidth = math.max(1.8, size.height * 0.032);

      // Left arc
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx - micRadiusW * 0.55, cy),
          width: radius * 1.5,
          height: radius * 1.6,
        ),
        math.pi * 0.72,
        math.pi * 0.56,
        false,
        wavePaint,
      );

      // Right arc
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx + micRadiusW * 0.55, cy),
          width: radius * 1.5,
          height: radius * 1.6,
        ),
        -math.pi * 0.28,
        math.pi * 0.56,
        false,
        wavePaint,
      );
    }

    // Microphone capsule body
    final capsuleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy - size.height * 0.04),
        width: micRadiusW * 1.75,
        height: micHeight,
      ),
      Radius.circular(micRadiusW),
    );

    final capsulePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, accentColor],
      ).createShader(capsuleRect.outerRect);
    canvas.drawRRect(capsuleRect, capsulePaint);

    // Grille horizontal lines
    final grillePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = math.max(1.0, size.height * 0.018)
      ..strokeCap = StrokeCap.round;
    for (var i = -2; i <= 1; i++) {
      final lineY = (cy - size.height * 0.06) + i * (micHeight * 0.14);
      canvas.drawLine(
        Offset(cx - micRadiusW * 0.48, lineY),
        Offset(cx + micRadiusW * 0.48, lineY),
        grillePaint,
      );
    }

    // U-shaped cradle & stand
    final standPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, size.height * 0.038)
      ..strokeCap = StrokeCap.round;

    final cradleRect = Rect.fromCenter(
      center: Offset(cx, cy + size.height * 0.05),
      width: micRadiusW * 2.4,
      height: micHeight * 0.85,
    );
    canvas.drawArc(cradleRect, 0, math.pi, false, standPaint);

    final bottomY = cy + size.height * 0.34;
    canvas.drawLine(
      Offset(cx, cradleRect.bottom),
      Offset(cx, bottomY + size.height * 0.08),
      standPaint,
    );
    canvas.drawLine(
      Offset(cx - micRadiusW * 0.9, bottomY + size.height * 0.08),
      Offset(cx + micRadiusW * 0.9, bottomY + size.height * 0.08),
      standPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LogoMicrophonePainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
