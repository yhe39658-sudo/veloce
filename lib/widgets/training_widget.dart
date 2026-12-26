import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/context_l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/training_provider.dart';
import '../providers/check_in_provider.dart';
import '../utils/dimensions.dart';
import '../utils/cardio_format.dart';
import '../providers/plan_provider.dart';
import '../providers/training_progress_provider.dart';
import '../providers/record_provider.dart';
import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';
import '../services/workout_repository.dart';
import '../services/battery_optimization_service.dart';
import '../models/workout_plan.dart';
import '../models/cardio_mode.dart';
import '../models/run_record.dart';
import '../models/set_data.dart';
import '../models/workout_record.dart';
import '../models/exercise.dart';
import '../screens/running_screen.dart';
import '../screens/interval_timer_screen.dart';

import 'duration_picker.dart';
import 'glass_widgets.dart';
import 'animated_timer_widget.dart';
import 'completed_medal_display.dart';
import 'bulk_exercise_data_dialog.dart';
import '../theme/build_context_text_styles.dart';
import 'training_components.dart';
import 'hold_to_confirm_button.dart';
import 'training_rpe_dialog.dart';
import '../main.dart';

/// 训练主界面 - 极简设计
///
/// 布局：一屏显示，无需滚动
/// - 顶部标题 + 计划图标入口
/// - 极简进度行（计划模式）
/// - 中央计时器
/// - 状态徽章
/// - 按钮区域（主按钮在右侧）
typedef CardioScreenBuilder =
    Widget Function(CardioMode mode, {bool autoStart, bool returnResultOnSave});

class TrainingWidget extends StatefulWidget {
  /// 测试可注入假有氧模式页；生产缺省打开真实 RunningScreen。
  final CardioScreenBuilder? cardioScreenBuilder;

  const TrainingWidget({super.key, this.cardioScreenBuilder});

  @override
  State<TrainingWidget> createState() => _TrainingWidgetState();
}

class _TrainingWidgetState extends State<TrainingWidget>
    with WidgetsBindingObserver {
  bool _isPlanMode = false;
  WorkoutPlan? _selectedPlan;
  bool _detailedRecordingEnabled = false;
  // 计划入口角标：用户打开过一次计划选择后就不再提示。
  // 首帧先视为已读，等本地偏好加载后再显示，避免闪烁。
  bool _planSelectorOpened = true;
  bool _autoPlanCheckScheduled = false;
  bool _cardioLaunchInProgress = false;
  bool _cardioLaunchScheduled = false;
  int? _pendingRpe;
  String _pendingNote = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadLocalPrefs();
  }

  Future<void> _loadLocalPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _detailedRecordingEnabled = prefs.getBool('detailed_recording') ?? false;
      _planSelectorOpened = prefs.getBool('plan_selector_opened') ?? false;
    });
  }

  /// 打开过一次计划选择（无论是否选中）就记住，角标不再出现。
  void _markPlanSelectorOpened() {
    if (_planSelectorOpened) return;
    setState(() => _planSelectorOpened = true);
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setBool('plan_selector_opened', true),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final training = context.read<TrainingProvider>();
      if (training.isExercising || training.isResting) {
        training.refreshDuration();
      }
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final planProvider = context.watch<PlanProvider>();
    final progressProvider = context.watch<TrainingProgressProvider>();
    final checkInProvider = _checkInOrNull(context, listen: true);
    List<WorkoutRecord> recentRecords = const [];
    try {
      recentRecords = context.watch<RecordProvider>().records;
    } on ProviderNotFoundException {
      recentRecords = const [];
    }

    return Consumer<TrainingProvider>(
      builder: (context, training, child) {
        // 同步计划模式状态
        _isPlanMode = progressProvider.isPlanMode;
        _selectedPlan = progressProvider.currentPlan;
        _maybeAutoSelectTodayPlan(training, planProvider, progressProvider);
        _maybeHandlePendingAutoStart(training, progressProvider);
        _maybeScheduleCardioMode(training, progressProvider);

        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 顶部标题 + 计划图标
              _buildHeader(
                theme,
                planProvider,
                progressProvider,
                checkInProvider,
              ),

              // 极简进度行（计划模式下显示；完成态由奖牌收尾，进度行退场）
              if (_isPlanMode && _selectedPlan != null && !training.isCompleted)
                buildTrainingCompactProgress(
                  context,
                  progressProvider: progressProvider,
                  theme: theme,
                  isPlanMode: _isPlanMode,
                  records: recentRecords,
                  onReplaceExercise: () => _showReplaceExerciseSheet(
                    context,
                    progressProvider,
                    planProvider.exercises,
                  ),
                  onSkipExercise: () =>
                      _confirmSkipExercise(context, training, progressProvider),
                ),

              // 计时器 - 占用剩余空间
              Expanded(
                child: _buildMainContent(training, theme, progressProvider),
              ),

              // 今日排期提醒（空闲态且未进计划模式时显示）
              _buildTodayScheduleChip(
                training,
                theme,
                planProvider,
                progressProvider,
              ),

              // 状态徽章
              _buildStatusBadge(training, theme, progressProvider),

              if (training.isCompleted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: TextButton.icon(
                    key: const Key('training-completed-rpe'),
                    onPressed: () => _openTrainingRpeDialog(context, theme),
                    icon: const Icon(Icons.notes_rounded, size: 17),
                    label: Text(
                      _pendingRpe == null
                          ? context.l10n.trainingAddRpeNote
                          : context.l10n.trainingRpeSummary(
                              _pendingRpe!,
                              _pendingNote.isEmpty ? '—' : _pendingNote,
                            ),
                    ),
                  ),
                ),

              // 按钮区域
              _buildButtonArea(context, training, theme, progressProvider),

              // 底部导航栏空间
              SizedBox(height: AppDimensions.navBarTotalHeight),
            ],
          ),
        );
      },
    );
  }

  /// 计划详情「开始训练计划」对有氧专属模式发起的一次性自动开始。
  void _maybeHandlePendingAutoStart(
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) {
    if (!training.isIdle || !progressProvider.isPlanMode) return;
    if (!progressProvider.consumeAutoStartRequest()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final trainingNow = context.read<TrainingProvider>();
      final progressNow = context.read<TrainingProgressProvider>();
      if (!trainingNow.isIdle || !progressNow.isPlanMode) return;
      await _startExercise(context, trainingNow, progressNow);
    });
  }

  /// 有氧专属模式跟着当前动作走：训练一开始/轮到该动作时自动进入跑步/快走/游泳模式。
  /// 不再需要动作库或中央时钟的单独入口。
  void _maybeScheduleCardioMode(
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) {
    if (!_isPlanMode ||
        !training.isExercising ||
        _cardioLaunchInProgress ||
        _cardioLaunchScheduled) {
      return;
    }
    if (cardioModeForExercise(progressProvider.currentExercise?.exercise) ==
        null) {
      return;
    }
    _cardioLaunchScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _launchCardioMode());
  }

  Future<void> _launchCardioMode() async {
    _cardioLaunchScheduled = false;
    if (!mounted) return;
    final training = context.read<TrainingProvider>();
    final progress = context.read<TrainingProgressProvider>();
    if (!progress.isPlanMode || !training.isExercising) return;
    final mode = cardioModeForExercise(progress.currentExercise?.exercise);
    if (mode == null) return;
    _cardioLaunchInProgress = true;
    RunRecord? record;
    try {
      final page =
          widget.cardioScreenBuilder?.call(
            mode,
            autoStart: true,
            returnResultOnSave: true,
          ) ??
          RunningScreen(mode: mode, autoStart: true, returnResultOnSave: true);
      record = await Navigator.of(
        context,
      ).push<RunRecord>(MaterialPageRoute(builder: (_) => page));
    } finally {
      _cardioLaunchInProgress = false;
    }
    if (!mounted) return;
    if (record == null) {
      // 用户没保存就返回：把这次刚开始的计时退回空闲，计划动作仍停在原地。
      if (!training.isIdle) training.resetWorkout();
      return;
    }
    progress.completeCardio(
      durationSeconds: record.durationSeconds,
      distanceMeters: record.distanceMeters,
    );
    if (progress.isAllExercisesComplete) {
      training.endWorkout();
    } else {
      training.continueAfterCardio();
    }
  }

  /// 顶部标题 + 计划入口（文字+图标，与其他页右上角动作按钮一致）
  Widget _buildHeader(
    AppThemeData theme,
    PlanProvider planProvider,
    TrainingProgressProvider progressProvider,
    CheckInProvider? checkInProvider,
  ) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VELOCE',
                      style: context.labelLarge.copyWith(
                        fontSize: 10,
                        height: 1.0,
                        letterSpacing: 2.8,
                        fontWeight: FontWeight.w800,
                        color: theme.accentColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.navTimer,
                      style: context.headlineLarge.copyWith(
                        fontSize: 28,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: theme.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _buildHeaderIconButton(
                key: const Key('training-tools-button'),
                tooltip: l10n.toolsTitle,
                icon: Icons.tune_rounded,
                theme: theme,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const IntervalTimerScreen(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: !_planSelectorOpened,
                backgroundColor: theme.accentColor,
                smallSize: 8,
                child: _buildHeaderIconButton(
                  key: const Key('training-plan-button'),
                  tooltip: l10n.trainingPlanAction,
                  icon: Icons.playlist_add_check,
                  theme: theme,
                  highlighted: _isPlanMode,
                  onTap: () =>
                      _showPlanSelector(theme, planProvider, progressProvider),
                ),
              ),
            ],
          ),
          // 每日训练签到（手动点；点「开始运动」也会自动签）：
          // 放到标题下方的小状态条，不再挤占标题行。
          if (checkInProvider != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _buildCheckInButton(checkInProvider, theme),
            ),
        ],
      ),
    );
  }

  /// 顶栏图标按钮：工具与计划统一 44×44、同圆角/同描边/同高度基线。
  Widget _buildHeaderIconButton({
    required Key key,
    required String tooltip,
    required IconData icon,
    required AppThemeData theme,
    required VoidCallback onTap,
    bool highlighted = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        key: key,
        color: highlighted
            ? theme.accentColor.withValues(alpha: 0.18)
            : theme.surfaceColorRaised.withValues(alpha: 0.72),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          side: BorderSide(
            color: theme.accentColor.withValues(
              alpha: highlighted ? 0.48 : 0.2,
            ),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: theme.accentColor),
          ),
        ),
      ),
    );
  }

  CheckInProvider? _checkInOrNull(BuildContext context, {bool listen = false}) {
    try {
      return Provider.of<CheckInProvider>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  Widget _buildCheckInButton(CheckInProvider checkIn, AppThemeData theme) {
    final l10n = context.l10n;
    final checkedIn = checkIn.checkedInToday;
    return TextButton.icon(
      key: const Key('training-check-in-button'),
      onPressed: () => _onCheckInTap(checkIn),
      style: TextButton.styleFrom(
        backgroundColor: theme.surfaceColorRaised.withValues(alpha: 0.62),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      icon: Icon(
        checkedIn ? Icons.check_circle : Icons.event_available,
        size: 18,
        color: theme.accentColor,
      ),
      label: Text(
        checkedIn ? l10n.trainingCheckedIn : l10n.trainingCheckIn,
        style: context.labelLarge.copyWith(
          color: theme.accentColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _onCheckInTap(CheckInProvider checkIn) async {
    final l10n = context.l10n;
    if (checkIn.checkedInToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.trainingCheckInAlready(checkIn.streak)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final checkedIn = await checkIn.checkInToday(source: 'manual');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          checkedIn
              ? l10n.trainingCheckInSuccess(checkIn.streak)
              : l10n.trainingCheckInAlready(checkIn.streak),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 今天有排期且还没被用户取消过：直接进入计划模式，不用再点「今日计划」。
  void _maybeAutoSelectTodayPlan(
    TrainingProvider training,
    PlanProvider planProvider,
    TrainingProgressProvider progressProvider,
  ) {
    if (_autoPlanCheckScheduled ||
        !training.isIdle ||
        progressProvider.isPlanMode) {
      return;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (progressProvider.isAutoPlanDismissed(today)) return;
    if (planProvider.getPlansForDate(today).isEmpty) return;

    _autoPlanCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoPlanCheckScheduled = false;
      if (!mounted) return;
      final trainingNow = context.read<TrainingProvider>();
      final planNow = context.read<PlanProvider>();
      final progressNow = context.read<TrainingProgressProvider>();
      if (!trainingNow.isIdle || progressNow.isPlanMode) return;
      final todayNow = DateTime.now();
      final day = DateTime(todayNow.year, todayNow.month, todayNow.day);
      if (progressNow.isAutoPlanDismissed(day)) return;
      final todayPlans = planNow.getPlansForDate(day);
      if (todayPlans.isEmpty) return;
      progressNow.startPlan(todayPlans.first);
    });
  }

  /// 极简进度行
  /// 主内容区域 - 计时器
  Widget _buildMainContent(
    TrainingProvider training,
    AppThemeData theme,
    TrainingProgressProvider progressProvider,
  ) {
    // 计时环尺寸默认按屏宽算；矮屏（如 18:9）剩余高度不够时按高度收缩，
    // 否则圆会上下溢出，压住标题和下方控件。
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = _fittedTimerSize(constraints.maxHeight);
        return Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 计时盘后面的一团橙光，让深色背景不只是一块死黑。
              IgnorePointer(
                child: Container(
                  width: size * 0.92,
                  height: size * 0.92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.accentColor.withValues(
                          alpha: training.isCompleted ? 0.08 : 0.10,
                        ),
                        blurRadius: 70,
                        spreadRadius: 16,
                      ),
                    ],
                  ),
                ),
              ),
              _buildTimerDisplay(training, theme, size, progressProvider),
            ],
          ),
        );
      },
    );
  }

  bool _isCurrentCardio(TrainingProgressProvider progressProvider) {
    return _isPlanMode && (progressProvider.currentExercise?.isCardio ?? false);
  }

  /// 可用高度内放得下的计时环尺寸。
  ///
  /// 画笔以盒子宽度为直径画圆，呼吸动画峰值再放大 1.5%，所以直径要留出
  /// 这点余量；高度无界时退回按屏宽算。
  double _fittedTimerSize(double maxHeight) {
    final byWidth = AppDimensions.timerSize(context);
    if (!maxHeight.isFinite) return byWidth;
    return min(byWidth, maxHeight / 1.015);
  }

  /// 计时器显示 — 完成状态使用奖牌动画
  Widget _buildTimerDisplay(
    TrainingProvider training,
    AppThemeData theme,
    double size,
    TrainingProgressProvider progressProvider,
  ) {
    // 完成状态： 奖牌变形动画
    // 奖牌圆盘直径 = timerSize（与计时器圆环等大），
    // SVG 的缎带/花环会溢出 SizedBox 但通过 Clip.none 显示。
    if (training.isCompleted) {
      return Center(
        child: CompletedMedalDisplay(
          sessionDuration: training.sessionDuration,
          theme: theme,
          size: size,
          setsCount: progressProvider.totalCompletedSets,
          onShare: () =>
              _shareWorkoutSummary(context, training, progressProvider),
        ),
      );
    }

    // 休息结束：停在结束界面等待长按确认，不自动回到运动中。
    if (training.isRestEnded) {
      return Center(
        child: AnimatedTimerDisplay(
          seconds: 0,
          label: context.l10n.trainingRestEnded,
          theme: theme,
          size: size,
          sessionDuration: training.sessionDuration,
          countdownProgress: 0,
        ),
      );
    }

    // 长按确认后的 3-2-1 预备倒数。
    if (training.isPreparing) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${training.prepareRemaining}',
              key: const Key('training-prepare-count'),
              style: TextStyle(
                fontSize: size * 0.46,
                height: 1,
                fontFamily: 'Rajdhani',
                fontWeight: FontWeight.w700,
                color: theme.accentColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.trainingPrepareCountdown,
              style: context.titleLarge.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
          ],
        ),
      );
    }

    final cardioExercise = progressProvider.currentExercise;
    final currentIsCardio =
        _isPlanMode && cardioExercise != null && cardioExercise.isCardio;

    // 有氧空闲：不显示休息倒计时，显示计划目标（时长或距离）。
    if (currentIsCardio && training.isIdle) {
      final l10n = context.l10n;
      return Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.35, -0.45),
              colors: [
                Color.lerp(theme.surfaceColorRaised, theme.accentColor, 0.14)!,
                theme.surfaceColor,
                theme.primaryColor,
              ],
              stops: const [0.0, 0.56, 1.0],
            ),
            border: Border.all(
              color: theme.accentColor.withValues(alpha: 0.45),
              width: 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: theme.accentColor.withValues(alpha: 0.10),
                blurRadius: 38,
                spreadRadius: 3,
              ),
            ],
          ),
          padding: EdgeInsets.all(size * 0.13),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                cardioExercise.isDistanceCardio
                    ? Icons.route_rounded
                    : Icons.timer_outlined,
                color: theme.accentColor,
                size: size * 0.17,
              ),
              SizedBox(height: size * 0.05),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatCardioTarget(cardioExercise, l10n),
                  style: context.headlineLarge.copyWith(
                    color: theme.textColor,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.trainingCardioTarget,
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 有氧进行中/暂停：显示本次有氧的计时。
    if (currentIsCardio &&
        (training.isExercising || training.isExercisePaused)) {
      return Center(
        child: AnimatedTimerDisplay(
          seconds: training.exerciseTime,
          label: training.isExercisePaused
              ? context.l10n.trainingCardioPaused
              : context.l10n.trainingCardioInProgress,
          theme: theme,
          size: size,
          sessionDuration: training.sessionDuration,
          countdownProgress: 1.0,
        ),
      );
    }

    // 休息状态：外环正计时 + 内环虚线倒计时
    if (training.isResting) {
      return Center(
        child: AnimatedTimerDisplay(
          seconds: training.restRemaining,
          label: context.l10n.trainingRestCountdown,
          theme: theme,
          size: size,
          sessionDuration: training.sessionDuration,
          countdownProgress: training.restDuration > 0
              ? training.restRemaining / training.restDuration
              : 0,
        ),
      );
    }

    // 运动中或暂停：外环正计时 + 内环满段
    if (training.isExercising || training.isExercisePaused) {
      return Center(
        child: AnimatedTimerDisplay(
          seconds: training.sessionDuration,
          label: context.l10n.trainingExercising,
          theme: theme,
          size: size,
          sessionDuration: training.sessionDuration,
          countdownProgress: 1.0,
        ),
      );
    }

    // 空闲状态：空外环 + 内环满段
    // 计划模式显示当前（第一个）动作的有效休息时长：动作自定义值优先，
    // 没单独设才用计划默认值；自由模式仍是全局休息设置。
    final plan = progressProvider.currentPlan;
    final planExercise = progressProvider.currentExercise;
    final idleRestSeconds = _isPlanMode && plan != null && planExercise != null
        ? plan.restSecondsFor(planExercise)
        : training.restDuration;
    return Center(
      child: AnimatedTimerDisplay(
        seconds: idleRestSeconds,
        label: context.l10n.trainingRestDuration,
        theme: theme,
        size: size,
        sessionDuration: 0,
        countdownProgress: 1.0,
      ),
    );
  }

  /// 今日排期 chip：日历排了计划的当天，空闲态一键载入，不用来回切页。
  Widget _buildTodayScheduleChip(
    TrainingProvider training,
    AppThemeData theme,
    PlanProvider planProvider,
    TrainingProgressProvider progressProvider,
  ) {
    if (!training.isIdle || _isPlanMode) return const SizedBox.shrink();
    final now = DateTime.now();
    final todayPlans = planProvider.getPlansForDate(
      DateTime(now.year, now.month, now.day),
    );
    if (todayPlans.isEmpty) return const SizedBox.shrink();
    final plan = todayPlans.first;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => progressProvider.startPlan(plan),
            borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: theme.accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: theme.accentColor,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      context.l10n.trainingTodayPlan(plan.name),
                      style: context.labelLarge.copyWith(
                        color: theme.accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 18, color: theme.accentColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openTrainingRpeDialog(
    BuildContext context,
    AppThemeData theme,
  ) async {
    final result = await showTrainingRpeDialog(
      context,
      theme: theme,
      l10n: context.l10n,
      initialRpe: _pendingRpe,
      initialNote: _pendingNote,
    );
    if (result != null && mounted) {
      setState(() {
        _pendingRpe = result.rpe;
        _pendingNote = result.note;
      });
    }
  }

  Future<void> _shareWorkoutSummary(
    BuildContext context,
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) async {
    final l10n = context.l10n;
    final plan = progressProvider.currentPlan;
    final lines = <String>[
      'VELOCE',
      if (plan != null) plan.name,
      l10n.trainingSavedDuration(training.sessionDurationFormatted),
      l10n.trainingSetCount(progressProvider.totalCompletedSets),
      if (_pendingRpe != null)
        l10n.trainingRpeSummary(
          _pendingRpe!,
          _pendingNote.isEmpty ? '—' : _pendingNote,
        ),
    ];
    await Share.share(lines.join('\n'), subject: l10n.completedShareSubject);
  }

  Future<void> _confirmSkipExercise(
    BuildContext context,
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) async {
    if (!training.isExercising && !training.isExercisePaused) return;
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trainingSkipExerciseConfirmTitle),
        content: Text(l10n.trainingSkipExerciseConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.widgetCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.trainingSkipExercise),
          ),
        ],
      ),
    );
    if (ok != true) return;
    progressProvider.skipCurrentExercise();
    if (progressProvider.isAllExercisesComplete) {
      training.endWorkout();
    }
  }

  Future<void> _showReplaceExerciseSheet(
    BuildContext context,
    TrainingProgressProvider progressProvider,
    List<Exercise> exercises,
  ) async {
    final l10n = context.l10n;
    final theme = context.read<ThemeProvider>().currentTheme;
    final current = progressProvider.currentExercise;
    if (current == null) return;
    final options = exercises.where((e) => e.id != current.exerciseId).toList();
    if (options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.trainingNoAlternativeExercise)),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surfaceColor,
      builder: (sheetContext) => SafeArea(
        child: DraggableScrollableSheet(
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, controller) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppDimensions.screenPadding),
                child: Text(
                  l10n.trainingReplaceExercise,
                  style: context.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final exercise = options[index];
                    return ListTile(
                      title: Text(
                        exercise.name,
                        style: TextStyle(color: theme.textColor),
                      ),
                      subtitle: Text(exercise.nameEn, style: context.bodySmall),
                      onTap: () {
                        progressProvider.replaceCurrentExercise(exercise);
                        Navigator.pop(sheetContext);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 状态徽章
  Widget _buildStatusBadge(
    TrainingProvider training,
    AppThemeData theme,
    TrainingProgressProvider progressProvider,
  ) {
    // 完成态改由 CompletedMedalDisplay 的橙焰玻璃结果卡统一展示，
    // 不再在下方堆叠重复徽章。
    if (training.isCompleted) return const SizedBox(height: 8);

    Color color;
    String text;
    IconData icon;

    if (training.isExercising) {
      color = theme.progressRingColor;
      final exercise = progressProvider.currentExercise;
      if (_isPlanMode && exercise != null && exercise.isCardio) {
        text = context.l10n.trainingCardioInProgress;
        icon = Icons.directions_run;
      } else if (_isPlanMode && exercise != null) {
        text = context.l10n.trainingExerciseProgress(
          exercise.name,
          progressProvider.currentSetInExercise + 1,
        );
      } else {
        text = context.l10n.trainingSetExercising(training.currentSet);
      }
      icon = Icons.fitness_center;
    } else if (training.isResting) {
      color = theme.progressRingColor;
      final exercise = progressProvider.currentExercise;
      if (_isPlanMode && exercise != null && exercise.isCardio) {
        text = context.l10n.trainingRestCountdown;
        icon = Icons.self_improvement;
      } else if (_isPlanMode && exercise != null) {
        text = context.l10n.trainingExerciseRest(
          exercise.name,
          progressProvider.currentSetInExercise,
        );
      } else {
        text = context.l10n.trainingSetRest(training.currentSet);
      }
      icon = Icons.self_improvement;
    } else if (training.isRestEnded) {
      color = theme.progressRingColor;
      text = context.l10n.trainingRestEnded;
      icon = Icons.alarm_on_rounded;
    } else if (training.isPreparing) {
      color = theme.progressRingColor;
      text = context.l10n.trainingPrepareCountdown;
      icon = Icons.timer_outlined;
    } else if (training.isCompleted) {
      color = theme.progressRingColor;
      text = context.l10n.trainingCompleted;
      icon = Icons.emoji_events;
    } else if (training.isExercisePaused) {
      color = theme.progressRingColor;
      final exercise = progressProvider.currentExercise;
      if (_isPlanMode && exercise != null && exercise.isCardio) {
        text = context.l10n.trainingCardioPaused;
        icon = Icons.pause_circle_outline;
      } else {
        text = context.l10n.trainingSetPaused(training.currentSet);
        icon = Icons.pause_circle_outline;
      }
    } else {
      color = theme.secondaryTextColor;
      final selectedPlan = _selectedPlan;
      if (_isPlanMode && selectedPlan != null) {
        text = context.l10n.trainingPlanReady(selectedPlan.name);
      } else {
        text = context.l10n.trainingReady;
      }
      icon = Icons.play_circle_outline;
    }

    // 完成状态：训练完成 + 组数 + 总时长 三徽章一行
    if (training.isCompleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StatusBadge(
              text: context.l10n.trainingCompleted,
              color: theme.progressRingColor,
              icon: Icons.emoji_events,
            ),
            const SizedBox(width: 10),
            if (progressProvider.totalCompletedSets > 0) ...[
              const SizedBox(width: 10),
              StatusBadge(
                text: context.l10n.trainingSetCount(
                  progressProvider.totalCompletedSets,
                ),
                color: theme.progressRingColor,
                icon: Icons.fitness_center,
              ),
            ],
            const SizedBox(width: 10),
            StatusBadge(
              text: _formatTime(training.sessionDuration),
              color: theme.progressRingColor,
              icon: Icons.timer_outlined,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: StatusBadge(text: text, color: color, icon: icon),
    );
  }

  /// 按钮区域 - 主按钮在右侧
  Widget _buildButtonArea(
    BuildContext context,
    TrainingProvider training,
    AppThemeData theme,
    TrainingProgressProvider progressProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.screenPadding,
      ),
      child: _buildButtonsForState(context, training, theme, progressProvider),
    );
  }

  /// 开始运动。先申请通知权限——权限必须在用户触发对应功能时申请
  /// （应用商店上架要求），所以放在这里而不是启动阶段；拒绝或出错都照常开始。
  Future<void> _startExercise(
    BuildContext context,
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) async {
    await training.requestNotificationPermission();
    await training.requestExactAlarmPermission();
    // 系统权限弹窗期间页面可能已被销毁。
    if (!context.mounted) return;

    training.startExercise();
    await _maybeRequestBatteryWhitelistOnce();
    if (!context.mounted) return;
    // 每天点「开始运动」自动完成当天训练签到（失败不阻止训练）。
    final checkIn = _checkInOrNull(context);
    if (checkIn != null) {
      await checkIn.checkInToday(source: 'auto');
    }
    final selectedPlan = _selectedPlan;
    if (_isPlanMode &&
        selectedPlan != null &&
        progressProvider.startTime == null) {
      progressProvider.startPlan(selectedPlan);
    }
  }

  /// 首次开始训练时顺手引导电池优化白名单；用户拒绝也不阻塞训练。
  Future<void> _maybeRequestBatteryWhitelistOnce() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('rest_battery_prompt_seen') ?? false) return;
      final ignored =
          await BatteryOptimizationService.isIgnoringBatteryOptimizations();
      if (ignored) return;
      await prefs.setBool('rest_battery_prompt_seen', true);
      await BatteryOptimizationService.requestIgnoreBatteryOptimizations();
    } catch (e) {
      debugPrint('Battery whitelist prompt skipped: $e');
    }
  }

  /// 结束当前有氧动作。按距离型先弹框记录本次距离（可选公里/米），
  /// 再保存本次时长+距离；按时长型直接保存时长。没有组数/次数。
  Future<void> _finishCardio(
    BuildContext context,
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) async {
    if (!_isCurrentCardio(progressProvider)) return;
    final planExercise = progressProvider.currentExercise;
    if (planExercise == null) return;
    final durationSeconds = training.exerciseTime;
    double? distanceMeters;
    if (planExercise.isDistanceCardio) {
      distanceMeters = await _showCardioDistanceDialog(
        context,
        planExercise,
        durationSeconds,
      );
      if (distanceMeters == null || !context.mounted) return;
    }
    progressProvider.completeCardio(
      durationSeconds: durationSeconds,
      distanceMeters: distanceMeters,
    );
    if (progressProvider.isAllExercisesComplete) {
      training.endWorkout();
    } else {
      training.continueAfterCardio();
    }
  }

  /// 距离录入对话框：支持「公里 / 米」切换，显示本次已计时时长与目标距离。
  Future<double?> _showCardioDistanceDialog(
    BuildContext context,
    PlanExercise planExercise,
    int durationSeconds,
  ) async {
    return showDialog<double>(
      context: context,
      builder: (_) => _CardioDistanceDialog(
        planExercise: planExercise,
        durationSeconds: durationSeconds,
      ),
    );
  }

  /// 根据状态构建按钮
  Widget _buildButtonsForState(
    BuildContext context,
    TrainingProvider training,
    AppThemeData theme,
    TrainingProgressProvider progressProvider,
  ) {
    // 空闲状态：设置按钮 | 开始(主按钮)
    if (training.isIdle) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 计划模式的休息时长由计划编辑决定（每个动作可单独覆盖），
          // 训练页的全局休息选择器只在自由训练时出现，避免改了不生效。
          if (!_isPlanMode) ...[
            CircularControlButton(
              icon: Icons.timer_outlined,
              semanticLabel: context.l10n.trainingRestDuration,
              onPressed: () => _showDurationPicker(context, training),
            ),
            const SizedBox(width: 16),
          ],
          PrimaryActionButton(
            label: context.l10n.trainingStartExercise,
            icon: Icons.play_arrow_rounded,
            onPressed: () =>
                _startExercise(context, training, progressProvider),
          ),
        ],
      );
    }

    // 运动中：暂停 + 结束 | 休息(主按钮)
    if (training.isExercising) {
      if (_isCurrentCardio(progressProvider)) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularControlButton(
              icon: Icons.pause,
              semanticLabel: context.l10n.semanticPause,
              onPressed: training.pauseExercise,
            ),
            const SizedBox(width: 16),
            PrimaryActionButton(
              label: context.l10n.trainingFinishCardio,
              icon: Icons.flag_rounded,
              onPressed: () =>
                  _finishCardio(context, training, progressProvider),
            ),
          ],
        );
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularControlButton(
            icon: Icons.pause,
            semanticLabel: context.l10n.semanticPause,
            onPressed: training.pauseExercise,
          ),
          const SizedBox(width: 12),
          CircularControlButton(
            icon: Icons.stop,
            iconColor: theme.errorColor,
            semanticLabel: context.l10n.semanticEndWorkout,
            onPressed: () {
              if (_isPlanMode) {
                progressProvider.completeSet();
              }
              training.endWorkout();
            },
          ),
          const SizedBox(width: 16),
          PrimaryActionButton(
            label: context.l10n.trainingRest,
            icon: Icons.self_improvement,
            onPressed: () {
              if (_isPlanMode) {
                // 在 completeSet 之前捕获当前动作和组号（刚完成的）
                final completedExercise = progressProvider.currentExercise;
                final completedIndex = progressProvider.currentExerciseIndex;
                final isLastSet =
                    completedExercise != null &&
                    progressProvider.currentSetInExercise + 1 >=
                        completedExercise.effectiveSets;
                // 休息时长也必须在 completeSet 之前取：最后一组完成后
                // currentExercise 会切到下一个动作，但这次休息属于刚完成的动作。
                final plan = progressProvider.currentPlan;
                final restSeconds = plan != null && completedExercise != null
                    ? plan.restSecondsFor(completedExercise)
                    : training.restDuration;

                progressProvider.completeSet();

                if (progressProvider.isAllExercisesComplete) {
                  // 最后一组：次数已按计划自动记下，直接结束训练（不开始休息）。
                  training.endWorkout();
                  return;
                }
                // 同一动作的组间休息保持原规则；做完该动作最后一组、
                // 切换到下一动作前，用「动作之间的休息」（未单独设则默认）。
                final effectiveRest = isLastSet && plan != null
                    ? plan.transitionRestSecondsFor(completedIndex)
                    : restSeconds;
                training.startRest(durationSeconds: effectiveRest);
              } else {
                training.startRest();
              }
            },
          ),
        ],
      );
    }

    // 暂停：结束 | 继续(主按钮)
    if (training.isExercisePaused) {
      if (_isCurrentCardio(progressProvider)) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularControlButton(
              icon: Icons.flag_rounded,
              semanticLabel: context.l10n.trainingFinishCardio,
              onPressed: () =>
                  _finishCardio(context, training, progressProvider),
            ),
            const SizedBox(width: 16),
            PrimaryActionButton(
              label: context.l10n.trainingContinue,
              icon: Icons.play_arrow,
              onPressed: training.resumeFromPause,
            ),
          ],
        );
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularControlButton(
            icon: Icons.stop,
            iconColor: theme.errorColor,
            semanticLabel: context.l10n.semanticEndWorkout,
            onPressed: () {
              if (_isPlanMode) {
                progressProvider.completeSet();
              }
              training.endWorkout();
            },
          ),
          const SizedBox(width: 16),
          PrimaryActionButton(
            label: context.l10n.trainingContinue,
            icon: Icons.play_arrow,
            onPressed: training.resumeFromPause,
          ),
        ],
      );
    }

    // 休息中：跳过休息(主按钮，居中)
    if (training.isResting) {
      return PrimaryActionButton(
        label: context.l10n.trainingSkipRest,
        icon: Icons.skip_next,
        onPressed: training.skipRest,
      );
    }

    if (training.isRestEnded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HoldToConfirmButton(
            label: context.l10n.trainingRestEnded,
            hint: context.l10n.trainingRestEndedHint,
            onConfirmed: training.confirmRestEnded,
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: training.skipRest,
            child: Text(context.l10n.trainingSkipRest),
          ),
        ],
      );
    }

    if (training.isPreparing) {
      return const SizedBox(height: 24);
    }

    // 完成状态：删除 + 继续 | 保存(主按钮)
    if (training.isCompleted) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularControlButton(
            icon: Icons.delete_outline,
            iconColor: theme.errorColor,
            semanticLabel: context.l10n.semanticDeleteWorkout,
            onPressed: () =>
                _confirmDiscard(context, training, progressProvider),
          ),
          const SizedBox(width: 12),
          CircularControlButton(
            icon: Icons.play_arrow,
            semanticLabel: context.l10n.trainingContinue,
            onPressed: () {
              training.resumeExercise();
            },
          ),
          const SizedBox(width: 16),
          PrimaryActionButton(
            label: context.l10n.trainingSave,
            icon: Icons.save,
            onPressed: () =>
                _saveWorkout(context, training, theme, progressProvider),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  /// 完成态删除需确认——误触不能直接丢掉整场训练。
  Future<void> _confirmDiscard(
    BuildContext context,
    TrainingProvider training,
    TrainingProgressProvider progressProvider,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.trainingDiscardTitle),
        content: Text(l10n.trainingDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.widgetCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.recDetailDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      training.resetWorkout();
      if (_isPlanMode) {
        progressProvider.endPlan();
      }
    }
  }

  /// 显示计划选择器
  void _showPlanSelector(
    AppThemeData theme,
    PlanProvider planProvider,
    TrainingProgressProvider progressProvider,
  ) {
    _markPlanSelectorOpened();
    final plans = planProvider.plans;

    if (plans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.trainingNoPlan),
          action: SnackBarAction(
            label: context.l10n.trainingNoPlanAction,
            onPressed: () => MainNavigation.switchToTab(0),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusSheet),
        ),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.trainingSelectPlan,
                  style: context.headlineMedium,
                ),
                if (_isPlanMode)
                  TextButton(
                    onPressed: () {
                      progressProvider.endPlan();
                      Navigator.pop(context);
                    },
                    child: Text(
                      context.l10n.trainingCancelPlan,
                      style: TextStyle(color: theme.errorColor),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final plan = plans[index];
                  final isSelected = _selectedPlan?.id == plan.id;
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.accentColor
                            : theme.accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMd,
                        ),
                      ),
                      child: Icon(
                        Icons.fitness_center,
                        color: isSelected
                            ? theme.onAccentColor
                            : theme.accentColor,
                      ),
                    ),
                    title: Text(plan.name),
                    subtitle: Text(
                      localizedMuscleList(context, plan.effectiveTargetMuscles),
                    ),
                    trailing: Text(
                      context.l10n.trainingPlanSummary(
                        plan.exerciseCount,
                        plan.totalSets,
                      ),
                    ),
                    selected: isSelected,
                    onTap: () async {
                      // 运动中切计划会清空进度，先确认（与计划详情入口同一守卫）。
                      final training = context.read<TrainingProvider>();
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
                      progressProvider.startPlan(plan);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 显示时长选择器
  void _showDurationPicker(BuildContext context, TrainingProvider training) {
    DurationPicker.show(
      context,
      initialDurationSeconds: training.restDuration,
      onDurationSelected: (seconds) {
        training.setRestDuration(seconds);
      },
    );
  }

  /// 保存训练记录
  Future<void> _saveWorkout(
    BuildContext context,
    TrainingProvider training,
    AppThemeData theme,
    TrainingProgressProvider progressProvider,
  ) async {
    try {
      // 方案 B：时长异常时先弹修正对话框（忘记停止导致计时器空转）。
      // 有氧训练本来就没有「组均时长」概念（长距离跑步可能 1 小时+），跳过此守卫。
      final guardPlan = _selectedPlan;
      final planHasCardio =
          _isPlanMode && (guardPlan?.exercises.any((e) => e.isCardio) ?? false);
      if (training.hasAbnormalDuration && !planHasCardio) {
        final corrected = await _showDurationCorrectionDialog(
          context,
          training,
          theme,
        );
        if (corrected == null) return; // 用户关闭对话框，取消保存
        if (corrected > 0) {
          training.correctSessionDuration(corrected);
        }
        if (!context.mounted) return;
      }

      final selectedPlan = _selectedPlan;
      if (_isPlanMode && selectedPlan != null) {
        // 计划模式：先显示批量数据输入对话框
        final strengthExercises = selectedPlan.exercises
            .where((e) => !e.isCardio)
            .toList();
        if (_detailedRecordingEnabled && strengthExercises.isNotEmpty) {
          final exerciseData = await showDialog<Map<String, List<SetData>>?>(
            context: context,
            builder: (context) => BulkExerciseDataDialog(
              exercises: strengthExercises,
              completedSets: progressProvider.completedSets,
              prePopulatedData: progressProvider.exerciseSetsData.isNotEmpty
                  ? progressProvider.exerciseSetsData
                  : null,
            ),
          );

          // 如果用户输入了数据，替换 progressProvider 中的数据（而非追加，避免重复）
          if (exerciseData != null) {
            for (final entry in exerciseData.entries) {
              progressProvider.replaceSetsData(entry.key, entry.value);
            }
          }
        }

        // 保存带详细动作的记录
        if (!context.mounted) return;
        final recordProvider = context.read<RecordProvider>();
        final record = progressProvider.generateRecord().copyWith(
          rpe: _pendingRpe,
          note: _pendingNote.isEmpty ? null : _pendingNote,
        );
        await recordProvider.saveRecord(record);

        training.resetWorkout();
        progressProvider.endPlan();
        _pendingRpe = null;
        _pendingNote = '';

        if (context.mounted) {
          final l10n = context.l10n;
          final cardioEntries = record.exercises
              .where((e) => e.isCardio)
              .toList();
          final savedMessage = cardioEntries.isNotEmpty
              ? l10n.trainingSavedCardio(
                  cardioEntries
                      .map((e) => formatCardioRecordSummary(e, l10n))
                      .join(' · '),
                )
              : l10n.trainingSavedDetail(
                  record.totalSets,
                  record.durationText(l10n),
                );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(savedMessage),
              backgroundColor: theme.progressRingColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        // 自由模式：保存简单记录
        final repository = WorkoutRepository();
        final data = training.getWorkoutData();

        await repository.saveSession(
          data['totalSets'],
          data['sessionDurationMs'],
        );

        training.resetWorkout();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.trainingSavedCompleted(
                  data['totalSets'] as int,
                  training.sessionDurationFormatted,
                ),
              ),
              backgroundColor: theme.progressRingColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e, st) {
      debugPrint('Training save failed: $e\n$st');
      if (context.mounted) {
        // Translate common failure modes to user-facing copy; the raw
        // exception string stays in the dev log, not on the user's screen.
        final l10n = context.l10n;
        final userMessage = translateTrainingSaveError(e, l10n);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userMessage),
            backgroundColor: theme.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// 时长修正对话框（方案 B）。
  ///
  /// 返回值：
  /// - null：对话框被销毁（如页面退出），取消保存
  /// - 0：保持原时长
  /// - >0：用户修正后的时长（秒）
  Future<int?> _showDurationCorrectionDialog(
    BuildContext context,
    TrainingProvider training,
    AppThemeData theme,
  ) {
    final l10n = context.l10n;
    // 估算分钟数（预填值）
    final estimateMinutes = training.estimatedSessionDuration ~/ 60;
    final controller = TextEditingController(text: '$estimateMinutes');

    return showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: theme.surfaceColor,
        title: Text(
          l10n.trainingDurationCorrectionTitle,
          style: TextStyle(color: theme.textColor),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.trainingDurationCorrectionMessage(
                formatTrainingHoursMinutes(training.sessionDuration),
                training.currentSet,
              ),
              style: TextStyle(color: theme.textColor.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: TextStyle(color: theme.textColor),
              decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: theme.accentColor.withValues(alpha: 0.4),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.accentColor),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(0),
            child: Text(
              l10n.trainingDurationCorrectionKeep,
              style: TextStyle(color: theme.secondaryTextColor),
            ),
          ),
          TextButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text.trim()) ?? 0;
              Navigator.of(dialogContext).pop(minutes > 0 ? minutes * 60 : 0);
            },
            child: Text(
              l10n.trainingDurationCorrectionApply,
              style: TextStyle(
                color: theme.accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  /// 把秒数格式化为 "X 小时 Y 分" 或 "Y 分钟"（修正对话框用）
}

/// 距离型有氧结束时录入本次距离：默认公里，可切换为米；返回米数或 null。
class _CardioDistanceDialog extends StatefulWidget {
  final PlanExercise planExercise;
  final int durationSeconds;

  const _CardioDistanceDialog({
    required this.planExercise,
    required this.durationSeconds,
  });

  @override
  State<_CardioDistanceDialog> createState() => _CardioDistanceDialogState();
}

class _CardioDistanceDialogState extends State<_CardioDistanceDialog> {
  final TextEditingController _controller = TextEditingController();
  String _unit = 'km';
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.watch<ThemeProvider>().currentTheme;
    final unitLabel = _unit == 'km'
        ? l10n.cardioKilometersShort
        : l10n.cardioMetersShort;
    return AlertDialog(
      title: Text(l10n.trainingCardioDistanceTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${l10n.trainingCardioDurationLabel}  ',
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
              ),
              Text(
                formatCardioClock(widget.durationSeconds),
                style: context.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.trainingCardioTarget}  ${formatCardioTarget(widget.planExercise, l10n)}',
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('training-cardio-distance-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: '${l10n.trainingCardioDistanceFieldLabel}（$unitLabel）',
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 10),
          Text(
            l10n.trainingCardioUnitLabel,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const Key('training-cardio-unit-km'),
                label: Text(l10n.cardioKilometersShort),
                selected: _unit == 'km',
                onSelected: (_) => setState(() => _unit = 'km'),
              ),
              ChoiceChip(
                key: const Key('training-cardio-unit-m'),
                label: Text(l10n.cardioMetersShort),
                selected: _unit == 'm',
                onSelected: (_) => setState(() => _unit = 'm'),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.widgetCancel),
        ),
        TextButton(
          key: const Key('training-cardio-distance-confirm'),
          onPressed: () {
            final raw = _controller.text.trim().replaceAll(',', '.');
            final value = double.tryParse(raw);
            if (value == null || value <= 0) {
              setState(() => _error = l10n.trainingCardioDistanceInvalid);
              return;
            }
            Navigator.pop(context, _unit == 'km' ? value * 1000 : value);
          },
          child: Text(l10n.trainingCardioDistanceSave),
        ),
      ],
    );
  }
}
