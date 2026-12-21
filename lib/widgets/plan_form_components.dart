// 计划表单的步骤指示器与动作条目组件（从 plan_form_screen.dart 拆分）。
import 'package:flutter/material.dart';
import '../l10n/context_l10n.dart';
import '../models/muscle_group.dart';
import '../models/workout_plan.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../utils/dimensions.dart';
import '../utils/cardio_format.dart';
import '../utils/rest_duration_format.dart';

/// 计划编辑第 3 步动作条目的固定高度（含底部 8dp 间距）。
/// ReorderableListView 需要显式高度；条目里多了休息按钮后从 80 调到 108。
const double planFormExerciseItemExtent = 168;

Widget buildPlanFormStepIndicator(
  BuildContext context, {
  required int currentStep,
  required bool isEditMode,
  required void Function(int step) onJumpToStep,
  required AppThemeData theme,
}) {
  final l10n = context.l10n;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    child: Row(
      children: [
        _buildStepItem(
          context,
          1,
          l10n.pfStepSelectMuscle,
          currentStep >= 0,
          currentStep,
          isEditMode,
          onJumpToStep,
          theme,
        ),
        _buildStepLine(currentStep >= 1, theme),
        _buildStepItem(
          context,
          2,
          l10n.pfStepSelectExercise,
          currentStep >= 1,
          currentStep,
          isEditMode,
          onJumpToStep,
          theme,
        ),
        _buildStepLine(currentStep >= 2, theme),
        _buildStepItem(
          context,
          3,
          l10n.pfStepConfirm,
          currentStep >= 2,
          currentStep,
          isEditMode,
          onJumpToStep,
          theme,
        ),
      ],
    ),
  );
}

Widget _buildStepItem(
  BuildContext context,
  int number,
  String label,
  bool isActive,
  int currentStep,
  bool isEditMode,
  void Function(int step) onJumpToStep,
  AppThemeData theme,
) {
  // 步骤索引 = number - 1
  final stepIndex = number - 1;
  // 判断是否可点击：编辑模式全部可点击；创建模式只能回到已完成步骤
  final canTap = isEditMode || stepIndex < currentStep;

  return GestureDetector(
    onTap: canTap ? () => onJumpToStep(stepIndex) : null,
    child: Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive
                ? theme.accentColor
                : theme.textColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive && currentStep > number - 1
                ? Icon(Icons.check, color: theme.onAccentColor, size: 18)
                : Text(
                    '$number',
                    style: context.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? theme.onAccentColor
                          : theme.secondaryTextColor,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: context.bodySmall.copyWith(
            color: isActive ? theme.textColor : theme.secondaryTextColor,
          ),
        ),
      ],
    ),
  );
}

Widget _buildStepLine(bool isActive, AppThemeData theme) {
  return Expanded(
    child: Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 20),
      color: isActive
          ? theme.accentColor
          : theme.textColor.withValues(alpha: 0.1),
    ),
  );
}

Widget buildPlanFormExerciseSetItem(
  BuildContext context, {
  Key? key,
  required int index,
  required PlanExercise planExercise,
  required AppThemeData theme,
  required int defaultRestSeconds,
  required void Function(int newSets) onSetsChanged,
  required void Function(int newReps) onRepsChanged,
  void Function(int newSeconds)? onHoldSecondsChanged,
  required void Function(int newMinutes) onCardioDurationChanged,
  required void Function(double newMeters) onCardioDistanceChanged,
  required VoidCallback onRestPressed,
  required VoidCallback onRestReset,
  required VoidCallback onRemove,
}) {
  final l10n = context.l10n;
  final isCardio = planExercise.isCardio;
  return Container(
    key: key,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: theme.surfaceColorRaised,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      boxShadow: AppElevation.resting(theme.shadowColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // 拖拽手柄
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.drag_indicator,
                  color: theme.secondaryTextColor,
                  size: 20,
                ),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: context.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.accentColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    planExercise.hasDetails
                        ? planExercise.name
                        : '${planExercise.name} ${l10n.pfNoDetailsSuffix}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.labelLarge.copyWith(
                      color: planExercise.hasDetails
                          ? theme.textColor
                          : theme.secondaryTextColor.withValues(alpha: 0.7),
                      fontStyle: planExercise.hasDetails
                          ? null
                          : FontStyle.italic,
                    ),
                  ),
                  Text(
                    planExercise.exercise?.primaryMuscle.displayName ?? '',
                    style: context.bodySmall,
                  ),
                ],
              ),
            ),
            // 力量：组数调整 + 删除；有氧：只有删除（没有组×次数）。
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isCardio) ...[
                  IconButton(
                    tooltip: l10n.pfDecreaseSets,
                    onPressed: planExercise.effectiveSets > 1
                        ? () => onSetsChanged(planExercise.effectiveSets - 1)
                        : null,
                    icon: Icon(
                      Icons.remove_circle_outline,
                      color: planExercise.effectiveSets > 1
                          ? theme.accentColor
                          : theme.secondaryTextColor.withValues(alpha: 0.3),
                    ),
                    iconSize: 24,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Text(
                      '${planExercise.effectiveSets}',
                      style: context.headlineLarge.copyWith(fontSize: 18),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.pfIncreaseSets,
                    onPressed: planExercise.effectiveSets < 10
                        ? () => onSetsChanged(planExercise.effectiveSets + 1)
                        : null,
                    icon: Icon(
                      Icons.add_circle_outline,
                      color: planExercise.effectiveSets < 10
                          ? theme.accentColor
                          : theme.secondaryTextColor.withValues(alpha: 0.3),
                    ),
                    iconSize: 24,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                ],
                // 删除动作按钮
                IconButton(
                  tooltip: l10n.pfDeleteExercise,
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: theme.errorColor,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 2),
        if (isCardio)
          Padding(
            padding: const EdgeInsets.only(left: 68),
            child: _buildCardioTargetControl(
              context,
              planExercise: planExercise,
              theme: theme,
              onDurationChanged: onCardioDurationChanged,
              onDistanceChanged: onCardioDistanceChanged,
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(left: 68),
            child: _buildTargetRepsControl(
              context,
              planExercise: planExercise,
              theme: theme,
              onRepsChanged: onRepsChanged,
              onHoldSecondsChanged: onHoldSecondsChanged,
            ),
          ),
          const SizedBox(height: 4),
          // 休息入口单独占一行：窄屏（360dp）下也不会和组数/删除按钮挤在一起。
          Padding(
            padding: const EdgeInsets.only(left: 68),
            child: _buildExerciseRestControl(
              context,
              planExercise: planExercise,
              defaultRestSeconds: defaultRestSeconds,
              theme: theme,
              onRestPressed: onRestPressed,
              onRestReset: onRestReset,
            ),
          ),
        ],
      ],
    ),
  );
}

/// 有氧动作的计划目标：按距离型显示目标距离（步进 100 米），
/// 其余有氧显示目标时长（步进 1 分钟）。不出现组数/次数。
Widget _buildCardioTargetControl(
  BuildContext context, {
  required PlanExercise planExercise,
  required AppThemeData theme,
  required void Function(int newMinutes) onDurationChanged,
  required void Function(double newMeters) onDistanceChanged,
}) {
  final l10n = context.l10n;
  if (planExercise.isDistanceCardio) {
    final meters = planExercise.effectiveTargetDistanceMeters.round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.straighten, size: 16, color: theme.accentColor),
        const SizedBox(width: 4),
        Text(
          l10n.pfCardioDistanceLabel,
          style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
        ),
        const SizedBox(width: 2),
        IconButton(
          key: Key('pf-exercise-distance-decrease-${planExercise.exerciseId}'),
          tooltip: l10n.pfDecreaseCardioDistance,
          onPressed: meters > 100
              ? () => onDistanceChanged((meters - 100).toDouble())
              : null,
          icon: Icon(
            Icons.remove_circle_outline,
            color: meters > 100
                ? theme.accentColor
                : theme.secondaryTextColor.withValues(alpha: 0.3),
          ),
          iconSize: 22,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 62),
          alignment: Alignment.center,
          child: Text(
            formatCardioDistance(l10n, meters.toDouble()),
            key: Key('pf-exercise-distance-value-${planExercise.exerciseId}'),
            style: context.headlineLarge.copyWith(
              fontSize: 17,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        IconButton(
          key: Key('pf-exercise-distance-increase-${planExercise.exerciseId}'),
          tooltip: l10n.pfIncreaseCardioDistance,
          onPressed: meters < 100000
              ? () => onDistanceChanged((meters + 100).toDouble())
              : null,
          icon: Icon(
            Icons.add_circle_outline,
            color: meters < 100000
                ? theme.accentColor
                : theme.secondaryTextColor.withValues(alpha: 0.3),
          ),
          iconSize: 22,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }
  final minutes = planExercise.effectiveTargetDurationMinutes;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.timer_outlined, size: 16, color: theme.accentColor),
      const SizedBox(width: 4),
      Text(
        l10n.pfCardioDurationLabel,
        style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
      ),
      const SizedBox(width: 2),
      IconButton(
        key: Key('pf-exercise-duration-decrease-${planExercise.exerciseId}'),
        tooltip: l10n.pfDecreaseCardioDuration,
        onPressed: minutes > 1 ? () => onDurationChanged(minutes - 1) : null,
        icon: Icon(
          Icons.remove_circle_outline,
          color: minutes > 1
              ? theme.accentColor
              : theme.secondaryTextColor.withValues(alpha: 0.3),
        ),
        iconSize: 22,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
      Container(
        constraints: const BoxConstraints(minWidth: 62),
        alignment: Alignment.center,
        child: Text(
          l10n.unitMinutes(minutes),
          key: Key('pf-exercise-duration-value-${planExercise.exerciseId}'),
          style: context.headlineLarge.copyWith(
            fontSize: 17,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      IconButton(
        key: Key('pf-exercise-duration-increase-${planExercise.exerciseId}'),
        tooltip: l10n.pfIncreaseCardioDuration,
        onPressed: minutes < 600 ? () => onDurationChanged(minutes + 1) : null,
        icon: Icon(
          Icons.add_circle_outline,
          color: minutes < 600
              ? theme.accentColor
              : theme.secondaryTextColor.withValues(alpha: 0.3),
        ),
        iconSize: 22,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    ],
  );
}

/// 每组计划次数调整（1–100 次）。训练时按这个次数显示并自动记入每组记录。
Widget _buildTargetRepsControl(
  BuildContext context, {
  required PlanExercise planExercise,
  required AppThemeData theme,
  required void Function(int newReps) onRepsChanged,
  void Function(int newSeconds)? onHoldSecondsChanged,
}) {
  final l10n = context.l10n;
  final reps = planExercise.targetReps;
  final holdSeconds = planExercise.targetSecondsPerSet;
  if (holdSeconds != null) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.pfTargetSecondsLabel,
          style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
        ),
        const SizedBox(width: 8),
        IconButton(
          key: Key('pf-exercise-hold-decrease-${planExercise.exerciseId}'),
          tooltip: l10n.pfDecreaseReps,
          onPressed: holdSeconds > 5 && onHoldSecondsChanged != null
              ? () => onHoldSecondsChanged(holdSeconds - 5)
              : null,
          icon: Icon(
            Icons.remove_circle_outline,
            color: holdSeconds > 5
                ? theme.accentColor
                : theme.secondaryTextColor.withValues(alpha: 0.3),
          ),
          iconSize: 22,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        Text(
          l10n.unitSeconds(holdSeconds),
          key: Key('pf-exercise-hold-value-${planExercise.exerciseId}'),
          style: context.headlineLarge.copyWith(fontSize: 17),
        ),
        IconButton(
          key: Key('pf-exercise-hold-increase-${planExercise.exerciseId}'),
          tooltip: l10n.pfIncreaseReps,
          onPressed: holdSeconds < 600 && onHoldSecondsChanged != null
              ? () => onHoldSecondsChanged(holdSeconds + 5)
              : null,
          icon: Icon(
            Icons.add_circle_outline,
            color: holdSeconds < 600
                ? theme.accentColor
                : theme.secondaryTextColor.withValues(alpha: 0.3),
          ),
          iconSize: 22,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        l10n.pfTargetRepsLabel,
        style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
      ),
      const SizedBox(width: 4),
      IconButton(
        key: Key('pf-exercise-reps-decrease-${planExercise.exerciseId}'),
        tooltip: l10n.pfDecreaseReps,
        onPressed: reps > 1 ? () => onRepsChanged(reps - 1) : null,
        icon: Icon(
          Icons.remove_circle_outline,
          color: reps > 1
              ? theme.accentColor
              : theme.secondaryTextColor.withValues(alpha: 0.3),
        ),
        iconSize: 22,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
      Container(
        width: 36,
        alignment: Alignment.center,
        child: Text(
          '$reps',
          key: Key('pf-exercise-reps-value-${planExercise.exerciseId}'),
          style: context.headlineLarge.copyWith(
            fontSize: 18,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      IconButton(
        key: Key('pf-exercise-reps-increase-${planExercise.exerciseId}'),
        tooltip: l10n.pfIncreaseReps,
        onPressed: reps < 100 ? () => onRepsChanged(reps + 1) : null,
        icon: Icon(
          Icons.add_circle_outline,
          color: reps < 100
              ? theme.accentColor
              : theme.secondaryTextColor.withValues(alpha: 0.3),
        ),
        iconSize: 22,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    ],
  );
}

/// 动作条目里的休息时长入口：未单独设置显示「默认休息 X」，
/// 设过自定义显示「自定义休息 X」并在右侧给出恢复默认的清除按钮。
Widget _buildExerciseRestControl(
  BuildContext context, {
  required PlanExercise planExercise,
  required int defaultRestSeconds,
  required AppThemeData theme,
  required VoidCallback onRestPressed,
  required VoidCallback onRestReset,
}) {
  final l10n = context.l10n;
  final hasCustomRest = planExercise.hasCustomRest;
  final durationText = formatRestDuration(
    l10n,
    planExercise.customRestSeconds ?? defaultRestSeconds,
  );
  final label = hasCustomRest
      ? l10n.pfRestCustomValue(durationText)
      : l10n.pfRestFollowDefaultValue(durationText);
  final color = hasCustomRest ? theme.accentColor : theme.secondaryTextColor;

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: Tooltip(
          message: l10n.pfExerciseRestPickerTitle,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: Key('pf-exercise-rest-${planExercise.exerciseId}'),
              onTap: onRestPressed,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_outlined, size: 14, color: color),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodySmall.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      if (hasCustomRest)
        Tooltip(
          message: l10n.pfResetExerciseRest,
          child: InkWell(
            key: Key('pf-exercise-rest-reset-${planExercise.exerciseId}'),
            onTap: onRestReset,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.close,
                size: 14,
                color: theme.secondaryTextColor,
              ),
            ),
          ),
        ),
    ],
  );
}
