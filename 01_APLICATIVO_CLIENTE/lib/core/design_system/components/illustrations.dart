import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models.dart';
import '../tokens/app_colors.dart';

/// Reserved illustration/image slot widget.
/// Renders bespoke vector illustrations today and seamlessly swaps to
/// `Image.network` / `Image.asset` once real photographic assets are supplied.
class EditorialIllustration extends StatelessWidget {
  const EditorialIllustration({
    super.key,
    required this.slot,
    this.imageUrl,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
  });

  final IllustrationSlotType slot;
  final String? imageUrl;
  final BorderRadius borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final assetPath = _assetForSlot(slot);

    return ClipRRect(
      borderRadius: borderRadius,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              fit: fit,
              errorBuilder: (_, _, _) => _buildPainter(),
            )
          : assetPath != null
              ? Image.asset(
                  assetPath,
                  fit: fit,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => _buildPainter(),
                )
              : _buildPainter(),
    );
  }

  String? _assetForSlot(IllustrationSlotType slot) {
    switch (slot) {
      case IllustrationSlotType.studioMicrophone:
        return 'assets/images/studio_mic_hero.jpg';
      case IllustrationSlotType.podcastConversaBoa:
        return 'assets/images/podcast_conversa_boa.jpg';
      case IllustrationSlotType.podcastBastidores:
        return 'assets/images/podcast_bastidores.jpg';
      case IllustrationSlotType.podcastDebate:
        return 'assets/images/podcast_debate.jpg';
      case IllustrationSlotType.podcastMusic:
        return 'assets/images/podcast_musica.jpg';
      case IllustrationSlotType.newsCityscape:
        return 'assets/images/news_itaperuna_featured.jpg';
      case IllustrationSlotType.newsInfrastructure:
        return 'assets/images/news_obras.jpg';
      case IllustrationSlotType.newsSports:
        return 'assets/images/news_esporte.jpg';
      case IllustrationSlotType.newsBusiness:
        return 'assets/images/news_negocios.jpg';
      default:
        return null;
    }
  }

  Widget _buildPainter() {
    return CustomPaint(
      painter: _EditorialIllustrationPainter(slot),
      child: const SizedBox.expand(),
    );
  }
}

class _EditorialIllustrationPainter extends CustomPainter {
  _EditorialIllustrationPainter(this.slot);

  final IllustrationSlotType slot;

  @override
  void paint(Canvas canvas, Size size) {
    switch (slot) {
      case IllustrationSlotType.studioMicrophone:
        _paintStudioMic(canvas, size, const Color(0xFF002D6B), AppColors.luminousBlue);
      case IllustrationSlotType.podcastConversaBoa:
        _paintStudioMic(canvas, size, const Color(0xFF071A3A), AppColors.primaryBlue);
      case IllustrationSlotType.podcastBastidores:
        _paintWarmHeadphones(canvas, size);
      case IllustrationSlotType.podcastDebate:
        _paintStudioMic(canvas, size, const Color(0xFF0B254E), const Color(0xFF38BDF8));
      case IllustrationSlotType.podcastMusic:
        _paintStudioMic(canvas, size, const Color(0xFF102A5C), AppColors.luminousBlue);
      case IllustrationSlotType.newsCityscape:
        _paintBrazilianCityscape(canvas, size);
      case IllustrationSlotType.newsInfrastructure:
        _paintInfrastructureScene(canvas, size);
      case IllustrationSlotType.newsSports:
        _paintSportsScene(canvas, size);
      case IllustrationSlotType.newsPolitics:
        _paintBrazilianCityscape(canvas, size);
      case IllustrationSlotType.newsBusiness:
        _paintInfrastructureScene(canvas, size);
    }
  }

  void _paintStudioMic(
    Canvas canvas,
    Size size,
    Color bgTop,
    Color glowColor,
  ) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bgTop, AppColors.navy],
        ).createShader(rect),
    );

    final center = Offset(size.width * 0.5, size.height * 0.48);
    // Luminous studio rings
    for (var i = 3; i >= 1; i--) {
      canvas.drawCircle(
        center,
        size.shortestSide * (0.18 + i * 0.11),
        Paint()
          ..color = glowColor.withValues(alpha: 0.10 + (3 - i) * 0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Soft radial backlight
    canvas.drawCircle(
      center,
      size.shortestSide * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glowColor.withValues(alpha: 0.35),
            glowColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: size.shortestSide * 0.45)),
    );

    // Metallic condenser mic body
    final micW = size.shortestSide * 0.24;
    final micH = size.shortestSide * 0.42;
    final micRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center.translate(0, -micH * 0.08), width: micW, height: micH),
      Radius.circular(micW * 0.5),
    );
    canvas.drawRRect(
      micRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE2E8F0), Color(0xFF475569), Color(0xFF0F172A)],
        ).createShader(micRect.outerRect),
    );

    // Blue rim highlight
    canvas.drawRRect(
      micRect,
      Paint()
        ..color = glowColor.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Mesh lines
    final meshPaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.7)
      ..strokeWidth = 1.3;
    for (var i = -3; i <= 2; i++) {
      final y = center.dy - micH * 0.08 + i * (micH * 0.11);
      canvas.drawLine(
        Offset(center.dx - micW * 0.36, y),
        Offset(center.dx + micW * 0.36, y),
        meshPaint,
      );
    }

    // Stand
    final standPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = math.max(2.0, size.shortestSide * 0.025)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCenter(center: center.translate(0, micH * 0.05), width: micW * 1.45, height: micH * 0.8),
      0,
      math.pi,
      false,
      standPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy + micH * 0.45),
      Offset(center.dx, size.height * 0.92),
      standPaint,
    );
  }

  void _paintWarmHeadphones(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF92400E), Color(0xFFD97706), Color(0xFF1E293B)],
        ).createShader(rect),
    );

    final center = Offset(size.width * 0.5, size.height * 0.52);
    final radius = size.shortestSide * 0.28;

    // Headband arc
    final bandPaint = Paint()
      ..color = const Color(0xFFFDE68A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3.0, size.shortestSide * 0.045)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.05,
      math.pi * 0.9,
      false,
      bandPaint,
    );

    // Ear cups
    final cupPaint = Paint()..color = const Color(0xFF0F172A);
    final cupRim = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final dx in [-radius, radius]) {
      final cupRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx + dx, center.dy + radius * 0.22),
          width: radius * 0.46,
          height: radius * 0.72,
        ),
        Radius.circular(radius * 0.22),
      );
      canvas.drawRRect(cupRect, cupPaint);
      canvas.drawRRect(cupRect, cupRim);
    }
  }

  void _paintBrazilianCityscape(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1D4ED8), Color(0xFF60A5FA), Color(0xFFBAE6FD)],
        ).createShader(rect),
    );

    // Mountain / Pedra silhouette
    final mountainPath = Path()
      ..moveTo(0, size.height * 0.65)
      ..lineTo(size.width * 0.25, size.height * 0.45)
      ..lineTo(size.width * 0.48, size.height * 0.22)
      ..lineTo(size.width * 0.68, size.height * 0.48)
      ..lineTo(size.width, size.height * 0.56)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mountainPath, Paint()..color = const Color(0xFF1E3A5F));

    // Rolling green hills
    final hillPath = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.58, size.width * 0.6, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.76, size.width, size.height * 0.64)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillPath, Paint()..color = const Color(0xFF15803D));

    // Urban skyline silhouettes
    final buildingPaint = Paint()..color = const Color(0xFFF8FAFC).withValues(alpha: 0.88);
    final windowPaint = Paint()..color = const Color(0xFF078CEB).withValues(alpha: 0.5);
    final buildings = [0.12, 0.22, 0.34, 0.52, 0.64, 0.78];
    for (var i = 0; i < buildings.length; i++) {
      final bx = size.width * buildings[i];
      final bw = size.width * 0.08;
      final bh = size.height * (0.14 + (i % 3) * 0.06);
      final bRect = Rect.fromLTWH(bx, size.height - bh, bw, bh);
      canvas.drawRect(bRect, buildingPaint);
      canvas.drawRect(Rect.fromLTWH(bx + bw * 0.25, bRect.top + 6, bw * 0.5, 4), windowPaint);
    }
  }

  void _paintInfrastructureScene(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0EA5E9), Color(0xFFE0F2FE)],
        ).createShader(rect),
    );
    // Road
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.62, size.width, size.height * 0.38),
      Paint()..color = const Color(0xFF334155),
    );
    // Yellow road machine / grader accent
    final machineRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.52, size.height * 0.58),
        width: size.width * 0.42,
        height: size.height * 0.28,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(machineRect, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(
      Offset(size.width * 0.38, size.height * 0.74),
      size.shortestSide * 0.1,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(size.width * 0.66, size.height * 0.74),
      size.shortestSide * 0.1,
      Paint()..color = const Color(0xFF0F172A),
    );
  }

  void _paintSportsScene(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0369A1), Color(0xFF16A34A)],
        ).createShader(rect),
    );
    // Field lines
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.68),
      size.shortestSide * 0.22,
      linePaint,
    );
    // Athletes / trophy badge
    canvas.drawCircle(
      Offset(size.width * 0.35, size.height * 0.46),
      size.shortestSide * 0.08,
      Paint()..color = AppColors.white,
    );
    canvas.drawCircle(
      Offset(size.width * 0.55, size.height * 0.42),
      size.shortestSide * 0.09,
      Paint()..color = const Color(0xFFFDE047),
    );
  }

  @override
  bool shouldRepaint(covariant _EditorialIllustrationPainter oldDelegate) =>
      oldDelegate.slot != slot;
}

/// Subtle light-blue side curves & deep-blue bottom waves for Splash and Login.
class WaveBackgroundDecoration extends StatelessWidget {
  const WaveBackgroundDecoration({super.key, this.compactBottom = false});

  final bool compactBottom;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _WaveBackgroundPainter(compactBottom: compactBottom),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _WaveBackgroundPainter extends CustomPainter {
  _WaveBackgroundPainter({required this.compactBottom});

  final bool compactBottom;

  @override
  void paint(Canvas canvas, Size size) {
    // Top-left subtle soft blue curve
    final topCurve = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.55, 0)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.14,
        0,
        size.height * 0.32,
      )
      ..close();
    canvas.drawPath(
      topCurve,
      Paint()..color = AppColors.softBlueTint.withValues(alpha: 0.65),
    );

    // Bottom wave layer 1 (light blue)
    final bottomHeight = compactBottom ? size.height * 0.10 : size.height * 0.13;
    final wave1 = Path()
      ..moveTo(0, size.height - bottomHeight * 0.85)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height - bottomHeight * 1.45,
        size.width * 0.72,
        size.height - bottomHeight * 0.75,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height - bottomHeight * 0.45,
        size.width,
        size.height - bottomHeight * 0.95,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave1,
      Paint()..color = AppColors.primaryBlue.withValues(alpha: 0.28),
    );

    // Bottom wave layer 2 (deep navy-blue)
    final wave2 = Path()
      ..moveTo(0, size.height - bottomHeight * 0.45)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height - bottomHeight * 1.05,
        size.width * 0.65,
        size.height - bottomHeight * 0.35,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height - bottomHeight * 0.05,
        size.width,
        size.height - bottomHeight * 0.52,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave2,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [AppColors.deepBlue, AppColors.primaryBlue],
        ).createShader(Rect.fromLTWH(0, size.height - bottomHeight, size.width, bottomHeight)),
    );
  }

  @override
  bool shouldRepaint(covariant _WaveBackgroundPainter oldDelegate) =>
      oldDelegate.compactBottom != compactBottom;
}
