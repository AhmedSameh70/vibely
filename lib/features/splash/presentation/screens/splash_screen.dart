
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../widgets/vibely_wave_transition.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoAnimation;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _logoAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.04,
        0.68,
        curve: Curves.easeInOutCubic,
      ),
    );

    _wordmarkOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.58,
        0.88,
        curve: Curves.easeOut,
      ),
    );

    _waveAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.02,
        0.96,
        curve: Curves.easeInOutCubic,
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        final user = FirebaseAuth.instance.currentUser;

        Get.offAllNamed(
          user == null ? AppRoutes.login : AppRoutes.home,
        );
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF190039),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _SplashBackground(),

          VibelyWaveTransition(
            animation: _waveAnimation,
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: AnimatedBuilder(
                    animation: _logoAnimation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _VibelyLogoPainter(
                          progress: _logoAnimation.value,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 22),

                FadeTransition(
                  opacity: _wordmarkOpacity,
                  child: const Text(
                    'Vibely',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class _VibelyLogoPainter extends CustomPainter {
  const _VibelyLogoPainter({
    required this.progress,
  });

  final double progress;

  static const Color lavender = Color(0xFFDDA5FF);

  Path _createLogoPath() {
    return Path()
      ..moveTo(112, 112)
      ..cubicTo(
        125, 104,
        139, 105,
        147, 122,
      )
      ..lineTo(240, 294)
      ..cubicTo(
        248, 309,
        264, 309,
        272, 294,
      )
      ..lineTo(365, 122)
      ..cubicTo(
        373, 105,
        387, 104,
        400, 112,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();
    canvas.scale(size.width / 512);

    final path = _createLogoPath();

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) {
      canvas.restore();
      return;
    }

    final metric = metrics.first;
    final length = metric.length;

    final value = progress.clamp(0.0, 1.0);
    final currentLength = length * value;

    final partialPath = metric.extractPath(
      0,
      currentLength,
    );

    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFDDA5FF),
        Color(0xFFAC6BFA),
        Color(0xFF7625F5),
      ],
    );

    final bounds = const Rect.fromLTWH(
      100,
      100,
      312,
      220,
    );

    // Soft light behind the drawing line.
    final glowPaint = Paint()
      ..color = lavender.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        10,
      );

    // Main gradient outline.
    final linePaint = Paint()
      ..shader = gradient.createShader(bounds)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 34
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(partialPath, glowPaint);
    canvas.drawPath(partialPath, linePaint);

    // Moving drawing point.
    if (value > 0 && value < 1) {
      final tangent = metric.getTangentForOffset(
        currentLength,
      );

      if (tangent != null) {
        final point = tangent.position;

        final pointGlow = Paint()
          ..color = lavender.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            13,
          );

        final pointPaint = Paint()
          ..shader = const RadialGradient(
            colors: [
              Colors.white,
              Color(0xFFDDA5FF),
              Color(0xFF9B58F5),
            ],
          ).createShader(
            Rect.fromCircle(
              center: point,
              radius: 13,
            ),
          );

        canvas.drawCircle(point, 13, pointGlow);
        canvas.drawCircle(point, 6, pointPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(
      covariant _VibelyLogoPainter oldDelegate,
      ) {
    return oldDelegate.progress != progress;
  }
}



class _SplashBackground extends StatelessWidget {
  const _SplashBackground();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF190039),
    );
  }
}
