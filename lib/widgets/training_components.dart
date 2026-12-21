// 训练页的进度条与工具函数（从 training_widget.dart 拆分）。
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/context_l10n.dart';
import '../providers/training_progress_provider.dart';
import '../providers/training_provider.dart';
import '../models/workout_record.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../utils/cardio_format.dart';
import 'plan_card.dart';

/// 计划模式下的紧凑进度条 + 下一个动作提示。
Widget buildTrainingCompactProgress(
  BuildContext context, {
  required TrainingProgressProvider progressProvider,
  required AppThemeData theme,
  required bool isPlanMode,
  List<WorkoutRecord> records = const [],
  VoidCallback? onReplaceExercise,
  VoidCallback? onSkipExercise,
}) {
  final currentExercise = progressProvider.currentExercise;
  if (currentExercise == null) return const SizedBox.shrink();

  // 计算下一个动作提示
  String? nextHint;
  if (isPlanMode && progressProvider.currentPlan != null) {
    final nextExercise = progressProvider.getNextExercise();
    if (nextExercise != null) {
      nextHint = context.l10n.trainingNextExercise(nextExercise.name);
    } else {
      nextHint = context.l10n.trainingNextDone;
    }
  }

  final isCardio = currentExercise.isCardio;
  final cardioTarget = isCardio
      ? formatCardioTarget(currentExercise, context.l10n)
      : null;
  final holdSeconds = currentExercise.targetSecondsPerSet;
  // 上次成绩：同一动作最近一次有重量/次数的记录。
  String? lastHint;
  if (!isCardio && records.isNotEmpty) {
    for (final record in records) {
      RecordedExercise? found;
      for (final e in record.exercises) {
        if (e.exerciseId == currentExercise.exerciseId) {
          found = e;
          break;
        }
      }
      final sets = found?.setsData;
      if (sets != null && sets.isNotEmpty) {
        final best = sets.reduce(
          (a, b) => (b.weight ?? 0) > (a.weight ?? 0) ? b : a,
        );
        final weight = best.weight ?? 0;
        final reps = best.reps ?? 0;
        final l10n = context.l10n;
        lastHint = weight > 0
            ? l10n.trainingLastBest(weight.toStringAsFixed(1), reps)
            : l10n.trainingLastBodyweight(reps);
        if (weight > 0 && sets.length >= currentExercise.effectiveSets) {
          lastHint = '$lastHint · ${l10n.trainingIncreaseHint}';
        }
        break;
      }
    }
  }
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        PlanProgressCompact(
          exerciseName: currentExercise.name,
          currentSet: isCardio
              ? (progressProvider.isCardioCompleted(currentExercise.exerciseId)
                    ? 1
                    : 0)
              : progressProvider.currentSetInExercise + 1,
          totalSets: isCardio ? 1 : currentExercise.effectiveSets,
          reps: isCardio || holdSeconds != null
              ? null
              : currentExercise.targetReps,
          summary: isCardio
              ? context.l10n.widgetProgressSummaryCardio(
                  currentExercise.name,
                  cardioTarget ?? '',
                )
              : holdSeconds != null
              ? context.l10n.widgetProgressSummaryHold(
                  currentExercise.name,
                  progressProvider.currentSetInExercise + 1,
                  currentExercise.effectiveSets,
                  holdSeconds,
                )
              : null,
          totalProgress: progressProvider.progressPercentage,
          trailing: (onReplaceExercise != null || onSkipExercise != null)
              ? PopupMenuButton<String>(
                  key: const Key('training-exercise-menu'),
                  tooltip: context.l10n.trainingExerciseMenu,
                  icon: Icon(Icons.more_horiz, color: theme.secondaryTextColor),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  itemBuilder: (context) => [
                    if (onReplaceExercise != null)
                      PopupMenuItem(
                        value: 'replace',
                        child: Text(context.l10n.trainingReplaceExercise),
                      ),
                    if (onSkipExercise != null)
                      PopupMenuItem(
                        value: 'skip',
                        child: Text(context.l10n.trainingSkipExercise),
                      ),
                  ],
                  onSelected: (value) {
                    if (value == 'replace') onReplaceExercise?.call();
                    if (value == 'skip') onSkipExercise?.call();
                  },
                )
              : null,
        ),
        if (nextHint != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(nextHint, style: context.bodySmall),
          ),
        if (lastHint != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 20, right: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history, size: 13, color: theme.accentColor),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    lastHint,
                    key: const Key('training-last-performance'),
                    style: context.bodySmall.copyWith(color: theme.accentColor),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// 运动中/休息中切换计划前确认——startPlan 会清空已有进度，误触不能直接丢掉整场训练。
///
/// 无进行中的训练直接放行；否则弹确认框，返回用户是否确认放弃当前进度。
Future<bool> confirmSwitchPlanWhileActive(
  BuildContext context,
  TrainingProvider training,
) async {
  if (!training.isExercising && !training.isResting) return true;
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.trainingSwitchPlanTitle),
      content: Text(l10n.trainingSwitchPlanBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.widgetCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            l10n.trainingSwitchPlanConfirm,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// 「X h Y min」时长格式化。
String formatTrainingHoursMinutes(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  if (minutes >= 60) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return mins > 0 ? '$hours h $mins min' : '$hours h';
  }
  return '$minutes min';
}

/// Map a save-workout exception to a short user-facing message.
///
/// The raw exception + stack trace are logged via [debugPrint] by the
/// caller; this function only decides what the user sees. Unknown failures
/// fall back to a generic retry prompt instead of leaking `error.toString()`.
String translateTrainingSaveError(Object e, AppLocalizations l10n) {
  final raw = e.toString().toLowerCase();
  if (raw.contains('database') ||
      raw.contains('sqlite') ||
      raw.contains('sqflite')) {
    return l10n.trainingSaveFailedDb;
  }
  if (raw.contains('filesystem') ||
      raw.contains('no space') ||
      raw.contains('disk') ||
      raw.contains('storage')) {
    return l10n.trainingSaveFailedStorage;
  }
  return l10n.trainingSaveFailedGeneric;
}
