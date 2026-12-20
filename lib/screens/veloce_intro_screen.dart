import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/dimensions.dart';

/// App 开场动画：黑底 → Veloce logo 从小放大 + 一圈橙色光晕扫过 →
/// 「VELOCE」字标淡入 → 1.2–1.8 秒后自动进首页（默认 1.6 秒）。
class VeloceIntroScreen extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration duration;

  const VeloceIntroScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 1600),
  });

  @override
  State<VeloceIntroScreen> createState() => _VeloceIntroScreenState();
}

class _VeloceIntroScreenState extends State<VeloceIntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_finished) {
          _finished = true;
          widget.onFinished();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoScale = Tween<double>(begin: 0.42, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
      ),
    );
    final haloProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.66, curve: Curves.easeInOut),
    );
    final wordOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.52, 0.80, curve: Curves.easeOut),
    );
    final wordSlide =
        Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.52, 0.82, curve: Curves.easeOutCubic),
          ),
        );

    return Scaffold(
      backgroundColor: VeloceBrand.black,
      body: Center(
        child: Semantics(
          label: 'VELOCE',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 208,
                height: 208,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) => CustomPaint(
                        size: const Size.square(208),
                        painter: _OrangeHaloPainter(
                          progress: haloProgress.value,
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: logoScale,
                      builder: (context, child) =>
                          Transform.scale(scale: logoScale.value, child: child),
                      child: Container(
                        width: 132,
                        height: 132,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: VeloceBrand.orange.withValues(alpha: 0.25),
                              blurRadius: 32,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: VeloceBrand.orange,
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.bolt_rounded,
                                  size: 76,
                                  color: VeloceBrand.black,
                                ),
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: wordOpacity,
                child: SlideTransition(
                  position: wordSlide,
                  child: const Text(
                    'VELOCE',
                    key: Key('veloce-intro-wordmark'),
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 40,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 11,
                      color: VeloceBrand.warmWhite,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeTransition(
                opacity: wordOpacity,
                child: Container(
                  width: 34,
                  height: 3,
                  decoration: BoxDecoration(
                    color: VeloceBrand.orange,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusXxs,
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

/// 沿 logo 外圈扫过的一圈橙色光晕（带轻微外发光）。
class _OrangeHaloPainter extends CustomPainter {
  final double progress; // 0..1

  const _OrangeHaloPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(
      center: center,
      radius: math.min(size.width, size.height) / 2 - 5,
    );
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final shader = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: -math.pi / 2 + 2 * math.pi,
      colors: [
        VeloceBrand.orange.withValues(alpha: 0.0),
        VeloceBrand.orange.withValues(alpha: 0.55),
        VeloceBrand.orange,
        VeloceBrand.orange.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.18, 0.38, 1.0],
    ).createShader(rect);

    // 宽一点的低透明度外发光线。
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..shader = shader
      ..color = VeloceBrand.orange.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, glowPaint);

    final corePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, corePaint);
  }

  @override
  bool shouldRepaint(covariant _OrangeHaloPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
