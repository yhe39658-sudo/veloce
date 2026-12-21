import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';

/// 休息结束的「长按 1 秒确认」按钮：按住时环形进度填满才触发，
/// 松手或取消立即归零；普通轻点不会触发。
class HoldToConfirmButton extends StatefulWidget {
  final VoidCallback onConfirmed;
  final String label;
  final IconData icon;
  final String? hint;

  const HoldToConfirmButton({
    super.key,
    required this.onConfirmed,
    required this.label,
    this.icon = Icons.play_arrow_rounded,
    this.hint,
  });

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_confirmed) {
        _confirmed = true;
        HapticFeedback.heavyImpact();
        widget.onConfirmed();
      }
    });
  }

  void _start() {
    if (_confirmed) return;
    HapticFeedback.selectionClick();
    _controller.forward(from: 0);
  }

  void _cancel() {
    if (_confirmed) return;
    _controller.stop();
    _controller.value = 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: const Key('rest-end-hold-button'),
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _start(),
          onTapUp: (_) => _cancel(),
          onTapCancel: _cancel,
          child: SizedBox(
            width: 96,
            height: 96,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: CircularProgressIndicator(
                      key: const Key('rest-end-hold-progress'),
                      value: _controller.value,
                      strokeWidth: 6,
                      backgroundColor: theme.accentColor.withValues(alpha: 0.2),
                      color: theme.accentColor,
                    ),
                  ),
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: theme.accentColor.withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      color: theme.onAccentColor,
                      size: 34,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.label,
          style: context.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
        if (widget.hint != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.hint!,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
        ],
      ],
    );
  }
}
