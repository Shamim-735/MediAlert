import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Signature hand-drawn gentle curve underline beneath "Today you should take:" in Screen 1.
class HandDrawnUnderline extends StatelessWidget {
  final Widget child;
  final Color color;

  const HandDrawnUnderline({
    super.key,
    required this.child,
    this.color = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HandDrawnUnderlinePainter(color: color),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: child,
      ),
    );
  }
}

class _HandDrawnUnderlinePainter extends CustomPainter {
  final Color color;

  const _HandDrawnUnderlinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(2, size.height - 2)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height - 7,
        size.width - 2,
        size.height - 3,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HandDrawnUnderlinePainter oldDelegate) =>
      oldDelegate.color != color;
}
