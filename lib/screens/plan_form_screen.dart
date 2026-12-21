import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../l10n/context_l10n.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../providers/plan_provider.dart';
import '../models/workout_plan.dart';
import '../models/muscle_group.dart';

import '../widgets/muscle_selector.dart';
import '../widgets/plan_form_components.dart';
import '../widgets/duration_picker.dart';
import '../theme/app_theme.dart';
import '../utils/rest_duration_format.dart';
import 'exercise_selection_screen.dart';
import '../theme/build_context_text_styles.dart';

/// 创建/编辑计划页面 - 3步流程
///
/// 第1步：选择训练部位
/// 第2步：选择训练动作
/// 第3步：确认组数和名称
class PlanFormScreen extends StatefulWidget {
  final WorkoutPlan? plan; // 编辑模式时传入

  const PlanFormScreen({super.key, this.plan});

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  late final PageController _pageController;
  final TextEditingController _nameController = TextEditingController();

  int _currentStep = 0;
  List<PrimaryMuscleGroup> _selectedMuscles = [];
  List<PlanExercise> _selectedExercises = [];
  int _defaultRestSeconds = 60;
  List<int?> _transitionRestSeconds = [];
  bool _syncWeekly = false;
  final Set<int> _weeklyDays = {};

  bool _isSaving = false;

  bool get isEditMode => widget.plan != null;

  /// 训练部位按已选动作的实际主部位汇总，避免选择状态漏项。
  List<PrimaryMuscleGroup> get _effectiveTargetMuscles {
    final muscles = <PrimaryMuscleGroup>{};
    for (final exercise in _selectedExercises) {
      final muscle = exercise.exercise?.primaryMuscle;
      if (muscle != null) muscles.add(muscle);
    }
    return muscles.isEmpty ? _selectedMuscles : muscles.toList();
  }

  @override
  void initState() {
    super.initState();

    // 编辑模式：初始化数据
    final editingPlan = widget.plan;
    if (isEditMode && editingPlan != null) {
      _selectedMuscles = List.from(editingPlan.targetMuscles);
      _selectedExercises = editingPlan.exercises.map((exercise) {
        if (exercise.targetSecondsPerSet == null &&
            (exercise.exercise?.isTimeBased ?? false) &&
            !exercise.isCardio) {
          return exercise.copyWith(targetSecondsPerSet: 60, targetReps: 1);
        }
        return exercise;
      }).toList();
      _nameController.text = editingPlan.name;
      _defaultRestSeconds = editingPlan.defaultRestSeconds;
      _transitionRestSeconds = List<int?>.from(
        editingPlan.transitionRestSeconds,
      );
      // 编辑模式默认跳到第3步（确认/微调）
      _currentStep = 2;
    }
    _pageController = PageController(initialPage: _currentStep);
    _normalizeTransitionRest();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _confirmClose();
        }
      },
      child: Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: l10n.pfCloseTooltip,
            icon: Icon(Icons.close, color: theme.textColor),
            onPressed: _confirmClose,
          ),
          title: Text(
            isEditMode ? l10n.pfEditTitle : l10n.pfCreateTitle,
            style: context.headlineLarge.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Column(
          children: [
            // 步骤指示器
            buildPlanFormStepIndicator(
              context,
              currentStep: _currentStep,
              isEditMode: isEditMode,
              onJumpToStep: _jumpToStep,
              theme: theme,
            ),

            // 内容
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(theme),
                  _buildStep2(theme),
                  _buildStep3(theme),
                ],
              ),
            ),

            // 底部按钮
            _buildBottomButton(theme),
          ],
        ),
      ),
    );
  }

  // ==================== 第1步：选择部位 ====================
  Widget _buildStep1(AppThemeData theme) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pfSelectMuscleHeading,
            style: context.headlineLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.pfSelectMuscleSubheading,
            style: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 24),
          MuscleSelector(
            selectedMuscles: _selectedMuscles,
            onSelectionChanged: (muscles) {
              setState(() {
                _selectedMuscles = muscles;
              });
            },
            showTitle: false,
          ),
          const SizedBox(height: 24),
          // 快速选择
          _buildQuickSelectButtons(theme),
        ],
      ),
    );
  }

  Widget _buildQuickSelectButtons(AppThemeData theme) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pfQuickSelect,
          style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickButton(l10n.pfQuickUpper, [
              PrimaryMuscleGroup.chest,
              PrimaryMuscleGroup.back,
              PrimaryMuscleGroup.shoulders,
              PrimaryMuscleGroup.arms,
            ], theme),
            _buildQuickButton(l10n.pfQuickLower, [
              PrimaryMuscleGroup.legs,
              PrimaryMuscleGroup.core,
            ], theme),
            _buildQuickButton(
              l10n.pfQuickFull,
              PrimaryMuscleGroup.values.toList(),
              theme,
            ),
          ],
        ),
      ],
    );
  }

  // ==================== 第2步：选择动作 ====================
  Widget _buildStep2(AppThemeData theme) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pfSelectExerciseHeading,
            style: context.headlineLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.pfSelectedMusclesLine(
              _selectedMuscles.isEmpty
                  ? l10n.pfNotSelected
                  : _selectedMuscles.map((m) => m.displayName).join(', '),
            ),
            style: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 24),

          // 已选动作摘要卡片
          if (_selectedExercises.isNotEmpty) ...[
            _buildSelectedSummaryCard(theme),
            const SizedBox(height: 16),
          ],

          // 选择动作入口按钮
          _buildSelectExerciseButton(theme),
        ],
      ),
    );
  }

  /// 已选动作摘要卡片
  Widget _buildSelectedSummaryCard(AppThemeData theme) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      decoration: BoxDecoration(
        color: theme.surfaceColorRaised,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: AppElevation.resting(theme.shadowColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.pfSelectedExercisesHeading,
                style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
              ),
              TextButton(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(l10n.pfClearSelectedTitle),
                      content: Text(l10n.pfClearSelectedBody),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l10n.widgetCancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            l10n.widgetClearAll,
                            style: TextStyle(color: theme.errorColor),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && mounted) {
                    setState(() => _selectedExercises.clear());
                  }
                },
                child: Text(
                  l10n.widgetClearAll,
                  style: context.labelLarge.copyWith(color: theme.accentColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedExercises.map((exercise) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedExercises.removeWhere(
                      (e) => e.exerciseId == exercise.exerciseId,
                    );
                    _normalizeTransitionRest();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        exercise.hasDetails
                            ? exercise.name
                            : '${exercise.name} ${l10n.pfNoDetailsSuffix}',
                        style: context.bodyMedium.copyWith(
                          fontSize: 13,
                          color: exercise.hasDetails
                              ? theme.textColor
                              : theme.secondaryTextColor.withValues(alpha: 0.7),
                          fontStyle: exercise.hasDetails
                              ? null
                              : FontStyle.italic,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.pfSetsSuffix(exercise.targetSets),
                        style: context.bodySmall,
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.close,
                        size: 14,
                        color: theme.secondaryTextColor,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// 选择动作入口按钮
  Widget _buildSelectExerciseButton(AppThemeData theme) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openExerciseSelection,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: theme.surfaceColorRaised,
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            border: Border.all(
              color: theme.accentColor.withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: AppElevation.resting(theme.shadowColor),
          ),
          child: Column(
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 40,
                color: theme.accentColor,
              ),
              const SizedBox(height: 8),
              Text(
                _selectedExercises.isEmpty
                    ? context.l10n.pfSelectExerciseHeading
                    : context.l10n.pfContinueAdding,
                style: context.titleLarge.copyWith(color: theme.accentColor),
              ),
              if (_selectedExercises.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  context.l10n.pfSelectedCountLine(_selectedExercises.length),
                  style: context.bodyMedium.copyWith(
                    fontSize: 13,
                    color: theme.secondaryTextColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickButton(
    String label,
    List<PrimaryMuscleGroup> muscles,
    AppThemeData theme,
  ) {
    final isSelected = muscles.every((m) => _selectedMuscles.contains(m));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final allSelected = muscles.every(
            (m) => _selectedMuscles.contains(m),
          );
          setState(() {
            if (allSelected) {
              // 全部已选 → 移除该组
              _selectedMuscles.removeWhere((m) => muscles.contains(m));
            } else {
              // 部分或未选 → 添加缺失的（合并，不替换）
              for (final m in muscles) {
                if (!_selectedMuscles.contains(m)) {
                  _selectedMuscles.add(m);
                }
              }
            }
          });
          if (mounted) {
            final l10n = context.l10n;
            final muscleNames = muscles.map((m) => m.displayName).join(', ');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  allSelected
                      ? l10n.pfQuickRemovedToast(muscleNames)
                      : l10n.pfQuickAddedToast(muscleNames),
                ),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.accentColor
                : theme.accentColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
            border: Border.all(
              color: isSelected
                  ? theme.accentColor
                  : theme.accentColor.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            label,
            style: context.labelLarge.copyWith(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? theme.onAccentColor : theme.accentColor,
            ),
          ),
        ),
      ),
    );
  }

  /// 打开动作选择页面
  Future<void> _openExerciseSelection() async {
    final result = await ExerciseSelectionScreen.show(
      context,
      selectedMuscles: _selectedMuscles,
      initialExercises: _selectedExercises,
    );

    if (result != null && mounted) {
      setState(() {
        _selectedExercises = result;
        _normalizeTransitionRest();
      });
    }
  }

  // ==================== 第3步：确认计划 ====================
  Widget _buildStep3(AppThemeData theme) {
    final l10n = context.l10n;
    // 力量动作按组估算（每组约2.5分钟）；有氧按时长或距离（约6分钟/公里）估算。
    // 有氧没有组×次数，不计入总组数。
    final totalSets = _selectedExercises
        .where((e) => !e.isCardio)
        .fold(0, (sum, e) => sum + e.effectiveSets);
    final cardioMinutes = _selectedExercises
        .where((e) => e.isCardio)
        .fold(
          0.0,
          (sum, e) =>
              sum +
              (e.isDistanceCardio
                  ? e.effectiveTargetDistanceMeters / 1000 * 6
                  : e.effectiveTargetDurationMinutes.toDouble()),
        );
    final estimatedDuration = (totalSets * 2.5 + cardioMinutes).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pfConfirmHeading,
            style: context.headlineLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),

          // 计划名称输入
          Text(
            l10n.pfPlanNameLabel,
            style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: theme.surfaceColorRaised,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              boxShadow: AppElevation.resting(theme.shadowColor),
            ),
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: l10n.pfPlanNameHint,
                hintStyle: context.bodyLarge.copyWith(
                  color: theme.secondaryTextColor,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              style: context.bodyLarge,
            ),
          ),
          const SizedBox(height: 24),

          // 计划摘要
          Container(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            decoration: BoxDecoration(
              color: theme.surfaceColorRaised,
              borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
              boxShadow: AppElevation.resting(theme.shadowColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.pfSummaryHeading,
                  style: context.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _buildSummaryRow(
                  l10n.pfSummaryMuscles,
                  _effectiveTargetMuscles.map((m) => m.displayName).join(', '),
                  theme,
                ),
                const Divider(height: 24),
                _buildSummaryRow(
                  l10n.pfSummaryExerciseCount,
                  l10n.pfExerciseCountValue(_selectedExercises.length),
                  theme,
                ),
                if (totalSets > 0) ...[
                  const Divider(height: 24),
                  _buildSummaryRow(
                    l10n.pfSummaryTotalSets,
                    l10n.pfTotalSetsValue(totalSets),
                    theme,
                  ),
                ],
                const Divider(height: 24),
                _buildSummaryRow(
                  l10n.pfSummaryDuration,
                  l10n.pfDurationValue(estimatedDuration),
                  theme,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.pfDurationFootnote,
            style: context.bodySmall.copyWith(
              fontSize: 12,
              color: theme.secondaryTextColor,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 24),

          // 计划默认休息（未单独设置的动作沿用此值）
          _buildDefaultRestCard(theme),
          const SizedBox(height: 20),
          _buildTransitionRestCard(theme),
          if (_selectedExercises.length >= 2) const SizedBox(height: 20),

          // 动作列表（可调整组数、单独设置每个动作的休息时长）
          Text(
            l10n.pfAdjustSetsHeading,
            style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: _selectedExercises.length * planFormExerciseItemExtent,
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: _selectedExercises.length,
              // onReorderItem 的 newIndex 已按移除项调整过（等价于旧
              // onReorder 里手动的 if (newIndex > oldIndex) newIndex--）。
              onReorderItem: (oldIndex, newIndex) {
                setState(() {
                  final item = _selectedExercises.removeAt(oldIndex);
                  _selectedExercises.insert(newIndex, item);
                  // 动作顺序变了，旧衔接索引不再对应；恢复为默认休息。
                  _normalizeTransitionRest();
                  _transitionRestSeconds = List<int?>.filled(
                    (_selectedExercises.length - 1).clamp(0, 1000),
                    null,
                  );
                });
              },
              itemBuilder: (context, index) {
                final exercise = _selectedExercises[index];
                return buildPlanFormExerciseSetItem(
                  context,
                  index: index,
                  planExercise: exercise,
                  theme: theme,
                  key: ValueKey(exercise.exerciseId),
                  defaultRestSeconds: _defaultRestSeconds,
                  onSetsChanged: (newSets) =>
                      _updateExerciseSets(index, newSets),
                  onRepsChanged: (newReps) =>
                      _updateExerciseReps(index, newReps),
                  onHoldSecondsChanged: (newSeconds) =>
                      _updateExerciseHoldSeconds(index, newSeconds),
                  onCardioDurationChanged: (newMinutes) =>
                      _updateExerciseDuration(index, newMinutes),
                  onCardioDistanceChanged: (newMeters) =>
                      _updateExerciseDistance(index, newMeters),
                  onRestPressed: () => _pickExerciseRest(index),
                  onRestReset: () => _clearExerciseRest(index),
                  onRemove: () => setState(() {
                    _selectedExercises.removeAt(index);
                    if (index < _transitionRestSeconds.length) {
                      _transitionRestSeconds.removeAt(index);
                    }
                    _normalizeTransitionRest();
                  }),
                );
              },
            ),
          ),
          if (!isEditMode) ...[
            const SizedBox(height: 24),
            Text(
              l10n.pfScheduleHeading,
              style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildScheduleChoice(true, theme, l10n),
                const SizedBox(width: 10),
                _buildScheduleChoice(false, theme, l10n),
              ],
            ),
            if (_syncWeekly) ...[
              const SizedBox(height: 12),
              Text(
                l10n.pfScheduleWeeklyDaysLabel,
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              _buildWeekdayChips(theme, l10n),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDefaultRestCard(AppThemeData theme) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('pf-default-rest'),
        onTap: _pickDefaultRest,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.surfaceColorRaised,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            boxShadow: AppElevation.resting(theme.shadowColor),
          ),
          child: Row(
            children: [
              Icon(Icons.timer_outlined, size: 20, color: theme.accentColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pfDefaultRestLabel,
                      style: context.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.pfDefaultRestHint,
                      style: context.bodySmall.copyWith(
                        color: theme.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRestDuration(l10n, _defaultRestSeconds),
                style: context.titleLarge.copyWith(
                  color: theme.accentColor,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right, size: 20, color: theme.accentColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, AppThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
        ),
        Text(value, style: context.labelLarge),
      ],
    );
  }

  void _updateExerciseSets(int index, int newSets) {
    setState(() {
      final exercise = _selectedExercises[index];
      _selectedExercises[index] = exercise.copyWith(customSets: newSets);
    });
  }

  void _updateExerciseReps(int index, int newReps) {
    setState(() {
      final exercise = _selectedExercises[index];
      _selectedExercises[index] = exercise.copyWith(targetReps: newReps);
    });
  }

  void _updateExerciseHoldSeconds(int index, int newSeconds) {
    setState(() {
      _selectedExercises[index] = _selectedExercises[index].copyWith(
        targetSecondsPerSet: newSeconds.clamp(5, 600),
      );
    });
  }

  void _updateExerciseDuration(int index, int newMinutes) {
    setState(() {
      final exercise = _selectedExercises[index];
      _selectedExercises[index] = exercise.copyWith(
        targetDurationMinutes: newMinutes.clamp(1, 600),
        targetDistanceMeters: null,
      );
    });
  }

  void _updateExerciseDistance(int index, double newMeters) {
    setState(() {
      final exercise = _selectedExercises[index];
      _selectedExercises[index] = exercise.copyWith(
        targetDistanceMeters: newMeters.clamp(100, 100000).toDouble(),
        targetDurationMinutes: null,
      );
    });
  }

  /// 编辑计划默认休息时长（未单独设置的动作沿用此值）。
  Future<void> _pickDefaultRest() async {
    final l10n = context.l10n;
    await DurationPicker.show(
      context,
      initialDurationSeconds: _defaultRestSeconds,
      title: l10n.pfDefaultRestPickerTitle,
      onDurationSelected: (seconds) {
        if (!mounted) return;
        setState(() => _defaultRestSeconds = seconds);
      },
    );
  }

  /// 编辑某个动作单独使用的休息时长（customRestSeconds）。
  Future<void> _pickExerciseRest(int index) async {
    final l10n = context.l10n;
    final exercise = _selectedExercises[index];
    await DurationPicker.show(
      context,
      initialDurationSeconds: exercise.customRestSeconds ?? _defaultRestSeconds,
      title: l10n.pfExerciseRestPickerTitle,
      onDurationSelected: (seconds) {
        if (!mounted) return;
        setState(() {
          _selectedExercises[index] = _selectedExercises[index].copyWith(
            customRestSeconds: seconds,
          );
        });
      },
    );
  }

  /// 清掉动作的自定义休息，恢复沿用计划默认值。
  void _clearExerciseRest(int index) {
    setState(() {
      _selectedExercises[index] = _selectedExercises[index].copyWith(
        customRestSeconds: null,
      );
    });
  }

  void _normalizeTransitionRest() {
    final needed = (_selectedExercises.length - 1).clamp(0, 1000);
    while (_transitionRestSeconds.length < needed) {
      _transitionRestSeconds.add(null);
    }
    if (_transitionRestSeconds.length > needed) {
      _transitionRestSeconds.removeRange(needed, _transitionRestSeconds.length);
    }
  }

  Future<void> _pickTransitionRest(int fromIndex) async {
    final l10n = context.l10n;
    final current = _transitionRestSeconds[fromIndex] ?? _defaultRestSeconds;
    await DurationPicker.show(
      context,
      initialDurationSeconds: current,
      title: l10n.pfTransitionRestPickTitle,
      onDurationSelected: (seconds) {
        if (!mounted) return;
        setState(() {
          if (fromIndex < _transitionRestSeconds.length) {
            _transitionRestSeconds[fromIndex] = seconds;
          }
        });
      },
    );
  }

  void _clearTransitionRest(int fromIndex) {
    setState(() {
      if (fromIndex < _transitionRestSeconds.length) {
        _transitionRestSeconds[fromIndex] = null;
      }
    });
  }

  Widget _buildTransitionRestCard(AppThemeData theme) {
    final l10n = context.l10n;
    if (_selectedExercises.length < 2) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pfTransitionRestHeading,
          style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.pfTransitionRestHint,
          style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < _selectedExercises.length - 1; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: theme.surfaceColorRaised,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                side: BorderSide(color: theme.dividerColor),
              ),
              child: ListTile(
                key: Key('pf-transition-rest-$i'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                title: Text(
                  '${_selectedExercises[i].name} → ${_selectedExercises[i + 1].name}',
                  style: context.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.textColor,
                  ),
                ),
                subtitle: Text(
                  formatRestDuration(
                    l10n,
                    _transitionRestSeconds[i] ?? _defaultRestSeconds,
                  ),
                  style: context.bodySmall.copyWith(
                    color: _transitionRestSeconds[i] == null
                        ? theme.secondaryTextColor
                        : theme.accentColor,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_transitionRestSeconds[i] != null)
                      IconButton(
                        key: Key('pf-transition-rest-reset-$i'),
                        tooltip: l10n.pfResetExerciseRest,
                        icon: Icon(
                          Icons.restart_alt_rounded,
                          color: theme.accentColor,
                          size: 20,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () => _clearTransitionRest(i),
                      ),
                    Icon(Icons.chevron_right, color: theme.secondaryTextColor),
                  ],
                ),
                onTap: () => _pickTransitionRest(i),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildScheduleChoice(
    bool weekly,
    AppThemeData theme,
    AppLocalizations l10n,
  ) {
    final selected = _syncWeekly == weekly;
    return Expanded(
      child: GestureDetector(
        key: Key(weekly ? 'pf-schedule-weekly' : 'pf-schedule-today'),
        onTap: () => setState(() {
          _syncWeekly = weekly;
          if (weekly && _weeklyDays.isEmpty) {
            _weeklyDays.add(DateTime.now().weekday);
          }
        }),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected
                ? theme.accentColor.withValues(alpha: 0.16)
                : theme.surfaceColorRaised,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: selected ? theme.accentColor : theme.dividerColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: selected
                        ? theme.accentColor
                        : theme.secondaryTextColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    weekly ? l10n.pfScheduleWeekly : l10n.pfScheduleToday,
                    style: context.labelLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? theme.accentColor : theme.textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                weekly ? l10n.pfScheduleWeeklyHint : l10n.pfScheduleTodayHint,
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekdayChips(AppThemeData theme, AppLocalizations l10n) {
    final labels = [
      l10n.aiDayNameMon,
      l10n.aiDayNameTue,
      l10n.aiDayNameWed,
      l10n.aiDayNameThu,
      l10n.aiDayNameFri,
      l10n.aiDayNameSat,
      l10n.aiDayNameSun,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < labels.length; i++)
          FilterChip(
            key: Key('pf-weekday-${i + 1}'),
            label: Text(labels[i]),
            selected: _weeklyDays.contains(i + 1),
            showCheckmark: false,
            selectedColor: theme.accentColor.withValues(alpha: 0.22),
            backgroundColor: theme.surfaceColorRaised,
            side: BorderSide(
              color: _weeklyDays.contains(i + 1)
                  ? theme.accentColor
                  : theme.dividerColor,
            ),
            labelStyle: TextStyle(
              color: _weeklyDays.contains(i + 1)
                  ? theme.accentColor
                  : theme.textColor,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) => setState(() {
              if (!_weeklyDays.add(i + 1)) _weeklyDays.remove(i + 1);
            }),
          ),
      ],
    );
  }

  Widget _buildBottomButton(AppThemeData theme) {
    final l10n = context.l10n;
    String buttonText;
    bool isEnabled;
    VoidCallback? onPressed;

    switch (_currentStep) {
      case 0:
        buttonText = l10n.pfNextSelectExercise;
        isEnabled = _selectedMuscles.isNotEmpty;
        onPressed = isEnabled ? _nextStep : null;
        break;
      case 1:
        buttonText = l10n.pfNextConfirm;
        isEnabled = _selectedExercises.isNotEmpty;
        onPressed = isEnabled ? _nextStep : null;
        break;
      case 2:
        buttonText = isEditMode ? l10n.pfSaveChanges : l10n.pfCreateTitle;
        isEnabled = _selectedExercises.isNotEmpty;
        onPressed = isEnabled ? _savePlan : null;
        break;
      default:
        buttonText = '';
        isEnabled = false;
        onPressed = null;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: Row(
          children: [
            // 上一步按钮（左側，仅当不是第一步时显示）
            if (_currentStep > 0) ...[
              OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.accentColor,
                  side: BorderSide(
                    color: theme.accentColor.withValues(alpha: 0.3),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                ),
                child: Text(
                  context.l10n.pfPreviousStep,
                  style: context.titleLarge.copyWith(fontSize: 15),
                ),
              ),
              const SizedBox(width: 12),
            ],
            // 下一步/保存按钮（右侧，占满剩余空间）
            Expanded(
              child: ElevatedButton(
                onPressed: _isSaving ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEnabled
                      ? theme.accentColor
                      : theme.textColor.withValues(alpha: 0.1),
                  foregroundColor: theme.onAccentColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.onAccentColor,
                          ),
                        ),
                      )
                    : Text(
                        buttonText,
                        style: context.titleLarge.copyWith(
                          color: isEnabled
                              ? theme.onAccentColor
                              : theme.secondaryTextColor,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < 2) {
      _jumpToStep(_currentStep + 1);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _jumpToStep(_currentStep - 1);
    }
  }

  /// 跳转到指定步骤（用于步骤指示器点击和上一步）
  void _jumpToStep(int step) {
    if (step < 0 || step > 2 || step == _currentStep) return;
    setState(() {
      _currentStep = step;
    });
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _savePlan() async {
    final l10n = context.l10n;
    var name = _nameController.text.trim();
    // 如果未输入名称，自动按训练部位命名
    if (name.isEmpty) {
      name = _selectedMuscles.map((m) => m.displayName).join(' + ');
      if (name.isEmpty) name = l10n.pfDefaultPlanName;
    }

    final planProvider = context.read<PlanProvider>();
    final weeklyDays = _weeklyDays.where((d) => d >= 1 && d <= 7).toList()
      ..sort();
    if (!isEditMode && _syncWeekly && weeklyDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pfScheduleSelectWeekdayRequired)),
      );
      return;
    }

    // 计算预估时长
    final estimatedDuration =
        (_selectedExercises.fold(0, (sum, e) => sum + e.effectiveSets) * 2.5)
            .round();

    setState(() => _isSaving = true);
    try {
      final editingPlan = widget.plan;
      if (isEditMode && editingPlan != null) {
        // 编辑模式
        final updatedPlan = editingPlan.copyWith(
          name: name,
          targetMuscles: _effectiveTargetMuscles,
          exercises: _selectedExercises,
          updatedAt: DateTime.now(),
          estimatedDuration: estimatedDuration,
          defaultRestSeconds: _defaultRestSeconds,
          transitionRestSeconds: List<int?>.from(_transitionRestSeconds),
        );
        await planProvider.updatePlan(updatedPlan);
      } else {
        // 创建模式
        final newPlan = WorkoutPlan(
          id: const Uuid().v4(),
          name: name,
          targetMuscles: _effectiveTargetMuscles,
          exercises: _selectedExercises,
          createdAt: DateTime.now(),
          estimatedDuration: estimatedDuration,
          defaultRestSeconds: _defaultRestSeconds,
          repeatWeekday: _syncWeekly ? weeklyDays.first : null,
          repeatWeekdays: _syncWeekly ? weeklyDays : const [],
          transitionRestSeconds: List<int?>.from(_transitionRestSeconds),
        );
        await planProvider.createPlan(newPlan);
        if (_syncWeekly) {
          await planProvider.scheduleWeeklyWeekdays(newPlan.id, weeklyDays);
        } else {
          final now = DateTime.now();
          await planProvider.assignPlanToDate(
            newPlan.id,
            DateTime(now.year, now.month, now.day),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        final theme = context.read<ThemeProvider>().currentTheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.pfSaveFailed(e.toString())),
            backgroundColor: theme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// 检查是否有未保存的更改
  Future<bool> _hasUnsavedChanges() async {
    // 编辑模式：与原始计划比较
    final original = widget.plan;
    if (isEditMode && original != null) {
      final nameChanged = _nameController.text.trim() != original.name;
      final musclesChanged = !listEquals(
        _selectedMuscles,
        original.targetMuscles,
      );
      final exercisesChanged = !listEquals(
        _selectedExercises,
        original.exercises,
      );
      final defaultRestChanged =
          _defaultRestSeconds != original.defaultRestSeconds;
      return nameChanged ||
          musclesChanged ||
          exercisesChanged ||
          defaultRestChanged;
    }
    // 创建模式：任何已输入数据都算未保存
    return _selectedMuscles.isNotEmpty ||
        _selectedExercises.isNotEmpty ||
        _nameController.text.trim().isNotEmpty;
  }

  /// 关闭前确认（有未保存更改时弹出对话框）
  Future<void> _confirmClose() async {
    if (!await _hasUnsavedChanges()) {
      if (mounted) Navigator.pop(context);
      return;
    }
    if (!mounted) return;
    final l10n = context.l10n;
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.pfDiscardTitle),
        content: Text(l10n.pfDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.pfKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.pfDiscard),
          ),
        ],
      ),
    );
    if (shouldDiscard == true && mounted) {
      Navigator.pop(context);
    }
  }
}
