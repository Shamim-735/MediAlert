import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Custom crisp vector illustrations for medicines (tablet, capsule, bottle, blister pack)
/// matching the soft 3D-inspired icons in the UI reference without external image assets.
class MedicineIconArt extends StatelessWidget {
  final String iconType; // 'tablet', 'capsule', 'bottle', 'blister', 'document', 'lab'
  final double size;

  const MedicineIconArt({
    super.key,
    required this.iconType,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MedicineArtPainter(iconType: iconType),
      ),
    );
  }
}

class _MedicineArtPainter extends CustomPainter {
  final String iconType;

  const _MedicineArtPainter({required this.iconType});

  @override
  void paint(Canvas canvas, Size size) {
    switch (iconType) {
      case 'capsule':
        _drawCapsule(canvas, size);
        break;
      case 'bottle':
        _drawBottle(canvas, size);
        break;
      case 'blister':
        _drawBlister(canvas, size);
        break;
      case 'document':
        _drawDocument(canvas, size, AppColors.pillBlueText, AppColors.pillBlueBg);
        break;
      case 'lab':
        _drawDocument(canvas, size, AppColors.pillPurpleText, AppColors.pillPurpleBg);
        break;
      case 'tablet':
      default:
        _drawTablet(canvas, size);
        break;
    }
  }

  void _drawTablet(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center.translate(0, 3), radius, shadowPaint);

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFDCE3E7)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, fillPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFFCFD8DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, borderPaint);

    // Center score line
    final linePaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - radius * 0.65, center.dy - radius * 0.3),
      Offset(center.dx + radius * 0.65, center.dy + radius * 0.3),
      linePaint,
    );
  }

  void _drawCapsule(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 4);

    final w = size.width * 0.72;
    final h = size.height * 0.34;
    final r = h / 2;

    final fullRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w, height: h),
      Radius.circular(r),
    );
    canvas.clipRRect(fullRect);

    // Left white half
    canvas.drawRect(
      Rect.fromLTWH(-w / 2, -h / 2, w / 2, h),
      Paint()..color = const Color(0xFFF0F4F8),
    );

    // Right sky-blue half (matches Ampicillin capsule in reference)
    canvas.drawRect(
      Rect.fromLTWH(0, -h / 2, w / 2, h),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
        ).createShader(Rect.fromLTWH(0, -h / 2, w / 2, h)),
    );

    // Gloss highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.38, -h * 0.32, w * 0.76, h * 0.18),
        Radius.circular(r),
      ),
      Paint()..color = Colors.white.withOpacity(0.45),
    );

    canvas.restore();
  }

  void _drawBottle(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Amber bottle body (matches Amoxicillin bottle in reference)
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.26, w * 0.44, h * 0.62),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFB74D), Color(0xFFEF6C00)],
        ).createShader(bodyRect.outerRect),
    );

    // White label band
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, h * 0.42, w * 0.44, h * 0.26),
      Paint()..color = Colors.white.withOpacity(0.92),
    );

    // Label line
    canvas.drawLine(
      Offset(w * 0.35, h * 0.52),
      Offset(w * 0.65, h * 0.52),
      Paint()
        ..color = const Color(0xFFCFD8DC)
        ..strokeWidth = 2,
    );

    // White cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.12, w * 0.52, h * 0.16),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = const Color(0xFFECEFF1),
    );
  }

  void _drawBlister(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(0.12);

    final pack = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.52, height: h * 0.74),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(
      pack,
      Paint()..color = const Color(0xFFE3E9EC),
    );

    final pillPaint = Paint()..color = const Color(0xFFFFFFFF);
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 2; col++) {
        final dx = (col == 0 ? -w * 0.11 : w * 0.11);
        final dy = -h * 0.2 + row * (h * 0.2);
        canvas.drawCircle(Offset(dx, dy), w * 0.075, pillPaint);
      }
    }
    canvas.restore();
  }

  void _drawDocument(Canvas canvas, Size size, Color accent, Color bg) {
    final w = size.width;
    final h = size.height;
    final sheet = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.2, h * 0.12, w * 0.6, h * 0.76),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(sheet, Paint()..color = bg);
    canvas.drawRRect(
      sheet,
      Paint()
        ..color = accent.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final linePaint = Paint()
      ..color = accent.withOpacity(0.75)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.32, h * 0.34), Offset(w * 0.68, h * 0.34), linePaint);
    canvas.drawLine(Offset(w * 0.32, h * 0.5), Offset(w * 0.68, h * 0.5), linePaint);
    canvas.drawLine(Offset(w * 0.32, h * 0.66), Offset(w * 0.56, h * 0.66), linePaint);
  }

  @override
  bool shouldRepaint(covariant _MedicineArtPainter oldDelegate) =>
      oldDelegate.iconType != iconType;
}
