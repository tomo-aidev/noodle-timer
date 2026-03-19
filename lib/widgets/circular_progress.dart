import 'dart:math';
import 'package:flutter/material.dart';
import '../constants.dart';

class CircularProgress extends StatelessWidget {
  final double progress;
  final bool isOvertime;
  final double size;
  final double strokeWidth;

  const CircularProgress({
    super.key,
    required this.progress,
    this.isOvertime = false,
    this.size = 260,
    this.strokeWidth = 14,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GlowCircularPainter(
          progress: progress,
          isOvertime: isOvertime,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _GlowCircularPainter extends CustomPainter {
  final double progress;
  final bool isOvertime;
  final double strokeWidth;

  _GlowCircularPainter({
    required this.progress,
    required this.isOvertime,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth * 2) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = const Color(0xFFE8E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * pi * progress;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Glow layer (larger, blurred)
    final glowColor = isOvertime ? AppColors.amber : AppColors.primary;
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..color = glowColor.withValues(alpha: 0.35);
    canvas.drawArc(rect, -pi / 2, sweepAngle, false, glowPaint);

    // Gradient progress arc
    final gradient = SweepGradient(
      startAngle: -pi / 2,
      endAngle: -pi / 2 + sweepAngle,
      colors: isOvertime
          ? [const Color(0xFFFFE082), AppColors.amber, const Color(0xFFFF8F00)]
          : [const Color(0xFFFF8A80), AppColors.primary, const Color(0xFFD50000)],
      stops: const [0.0, 0.5, 1.0],
    );

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(rect);
    canvas.drawArc(rect, -pi / 2, sweepAngle, false, progressPaint);

    // Glow dot at the tip
    final tipAngle = -pi / 2 + sweepAngle;
    final tipX = center.dx + radius * cos(tipAngle);
    final tipY = center.dy + radius * sin(tipAngle);
    final tipGlow = Paint()
      ..color = glowColor.withValues(alpha: 0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(tipX, tipY), strokeWidth * 0.8, tipGlow);

    final tipDot = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(tipX, tipY), strokeWidth * 0.35, tipDot);
  }

  @override
  bool shouldRepaint(covariant _GlowCircularPainter old) =>
      old.progress != progress || old.isOvertime != isOvertime;
}
