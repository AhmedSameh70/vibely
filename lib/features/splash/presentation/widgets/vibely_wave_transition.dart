
import 'package:flutter/material.dart';

class VibelyWaveTransition extends StatelessWidget {
  const VibelyWaveTransition({
    super.key,
    required this.animation,
  });

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return CustomPaint(
              painter: _VibelyRibbonPainter(
                progress: animation.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VibelyRibbonPainter extends CustomPainter {
  const _VibelyRibbonPainter({
    required this.progress,
  });

  final double progress;

  double _ease(double value) {
    return Curves.easeInOutCubic.transform(
      value.clamp(0.0, 1.0),
    );
  }

  Path _ribbonPath(
      Size size, {
        required double top,
        required double bottom,
        required double curve,
        required double horizontalShift,
        required double verticalShift,
      }) {
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(-w * 0.35 + horizontalShift, h * top + verticalShift)
      ..cubicTo(
        w * 0.05 + horizontalShift,
        h * (top - curve) + verticalShift,
        w * 0.48 + horizontalShift,
        h * (top + curve * 0.25) + verticalShift,
        w * 1.25 + horizontalShift,
        h * (top + curve * 0.75) + verticalShift,
      )
      ..lineTo(
        w * 1.25 + horizontalShift,
        h * bottom + verticalShift,
      )
      ..cubicTo(
        w * 0.72 + horizontalShift,
        h * (bottom - curve * 0.35) + verticalShift,
        w * 0.28 + horizontalShift,
        h * (bottom + curve * 0.35) + verticalShift,
        -w * 0.35 + horizontalShift,
        h * (bottom - curve * 0.15) + verticalShift,
      )
      ..close();
  }

  void _drawRibbon(
      Canvas canvas,
      Size size, {
        required Color color,
        required double top,
        required double bottom,
        required double curve,
        required double shiftX,
        required double shiftY,
        required double scale,
        required double opacity,
      }) {
    final path = _ribbonPath(
      size,
      top: top,
      bottom: bottom,
      curve: curve,
      horizontalShift: shiftX,
      verticalShift: shiftY,
    );

    final center = Offset(size.width / 2, size.height / 2);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);

    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);

    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = progress.clamp(0.0, 1.0);

    // Each ribbon has its own smooth movement.
    final first = _ease(t);
    final second = _ease((t * 1.12).clamp(0.0, 1.0));
    final third = _ease((t * 0.92).clamp(0.0, 1.0));

    // Deep indigo ribbon: large background movement.
    _drawRibbon(
      canvas,
      size,
      color: const Color(0xFF33206B),
      top: 0.22,
      bottom: 0.66,
      curve: 0.30,
      shiftX: size.width * (0.12 - first * 0.12),
      shiftY: size.height * (0.10 - first * 0.10),
      scale: 1.08 - first * 0.04,
      opacity: 0.96,
    );

    // Main violet ribbon: sweeps in from the opposite side.
    _drawRibbon(
      canvas,
      size,
      color: const Color(0xFF6545B8),
      top: 0.40,
      bottom: 0.83,
      curve: 0.27,
      shiftX: size.width * (-0.10 + second * 0.10),
      shiftY: size.height * (0.13 - second * 0.13),
      scale: 0.94 + second * 0.06,
      opacity: 0.91,
    );

    // Lavender foreground ribbon.
    _drawRibbon(
      canvas,
      size,
      color: const Color(0xFF9B7BEA),
      top: 0.56,
      bottom: 1.02,
      curve: 0.22,
      shiftX: size.width * (0.08 - third * 0.08),
      shiftY: size.height * (-0.06 + third * 0.06),
      scale: 1.02 + third * 0.04,
      opacity: 0.84,
    );
  }

  @override
  bool shouldRepaint(
      covariant _VibelyRibbonPainter oldDelegate,
      ) {
    return oldDelegate.progress != progress;
  }
}
