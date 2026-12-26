import 'package:flutter/material.dart';
// 计划详情弹窗（从 plan_screen.dart 拆分）。
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../l10n/app_localizations.dart';
import '../l10n/context_l10n.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../utils/cardio_format.dart';
import '../providers/training_progress_provider.dart';
import '../providers/training_provider.dart';
import '../providers/plan_provider.dart';
import '../models/workout_plan.dart';
import '../models/cardio_mode.dart';
import '../models/muscle_group.dart';
import '../widgets/fullscreen_image_viewer.dart';
import '../widgets/exercise_detail_sheet.dart';
import '../widgets/training_components.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../main.dart';

class PlanDetailSheet extends StatefulWidget {
  final WorkoutPlan plan;
  final VoidCallback onAddToDate;
  final VoidCallback? onDelete;

  const PlanDetailSheet({
    super.key,
    required this.plan,
    required this.onAddToDate,
    this.onDelete,
  });

  @override
  State<PlanDetailSheet> createState() => _PlanDetailSheetState();
}

class _PlanDetailSheetState extends State<PlanDetailSheet> {
  late WorkoutPlan plan;
  bool _rematching = false;
  String? _rematchFeedback;
  bool _rematchFailed = false;

  @override
  void initState() {
    super.initState();
    plan = widget.plan;
  }

  Future<void> _rematchExercises() async {
    if (_rematching) return;
    final l10n = context.l10n;
    final provider = context.read<PlanProvider>();
    final fallbackPlan = plan;
    setState(() {
      _rematching = true;
      _rematchFeedback = null;
      _rematchFailed = false;
    });
    // 先让转圈/「正在重新匹配…」绘制出来，再做匹配和落库；
    // 否则很快完成或同步抛错时，界面一帧都不会显示处理中状态。
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      final outcome = await provider.rematchUnmatchedExercises(
        fallbackPlan.id,
        fallbackPlan: fallbackPlan,
      );
      if (!mounted) return;
      if (outcome == null) {
        setState(() {
          _rematchFailed = true;
          _rematchFeedback = l10n.planRematchFailed;
        });
        return;
      }
      setState(() {
        plan = outcome.plan;
        _rematchFailed = outcome.matchedCount == 0;
        _rematchFeedback = outcome.matchedCount > 0
            ? l10n.planRematchSuccess(outcome.matchedCount)
            : l10n.planRematchNone;
      });
    } catch (e) {
      debugPrint('Rematch exercises failed: $e');
      if (mounted) {
        setState(() {
          _rematchFailed = true;
          _rematchFeedback = l10n.planRematchFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _rematching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final repeatWeekdays = plan.effectiveRepeatWeekdays;

    return Container(
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusSheet),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 拖动条
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusXxs),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 计划名称
            Text(
              plan.name,
              style: context.headlineLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            // 右上角删除按钮
            if (widget.onDelete != null)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onDelete!();
                  },
                  icon: Icon(Icons.delete_outline, color: theme.errorColor),
                  tooltip: l10n.planDeleteTitle,
                ),
              ),
            const SizedBox(height: 8),

            // 目标部位
            Text(
              l10n.planDetailTargetMuscles(
                localizedMuscleList(context, plan.effectiveTargetMuscles),
              ),
              style: context.bodyMedium.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            if (plan.exercises.any((exercise) => !exercise.hasDetails)) ...[
              const SizedBox(height: 6),
              OutlinedButton.icon(
                key: const Key('plan-rematch-button'),
                onPressed: _rematching ? null : _rematchExercises,
                icon: _rematching
                    ? const SizedBox(
                        key: Key('plan-rematch-progress'),
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  _rematching ? l10n.planRematching : l10n.planRematchAction,
                ),
              ),
            ],
            if (_rematchFeedback != null) ...[
              const SizedBox(height: 8),
              Container(
                key: const Key('plan-rematch-feedback'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: (_rematchFailed ? theme.errorColor : theme.accentColor)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color:
                        (_rematchFailed ? theme.errorColor : theme.accentColor)
                            .withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _rematchFailed
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 18,
                      color: _rematchFailed
                          ? theme.errorColor
                          : theme.accentColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _rematchFeedback!,
                        style: context.bodySmall.copyWith(
                          color: _rematchFailed
                              ? theme.errorColor
                              : theme.accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),

            if (repeatWeekdays.isNotEmpty) ...[
              Row(
                children: [
                  Icon(Icons.repeat, size: 16, color: theme.accentColor),
                  const SizedBox(width: 6),
                  Text(
                    l10n.planDetailWeeklyRepeat(
                      repeatWeekdays
                          .map((day) => _weekdayLabel(day, l10n))
                          .join(' / '),
                    ),
                    style: context.bodyMedium.copyWith(
                      color: theme.accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // 统计
            Row(
              children: [
                _buildStatItem(
                  context,
                  '${plan.exerciseCount}',
                  l10n.planDetailExerciseCountUnit,
                  theme,
                ),
                const SizedBox(width: 24),
                _buildStatItem(
                  context,
                  '${plan.totalSets}',
                  l10n.planDetailSetsUnit,
                  theme,
                ),
                const SizedBox(width: 24),
                _buildStatItem(
                  context,
                  '~${plan.estimatedDuration}',
                  l10n.planDetailMinutesUnit,
                  theme,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 动作列表
            Text(l10n.planDetailExerciseList, style: context.titleLarge),
            const SizedBox(height: 12),
            ...plan.exercises.asMap().entries.map((entry) {
              final index = entry.key;
              final planExercise = entry.value;
              final hasDetails = planExercise.hasDetails;
              final exercise = planExercise.exercise;
              final imageUrl = exercise?.imageUrl;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: hasDetails && exercise != null
                      ? () => ExerciseDetailSheet.show(
                          context,
                          exercise: exercise,
                          isSelected: false,
                          onToggle: () => Navigator.pop(context),
                          readOnly: true,
                        )
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: theme.textColor.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        // 缩略图或序号
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: hasDetails && imageUrl != null
                                ? () {
                                    final exercise = planExercise.exercise;
                                    final imageUrl = exercise?.imageUrl;
                                    if (exercise == null || imageUrl == null) {
                                      return;
                                    }
                                    if (exercise.images.isNotEmpty) {
                                      FullscreenImageViewer.showCarousel(
                                        context,
                                        images: exercise.images,
                                        initialIndex: 0,
                                        title: exercise.name,
                                      );
                                    } else {
                                      FullscreenImageViewer.show(
                                        context,
                                        imageUrl: imageUrl,
                                        title: exercise.name,
                                      );
                                    }
                                  }
                                : null,
                            customBorder: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusLg,
                              ),
                            ),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: hasDetails
                                    ? theme.accentColor.withValues(alpha: 0.1)
                                    : theme.textColor.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusLg,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusLg,
                                ),
                                child: hasDetails && imageUrl != null
                                    ? Hero(
                                        tag: imageUrl,
                                        child: CachedNetworkImage(
                                          imageUrl: imageUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Icon(
                                            Icons.fitness_center,
                                            color: theme.accentColor.withValues(
                                              alpha: 0.5,
                                            ),
                                            size: 22,
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Icon(
                                                Icons.fitness_center,
                                                color: theme.accentColor
                                                    .withValues(alpha: 0.5),
                                                size: 22,
                                              ),
                                        ),
                                      )
                                    : Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: context.labelLarge.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: hasDetails
                                                ? theme.accentColor
                                                : theme.secondaryTextColor
                                                      .withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 动作名称
                              Text(
                                hasDetails
                                    ? planExercise.name
                                    : '${planExercise.name} ${l10n.planDetailNoDetailsSuffix}',
                                style: context.bodyMedium.copyWith(
                                  fontSize: 15,
                                  color: hasDetails
                                      ? theme.textColor
                                      : theme.secondaryTextColor.withValues(
                                          alpha: 0.7,
                                        ),
                                  fontStyle: hasDetails
                                      ? null
                                      : FontStyle.italic,
                                ),
                              ),
                              // 肌肉标签和器材信息
                              if (hasDetails && exercise != null) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.accentColor.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppDimensions.radiusSm,
                                        ),
                                      ),
                                      child: Text(
                                        exercise.primaryMuscle.displayName,
                                        style: context.bodySmall.copyWith(
                                          fontSize: 11,
                                          color: theme.accentColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      exercise.equipmentDisplayName(l10n),
                                      style: context.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          planExercise.isCardio
                              ? (planExercise.isDistanceCardio
                                    ? l10n.planDetailCardioDistance(
                                        formatCardioTargetDistance(
                                          planExercise,
                                          l10n,
                                        ),
                                      )
                                    : l10n.planDetailCardioDuration(
                                        planExercise
                                            .effectiveTargetDurationMinutes,
                                      ))
                              : planExercise.targetSecondsPerSet != null
                              ? l10n.planDetailSetsSeconds(
                                  planExercise.effectiveSets,
                                  planExercise.targetSecondsPerSet!,
                                )
                              : l10n.planDetailSetsReps(
                                  planExercise.effectiveSets,
                                  planExercise.targetReps,
                                ),
                          style: context.bodyMedium.copyWith(
                            color: theme.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),

            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // 添加后关闭弹窗：既明确动作完成，也避免连点重复排期。
                      Navigator.pop(context);
                      widget.onAddToDate();
                    },
                    icon: Icon(Icons.calendar_today, color: theme.accentColor),
                    label: Text(
                      l10n.planDetailAddToCalendar,
                      style: context.bodyMedium.copyWith(
                        color: theme.accentColor,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: theme.accentColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusLg,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // 先捕获依赖，await 之后不再触碰已 pop 的 sheet context。
                      final training = context.read<TrainingProvider>();
                      final progress = context.read<TrainingProgressProvider>();
                      final navigator = Navigator.of(context);
                      final confirmed = await confirmSwitchPlanWhileActive(
                        context,
                        training,
                      );
                      if (!confirmed) return;
                      navigator.pop();
                      if (training.isExercising || training.isResting) {
                        training.resetWorkout();
                      }
                      progress.startPlan(plan);
                      final firstExercise = plan.exercises.isEmpty
                          ? null
                          : plan.exercises.first.exercise;
                      if (cardioModeForExercise(firstExercise) != null) {
                        progress.requestAutoStart();
                      }
                      MainNavigation.switchToTab(2);
                    },
                    icon: Icon(Icons.play_arrow, color: theme.onAccentColor),
                    label: Text(
                      l10n.planDetailStartTraining,
                      style: context.titleLarge.copyWith(
                        color: theme.onAccentColor,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.accentColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusLg,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String value,
    String label,
    AppThemeData theme,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: context.headlineLarge.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.accentColor,
          ),
        ),
        Text(label, style: context.bodySmall),
      ],
    );
  }
}

String _weekdayLabel(int weekday, AppLocalizations l10n) {
  switch (weekday) {
    case 1:
      return l10n.histWeekdayMon;
    case 2:
      return l10n.histWeekdayTue;
    case 3:
      return l10n.histWeekdayWed;
    case 4:
      return l10n.histWeekdayThu;
    case 5:
      return l10n.histWeekdayFri;
    case 6:
      return l10n.histWeekdaySat;
    case 7:
      return l10n.histWeekdaySun;
    default:
      return '';
  }
}
