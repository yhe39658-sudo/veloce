import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/dimensions.dart';

/// Veloce 橙焰玻璃：近黑底 + 暖橙光团 + 磨砂浮层。
///
/// 只负责视觉底层，不拦截触摸；页面内容放在 child 之上。
class VeloceAmbientBackdrop extends StatelessWidget {
  final Widget? child;

  const VeloceAmbientBackdrop({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF050505), Color(0xFF0C0907), Color(0xFF070707)],
              stops: [0.0, 0.46, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -140,
          right: -100,
          child: _AmbientLightOrb(
            size: 360,
            color: VeloceBrand.orange,
            opacity: 0.19,
          ),
        ),
        Positioned(
          top: 330,
          left: -170,
          child: _AmbientLightOrb(
            size: 340,
            color: const Color(0xFFFF8A2A),
            opacity: 0.10,
          ),
        ),
        Positioned(
          bottom: 20,
          right: -150,
          child: _AmbientLightOrb(
            size: 360,
            color: const Color(0xFFFF4A00),
            opacity: 0.11,
          ),
        ),
        ?child,
      ],
    );
  }
}

class _AmbientLightOrb extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;

  const _AmbientLightOrb({
    required this.size,
    required this.color,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: opacity),
                  color.withValues(alpha: opacity * 0.42),
                  color.withValues(alpha: 0),
                ],
                stops: const [0.0, 0.42, 1.0],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 一块可以透出背景光团的磨砂玻璃卡片。
///
/// 用 [BackdropFilter] 模糊身后的橙光；卡片本身叠一层暖灰渐变保证文字对比度。
class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color tint;
  final Color borderColor;
  final List<BoxShadow>? boxShadows;
  final bool showShadow;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.spacingXl),
    this.borderRadius = AppDimensions.radiusSheet,
    this.blur = 22,
    this.tint = const Color(0xA6181818),
    this.borderColor = const Color(0x29FFFFFF),
    this.boxShadows,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow:
            boxShadows ??
            (showShadow
                ? [
                    BoxShadow(
                      color: VeloceBrand.shadowBlack.withValues(alpha: 0.42),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ]
                : null),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: borderColor, width: 1.1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(const Color(0x16FFFFFF), tint),
                  tint,
                  Color.alphaBlend(const Color(0x0AFF6B00), tint),
                ],
                stops: const [0.0, 0.48, 1.0],
              ),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// 橙色主按钮：适用于页面级操作（跑步开始/结束、保存）。
ButtonStyle glassPrimaryButtonStyle(AppThemeData theme, {double height = 56}) =>
    ElevatedButton.styleFrom(
      backgroundColor: theme.accentColor,
      foregroundColor: theme.onAccentColor,
      disabledBackgroundColor: theme.accentColor.withValues(alpha: 0.28),
      disabledForegroundColor: theme.onAccentColor.withValues(alpha: 0.5),
      minimumSize: Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
    );

/// 次级按钮：烟色玻璃描边 + 暖白字，绝不再用黑色文字。
ButtonStyle glassSecondaryButtonStyle(
  AppThemeData theme, {
  double height = 48,
  Color? foregroundColor,
}) => OutlinedButton.styleFrom(
  foregroundColor: foregroundColor ?? theme.textColor,
  backgroundColor: const Color(0x12FFFFFF),
  disabledForegroundColor: theme.secondaryTextColor,
  minimumSize: Size(0, height),
  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
  side: BorderSide(
    color: (foregroundColor ?? theme.textColor).withValues(alpha: 0.28),
  ),
  shape: const StadiumBorder(),
  textStyle: const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  ),
);
