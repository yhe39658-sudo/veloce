import 'package:flutter/material.dart';

import '../l10n/context_l10n.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../utils/dimensions.dart';
import 'liquid_glass.dart';

/// 训练完成卡（保留旧类名避免破坏引用）。
///
/// v1.10.0 的旧深靛蓝月桂奖牌依赖固定黑色墨迹和 `Clip.none` 溢出，
/// 在近黑主题下不可读还会盖住标题。v1.11 起改为一枚紧凑的橙焰玻璃
/// 结果卡：只占主计时区，严格受 [size] 约束，不向标题/按钮区域溢出。
class CompletedMedalDisplay extends StatefulWidget {
  final int sessionDuration;
  final AppThemeData theme;
  final double size;
  final int setsCount;
  final VoidCallback? onShare;

  const CompletedMedalDisplay({
    super.key,
    required this.sessionDuration,
    required this.theme,
    required this.size,
    this.setsCount = 0,
    this.onShare,
  });

  @override
  State<CompletedMedalDisplay> createState() => _CompletedMedalDisplayState();
}

class _CompletedMedalDisplayState extends State<CompletedMedalDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 520),
      vsync: this,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _scale = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final l10n = context.l10n;
    final card = LiquidGlassCard(
      borderRadius: AppDimensions.radiusSheet,
      borderColor: theme.accentColor.withValues(alpha: 0.42),
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      blur: 24,
      tint: const Color(0xB3181513),
      boxShadows: [
        BoxShadow(
          color: VeloceBrand.shadowBlack.withValues(alpha: 0.48),
          blurRadius: 32,
          offset: const Offset(0, 16),
        ),
        BoxShadow(
          color: theme.accentColor.withValues(alpha: 0.12),
          blurRadius: 36,
          spreadRadius: 1,
        ),
      ],
      child: SizedBox(
        width: 286,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.accentColor.withValues(alpha: 0.32),
                    theme.accentColor.withValues(alpha: 0.10),
                  ],
                ),
                border: Border.all(
                  color: theme.accentColor.withValues(alpha: 0.62),
                  width: 1.3,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                color: theme.accentColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.widgetTrainingComplete,
              key: const Key('completed-title'),
              style: context.labelLarge.copyWith(
                color: theme.accentColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _formatTime(widget.sessionDuration),
                key: const Key('completed-duration'),
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 68,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: theme.textColor,
                  shadows: [
                    Shadow(
                      color: theme.accentColor.withValues(alpha: 0.30),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: theme.accentColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXxs),
              ),
            ),
            if (widget.setsCount > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x12FFFFFF),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
                  border: Border.all(color: const Color(0x26FFFFFF)),
                ),
                child: Text(
                  l10n.trainingSetCount(widget.setsCount),
                  key: const Key('completed-sets'),
                  style: context.labelLarge.copyWith(
                    color: theme.textColor.withValues(alpha: 0.86),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            if (widget.onShare != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                key: const Key('completed-share-button'),
                onPressed: widget.onShare,
                icon: Icon(Icons.ios_share, size: 16, color: theme.accentColor),
                label: Text(
                  l10n.completedShareSummary,
                  style: context.labelLarge.copyWith(
                    color: theme.accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: widget.size,
          maxHeight: widget.size,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(scale: _scale, child: card),
          ),
        ),
      ),
    );
  }
}
