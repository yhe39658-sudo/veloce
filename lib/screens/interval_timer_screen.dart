import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/liquid_glass.dart';

/// HIIT / Tabata 间歇计时器（从计时页「工具」进入的二级页面）。
class IntervalTimerScreen extends StatefulWidget {
  const IntervalTimerScreen({super.key});

  @override
  State<IntervalTimerScreen> createState() => _IntervalTimerScreenState();
}

class _IntervalTimerScreenState extends State<IntervalTimerScreen> {
  int _mode = 0; // 0 Tabata 1 自定义 HIIT
  int _workSeconds = 20;
  int _restSeconds = 10;
  int _rounds = 8;
  int _remaining = 20;
  int _phase = 0; // 0 ready 1 work 2 rest 3 done
  int _round = 1;
  bool _running = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    _running = false;
    _phase = 0;
    _round = 1;
    _remaining = _workSeconds;
  }

  void _selectMode(int mode) {
    setState(() {
      _mode = mode;
      if (mode == 0) {
        _workSeconds = 20;
        _restSeconds = 10;
        _rounds = 8;
      } else {
        _workSeconds = 30;
        _restSeconds = 15;
        _rounds = 10;
      }
      _reset();
    });
  }

  void _startPause() {
    if (_running) {
      _timer?.cancel();
      _timer = null;
      setState(() => _running = false);
      return;
    }
    if (_phase == 3 || _phase == 0) {
      _phase = 1;
      _round = 1;
      _remaining = _workSeconds;
    }
    setState(() => _running = true);
    _beep();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 1) {
          _remaining--;
          return;
        }
        if (_phase == 1) {
          if (_round >= _rounds) {
            _phase = 3;
            _remaining = 0;
            _running = false;
            _timer?.cancel();
            _timer = null;
          } else {
            _phase = 2;
            _remaining = _restSeconds;
          }
        } else if (_phase == 2) {
          _round++;
          _phase = 1;
          _remaining = _workSeconds;
        }
      });
      if (_phase == 3) {
        _beep();
      } else if (_phase == 1 || _phase == 2) {
        _beep();
      }
    });
  }

  void _beep() {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.mediumImpact();
  }

  String _fmt(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  Widget _stepper({
    required Key key,
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
    required AppThemeData theme,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: theme.textColor)),
        ),
        IconButton(
          key: Key('$key-minus'),
          onPressed: _running ? null : () => onChanged(value - 1),
          icon: const Icon(Icons.remove_circle_outline),
          color: theme.accentColor,
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$value',
            key: Key('$key-value'),
            textAlign: TextAlign.center,
            style: context.titleLarge.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          key: Key('$key-plus'),
          onPressed: _running ? null : () => onChanged(value + 1),
          icon: const Icon(Icons.add_circle_outline),
          color: theme.accentColor,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final phaseText = switch (_phase) {
      0 => l10n.hiitReady,
      1 => l10n.hiitWorkPhase,
      2 => l10n.hiitRestPhase,
      _ => l10n.hiitDone,
    };
    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.hiitTitle,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const Key('hiit-mode-tabata'),
                label: Text(l10n.hiitTabata),
                selected: _mode == 0,
                showCheckmark: false,
                selectedColor: theme.accentColor.withValues(alpha: 0.2),
                onSelected: (_) => _selectMode(0),
              ),
              ChoiceChip(
                key: const Key('hiit-mode-custom'),
                label: Text(l10n.hiitCustom),
                selected: _mode == 1,
                showCheckmark: false,
                selectedColor: theme.accentColor.withValues(alpha: 0.2),
                onSelected: (_) => _selectMode(1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LiquidGlassCard(
            borderRadius: AppDimensions.radiusSheet,
            tint: const Color(0xA6161514),
            child: Column(
              children: [
                Text(
                  phaseText,
                  key: const Key('hiit-phase'),
                  style: context.titleLarge.copyWith(
                    color: theme.accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _fmt(_remaining),
                  key: const Key('hiit-countdown'),
                  style: TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 84,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: theme.textColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  l10n.hiitRoundProgress(_round, _rounds),
                  style: context.bodyMedium.copyWith(
                    color: theme.secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PrimaryActionButton(
                      key: const Key('hiit-start-pause'),
                      label: _running ? l10n.hiitPause : l10n.hiitStart,
                      icon: _running ? Icons.pause : Icons.play_arrow,
                      onPressed: _startPause,
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      key: const Key('hiit-reset'),
                      onPressed: () => setState(_reset),
                      tooltip: l10n.hiitReset,
                      icon: Icon(Icons.refresh, color: theme.accentColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LiquidGlassCard(
            borderRadius: AppDimensions.radiusSheet,
            tint: const Color(0xA6161514),
            child: Column(
              children: [
                _stepper(
                  key: const Key('hiit-work'),
                  label: l10n.hiitWork,
                  value: _workSeconds,
                  theme: theme,
                  onChanged: (v) {
                    if (_mode != 1) return;
                    setState(() => _workSeconds = v.clamp(5, 300));
                  },
                ),
                _stepper(
                  key: const Key('hiit-rest'),
                  label: l10n.hiitRest,
                  value: _restSeconds,
                  theme: theme,
                  onChanged: (v) {
                    if (_mode != 1) return;
                    setState(() => _restSeconds = v.clamp(0, 300));
                  },
                ),
                _stepper(
                  key: const Key('hiit-rounds'),
                  label: l10n.hiitRounds,
                  value: _rounds,
                  theme: theme,
                  onChanged: (v) {
                    if (_mode != 1) return;
                    setState(() => _rounds = v.clamp(1, 60));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
