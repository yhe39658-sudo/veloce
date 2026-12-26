import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/context_l10n.dart';
import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';
import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../models/weekly_plan_import.dart';
import '../services/ai_prompt_service.dart';
import '../services/plan_text_parser.dart';
import '../services/exercise_matcher_service.dart';
import '../services/exercise_service.dart';
import '../services/user_preferences_service.dart';
import '../screens/user_preferences_screen.dart';
import '../animations/page_transitions.dart';
import '../providers/plan_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/ai_wizard_components.dart';
import '../widgets/ai_wizard_preview.dart';
import '../widgets/glass_widgets.dart';
import '../theme/build_context_text_styles.dart';

class AIPlanWizardScreen extends StatefulWidget {
  const AIPlanWizardScreen({super.key});

  @override
  State<AIPlanWizardScreen> createState() => _AIPlanWizardScreenState();
}

class _AIPlanWizardScreenState extends State<AIPlanWizardScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _jsonController = TextEditingController();

  int _currentStep = 0;
  int _activeTab = 0; // 0 = 新建计划, 1 = 导入分析

  // Step 1 state (新建计划)
  String _goal = 'muscle_building';
  int _weeklyFrequency = 4;
  int _sessionDuration = 60;
  String _experience = 'intermediate';
  String _equipment = 'gym';
  List<String> _focusAreas = [];

  // Step 2 state
  DateTime _startDate = _nextMonday();
  String? _generatedPrompt;

  // Step 3 state (import analysis)
  String? _parseError;
  bool _isParsing = false;

  // Step 4 state (preview + import)
  WeeklyPlanImport? _parsedPlan;
  bool _isImporting = false;
  final Map<String, int> _editableSets = {};
  bool _syncWeekly = true;
  final Map<int, int> _weekdayOverrides = {};

  // Start-week selection (import flow): null = not chosen, true = this week,
  // false = next week. Drives _startDate at import time.
  bool? _startFromThisWeek;

  // Pre-matching state: key = "day{dayOfWeek}-{exerciseName}"
  final Map<String, MatchResult> _matchResults = {};
  final Map<String, Exercise> _manualSelections = {};
  bool _isMatching = false;

  bool _preferencesLoaded = false;

  static DateTime _nextMonday() {
    final now = DateTime.now();
    final daysUntilMonday = (DateTime.monday - now.weekday + 7) % 7;
    return DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: daysUntilMonday == 0 ? 7 : daysUntilMonday));
  }

  /// The Monday of the current week. If today is Monday, returns today.
  /// Used when the user picks "this week" in the import flow — note this may
  /// land in the past (e.g. on Wednesday, Monday was 2 days ago), which is the
  /// documented behavior: exercises whose dayOfWeek maps to a past date will
  /// be scheduled to that past date.
  static DateTime _thisWeeksMonday() {
    final now = DateTime.now();
    final daysSinceMonday = (now.weekday - DateTime.monday + 7) % 7;
    return DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: daysSinceMonday));
  }

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final service = UserPreferencesService();
      final prefs = await service.loadPreferences().timeout(
        const Duration(seconds: 2),
      );
      if (mounted) {
        setState(() {
          _goal = prefs.goal;
          _weeklyFrequency = prefs.frequency;
          _experience = prefs.experience;
          _equipment = prefs.equipment;
          _focusAreas = prefs.focusAreasList;
          _preferencesLoaded = true;
        });
      }
    } catch (e) {
      debugPrint('Failed to load preferences, using defaults: $e');
      if (mounted) {
        setState(() => _preferencesLoaded = true);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _jsonController.dispose();
    super.dispose();
  }

  /// 问卷选项来源说明：偏好已定制显示「已预填」，仍是默认值则引导去设置页完善。
  Widget _buildPreferenceSourceHint(AppThemeData theme) {
    final defaults = const UserPreferences();
    final isCustomized =
        _goal != defaults.goal ||
        _weeklyFrequency != defaults.frequency ||
        _experience != defaults.experience ||
        _equipment != defaults.equipment ||
        _focusAreas.isNotEmpty;

    if (isCustomized) {
      return Row(
        children: [
          Icon(Icons.tune, size: 14, color: theme.accentColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              context.l10n.aiPrefsPrefilled,
              style: context.bodySmall.copyWith(color: theme.accentColor),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Flexible(
          child: Text(
            context.l10n.aiPrefsHint,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () async {
            await Navigator.push(
              context,
              FadeUpPageRoute(page: const UserPreferencesScreen()),
            );
            if (mounted) _loadPreferences();
          },
          child: Text(
            context.l10n.aiPrefsHintAction,
            style: TextStyle(
              color: theme.accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: l10n.aiCloseTooltip,
          icon: Icon(Icons.close, color: theme.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.aiTitle,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          if (_currentStep > 0)
            TextButton(
              onPressed: _previousStep,
              child: Text(
                l10n.aiPreviousStep,
                style: context.labelLarge.copyWith(color: theme.accentColor),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          aiWizardStepIndicator(
            context,
            currentStep: _currentStep,
            isImportTab: _activeTab == 1,
            theme: theme,
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: _activeTab == 1
                  ? [
                      // Import analysis flow: 3 pages
                      _buildStep1(theme), // Contains the tab with import form
                      aiWizardStartWeekStep(
                        context,
                        startFromThisWeek: _startFromThisWeek,
                        onSelectionChanged: (v) =>
                            setState(() => _startFromThisWeek = v),
                        theme: theme,
                      ), // Start-week selection
                      _buildStep4(theme), // Preview + import
                    ]
                  : [
                      // New plan flow: 4 pages (existing)
                      _buildStep1(theme), // Contains the tab with new plan form
                      aiWizardPromptStep(
                        context,
                        startDate: _startDate,
                        generatedPrompt: _generatedPrompt,
                        onGeneratePrompt: _generatePrompt,
                        onCopyToClipboard: _copyToClipboard,
                        onStartDateChanged: (date) =>
                            setState(() => _startDate = date),
                        theme: theme,
                      ),
                      _buildStep3(theme),
                      _buildStep4(theme),
                    ],
            ),
          ),
          _buildBottomButton(theme),
        ],
      ),
    );
  }

  // ==================== 第1步：Tab切换（新建计划 / 导入分析） ====================
  Widget _buildStep1(AppThemeData theme) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    return Column(
      children: [
        // Tab bar
        Container(
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.textColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          ),
          child: Row(
            children: [
              _buildTab(l10n.aiTabNewPlan, 0, theme),
              _buildTab(l10n.aiTabImportAnalysis, 1, theme),
            ],
          ),
        ),
        // Tab content
        Expanded(
          child: _activeTab == 0
              ? _buildNewPlanForm(theme)
              : _buildImportAnalysisForm(theme),
        ),
      ],
    );
  }

  Widget _buildTab(String label, int index, AppThemeData theme) {
    final isActive = _activeTab == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _activeTab = index;
              _currentStep = 0;
              _pageController.jumpToPage(0);
            });
          },
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? theme.accentColor : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            ),
            child: Center(
              child: Text(
                label,
                style: context.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isActive ? theme.onAccentColor : theme.textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 新建计划表单（原Step1内容） ====================
  Widget _buildNewPlanForm(AppThemeData theme) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    if (!_preferencesLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiNewPlanHeading,
            style: context.headlineLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aiNewPlanSubheading,
            style: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 12),
          _buildPreferenceSourceHint(theme),
          const SizedBox(height: 12),

          _buildSingleSelectQuestion(
            l10n.prefGoalSection,
            _goal,
            {
              l10n.prefGoalMuscleBuilding: 'muscle_building',
              l10n.prefGoalFatLoss: 'fat_loss',
              l10n.prefGoalStrength: 'strength',
              l10n.prefGoalEndurance: 'endurance',
            },
            (value) => setState(() => _goal = value),
            theme,
          ),
          const SizedBox(height: 16),

          _buildSingleSelectQuestion(
            l10n.aiQuestionFrequency,
            '$_weeklyFrequency',
            {
              l10n.prefFrequencyDays(3): '3',
              l10n.prefFrequencyDays(4): '4',
              l10n.prefFrequencyDays(5): '5',
              l10n.prefFrequencyDays(6): '6',
            },
            (value) => setState(() => _weeklyFrequency = int.parse(value)),
            theme,
          ),
          const SizedBox(height: 16),

          _buildSingleSelectQuestion(
            l10n.aiQuestionDuration,
            '$_sessionDuration',
            {
              l10n.aiDurationMinutes(45): '45',
              l10n.aiDurationMinutes(60): '60',
              l10n.aiDurationMinutes(75): '75',
              l10n.aiDurationMinutes(90): '90',
            },
            (value) => setState(() => _sessionDuration = int.parse(value)),
            theme,
          ),
          const SizedBox(height: 16),

          _buildSingleSelectQuestion(
            l10n.prefExperienceSection,
            _experience,
            {
              l10n.prefExperienceBeginner: 'beginner',
              l10n.prefExperienceIntermediate: 'intermediate',
              l10n.prefExperienceAdvanced: 'advanced',
            },
            (value) => setState(() => _experience = value),
            theme,
          ),
          const SizedBox(height: 16),

          _buildSingleSelectQuestion(
            l10n.aiQuestionEquipment,
            _equipment,
            {
              l10n.prefEquipmentGym: 'gym',
              l10n.prefEquipmentHomeDumbbell: 'home_dumbbell',
              l10n.prefEquipmentBodyweight: 'bodyweight',
            },
            (value) => setState(() => _equipment = value),
            theme,
          ),
          const SizedBox(height: 16),

          aiWizardMultiSelectQuestion(
            context,
            title: l10n.prefFocusAreaSection,
            selectedValues: _focusAreas,
            options: {
              l10n.prefFocusAreaChest: 'chest',
              l10n.prefFocusAreaBack: 'back',
              l10n.prefFocusAreaShoulders: 'shoulders',
              l10n.prefFocusAreaArms: 'arms',
              l10n.prefFocusAreaLegs: 'legs',
              l10n.prefFocusAreaCore: 'core',
            },
            onChanged: (value) => setState(() => _focusAreas = value),
            theme: theme,
          ),
        ],
      ),
    );
  }

  // ==================== 导入分析表单（新增） ====================
  Widget _buildImportAnalysisForm(AppThemeData theme) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final parseError = _parseError;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiImportHeading,
            style: context.headlineLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aiImportSubheading,
            style: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _jsonController,
            maxLines: 10,
            minLines: 6,
            decoration: InputDecoration(
              labelText: l10n.aiJsonLabel,
              labelStyle: TextStyle(color: theme.textColor),
              border: const OutlineInputBorder(),
              errorText: _parseError,
              helperText: l10n.aiJsonHelper,
              helperMaxLines: 2,
            ),
            onChanged: (_) {
              if (_parseError != null) {
                setState(() => _parseError = null);
              }
            },
          ),
          const SizedBox(height: 16),
          PrimaryActionButton(
            label: _isParsing ? l10n.aiParsing : l10n.aiParseJson,
            onPressed: _isParsing ? null : _parseJsonForImport,
            height: 56,
          ),
          if (parseError != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.errorBackgroundColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: theme.errorColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: theme.errorColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      parseError,
                      style: context.bodyMedium.copyWith(
                        color: theme.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Run pre-matching against the exercise database after JSON is parsed.
  /// Populates _matchResults so the preview UI can show status badges.
  Future<void> _runPreMatching() async {
    final parsedPlan = _parsedPlan;
    if (parsedPlan == null) return;

    setState(() => _isMatching = true);

    try {
      if (!ExerciseService.isLoaded) {
        await ExerciseService.loadExercises();
      }
      final matcher = ExerciseMatcherService(
        exercises: ExerciseService.exercises,
      );

      _matchResults.clear();

      for (final day in parsedPlan.days) {
        for (final exercise in day.exercises) {
          final key = 'day${day.dayOfWeek}-${exercise.exerciseName}';
          final result = await matcher.matchExercise(exercise.exerciseName);
          _matchResults[key] = result;
        }
      }
    } catch (e) {
      debugPrint('Pre-matching failed: $e');
    } finally {
      if (mounted) setState(() => _isMatching = false);
    }
  }

  /// Parse JSON for import analysis tab - goes directly to preview
  void _parseJsonForImport() async {
    final l10n = context.l10n;
    if (_jsonController.text.isEmpty) {
      setState(() => _parseError = l10n.aiErrorEmptyJson);
      return;
    }

    setState(() {
      _isParsing = true;
      _parseError = null;
    });

    try {
      final jsonMap = parsePlanInputToJson(_jsonController.text);
      if (jsonMap == null) {
        setState(() {
          _isParsing = false;
          _parseError = l10n.aiErrorInvalidJson;
        });
        return;
      }
      final parsedPlan = WeeklyPlanImport.fromJson(jsonMap);
      setState(() {
        _isParsing = false;
        _parsedPlan = parsedPlan;
        _matchResults.clear();
        _manualSelections.clear();
        _weekdayOverrides.clear();
        // Reset start-week choice: re-parsing is a new plan, force user to
        // explicitly pick this/next week again before preview.
        _startFromThisWeek = null;
        _currentStep = 1; // Go to start-week selection (step 2 in import mode)
        _pageController.animateToPage(
          1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
      // Run pre-matching after navigation so UI shows progress immediately
      _runPreMatching();
    } catch (e) {
      setState(() {
        _isParsing = false;
        _parseError = l10n.aiErrorParseFailed(e.toString());
      });
    }
  }

  Widget _buildSingleSelectQuestion(
    String title,
    String currentValue,
    Map<String, String> options,
    ValueChanged<String> onChanged,
    AppThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.entries.map((entry) {
            final isSelected = entry.value == currentValue;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onChanged(entry.value),
                borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.accentColor
                        : theme.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusChip,
                    ),
                    border: Border.all(
                      color: isSelected
                          ? theme.accentColor
                          : theme.accentColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    entry.key,
                    style: context.labelLarge.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? theme.onAccentColor
                          : theme.accentColor,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _generatePrompt() {
    final aiPromptService = AIPromptService();
    final userProfile = UserProfile(
      goal: _goal,
      weeklyFrequency: _weeklyFrequency,
      sessionDuration: _sessionDuration,
      experience: _experience,
      equipment: _equipment,
      focusAreas: _focusAreas,
      startDate: _startDate,
    );
    final prompt = aiPromptService.generatePrompt(userProfile);
    setState(() => _generatedPrompt = prompt);
  }

  Future<void> _copyToClipboard() async {
    final prompt = _generatedPrompt;
    if (prompt != null) {
      await Clipboard.setData(ClipboardData(text: prompt));
      if (mounted) {
        final theme = context.read<ThemeProvider>().currentTheme;
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.aiCopiedToast),
            backgroundColor: theme.successColor,
          ),
        );
      }
    }
  }

  // ==================== 第3步：粘贴JSON ====================
  Widget _buildStep3(AppThemeData theme) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final parseError = _parseError;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiPasteJsonHeading,
            style: context.headlineLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aiPasteJsonSubheading,
            style: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _jsonController,
            maxLines: 10,
            minLines: 6,
            decoration: InputDecoration(
              labelText: l10n.aiJsonLabel,
              labelStyle: TextStyle(color: theme.textColor),
              border: const OutlineInputBorder(),
              errorText: _parseError,
              helperText: l10n.aiJsonHelper,
              helperMaxLines: 2,
            ),
            onChanged: (_) {
              if (_parseError != null) {
                setState(() => _parseError = null);
              }
            },
          ),

          const SizedBox(height: 16),

          PrimaryActionButton(
            label: _isParsing ? l10n.aiParsing : l10n.aiParseJson,
            onPressed: _isParsing ? null : _parseJson,
            height: 56,
          ),

          if (parseError != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.errorBackgroundColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: theme.errorColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: theme.errorColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      parseError,
                      style: context.bodyMedium.copyWith(
                        color: theme.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _parseJson() async {
    final l10n = context.l10n;
    if (_jsonController.text.isEmpty) {
      setState(() => _parseError = l10n.aiErrorEmptyJson);
      return;
    }

    setState(() {
      _isParsing = true;
      _parseError = null;
    });

    try {
      final jsonMap = parsePlanInputToJson(_jsonController.text);
      if (jsonMap == null) {
        setState(() {
          _isParsing = false;
          _parseError = l10n.aiErrorInvalidJson;
        });
        return;
      }
      final parsedPlan = WeeklyPlanImport.fromJson(jsonMap);
      setState(() {
        _isParsing = false;
        _parsedPlan = parsedPlan;
        _matchResults.clear();
        _manualSelections.clear();
        _weekdayOverrides.clear();
      });

      if (_currentStep < 3) {
        setState(() => _currentStep = 3);
        _pageController.animateToPage(
          3,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      // Run pre-matching after navigation so UI shows progress immediately
      _runPreMatching();
    } catch (e) {
      setState(() {
        _isParsing = false;
        _parseError = l10n.aiErrorParseFailed(e.toString());
      });
    }
  }

  // ==================== 第4步：预览 + 导入 ====================

  /// 导入合规警示条（.goal/SPEC.md §3.4 导入防御）：
  /// 越界天在解析时已丢弃，这里告知用户丢了多少、为什么。
  Widget _buildImportWarnings(
    AppThemeData theme,
    List<PlanImportWarning> warnings,
  ) {
    final l10n = context.l10n;
    final outOfRangeCount = warnings
        .where((w) => w.type == PlanImportWarningType.outOfRangeDay)
        .length;
    final duplicateDays =
        warnings
            .where((w) => w.type == PlanImportWarningType.duplicateDay)
            .map((w) => w.day)
            .toSet()
            .toList()
          ..sort();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        // The 15% Tint Rule — 警示语义用 error 色
        color: theme.errorColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: theme.errorColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: theme.errorColor),
          const SizedBox(height: 6),
          if (outOfRangeCount > 0)
            Text(
              l10n.aiImportWarnOutOfRange(outOfRangeCount),
              style: context.bodySmall.copyWith(
                color: theme.textColor,
                height: 1.4,
              ),
            ),
          if (duplicateDays.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.aiImportWarnDuplicate(duplicateDays.join(', ')),
              style: context.bodySmall.copyWith(
                color: theme.textColor,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep4(AppThemeData theme) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final parsedPlan = _parsedPlan;
    if (parsedPlan == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 48, color: theme.secondaryTextColor),
            const SizedBox(height: 16),
            Text(
              l10n.aiPreviewEmpty,
              style: context.bodyLarge.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiPreviewHeading,
                  style: context.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aiPlanNameLabel(parsedPlan.name),
                  style: context.bodyMedium.copyWith(
                    color: theme.secondaryTextColor,
                  ),
                ),

                // 导入合规警示（越界天已丢弃 / 重复天将同日多计划）
                if (parsedPlan.warnings.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildImportWarnings(theme, parsedPlan.warnings),
                ],
                const SizedBox(height: 16),

                // Match summary header
                if (!_isMatching && _matchResults.isNotEmpty) ...[
                  aiWizardMatchSummary(
                    context,
                    parsedPlan: parsedPlan,
                    matchResults: _matchResults,
                    manualSelections: _manualSelections,
                    theme: theme,
                  ),
                  const SizedBox(height: 16),
                ],

                ...parsedPlan.days.asMap().entries.map((entry) {
                  final index = entry.key;
                  final day = entry.value;
                  return aiWizardDayCard(
                    context,
                    dayIndex: index,
                    day: day,
                    displayDayOfWeek: _weekdayOverrides[index] ?? day.dayOfWeek,
                    onWeekdayChanged: (weekday) =>
                        setState(() => _weekdayOverrides[index] = weekday),
                    editableSets: _editableSets,
                    matchResults: _matchResults,
                    manualSelections: _manualSelections,
                    isMatching: _isMatching,
                    setState: setState,
                    onShowCandidates:
                        (key, originalName, result, candidateTheme) =>
                            aiWizardCandidateSheet(
                              context,
                              matchKey: key,
                              originalName: originalName,
                              matchResult: result,
                              manualSelections: _manualSelections,
                              setState: setState,
                              theme: candidateTheme,
                            ),
                    theme: theme,
                  );
                }),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.pfScheduleHeading,
                style: context.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.accentColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildSyncChoice(true, theme, l10n),
                  const SizedBox(width: 10),
                  _buildSyncChoice(false, theme, l10n),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: PrimaryActionButton(
            label: _isImporting ? l10n.aiImporting : l10n.aiConfirmImport,
            onPressed: _isImporting ? null : _importPlan,
            height: 56,
          ),
        ),
      ],
    );
  }

  Widget _buildSyncChoice(
    bool weekly,
    AppThemeData theme,
    AppLocalizations l10n,
  ) {
    final selected = _syncWeekly == weekly;
    return Expanded(
      child: GestureDetector(
        key: Key(weekly ? 'ai-sync-weekly' : 'ai-sync-today'),
        onTap: () => setState(() => _syncWeekly = weekly),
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

  WeeklyPlanImport _applyWeekdayOverrides(WeeklyPlanImport plan) {
    if (_weekdayOverrides.isEmpty) return plan;
    return WeeklyPlanImport(
      name: plan.name,
      warnings: plan.warnings,
      days: [
        for (var i = 0; i < plan.days.length; i++)
          DailyPlanImport(
            dayOfWeek: _weekdayOverrides[i] ?? plan.days[i].dayOfWeek,
            targetMuscles: plan.days[i].targetMuscles,
            exercises: plan.days[i].exercises,
          ),
      ],
    );
  }

  Future<void> _importPlan() async {
    final parsedPlan = _parsedPlan;
    if (parsedPlan == null) return;

    final theme = context.read<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final now = DateTime.now();
    final effectivePlan = _applyWeekdayOverrides(parsedPlan);
    final selectionsForImport = _resolvedSelectionsForImport(
      parsedPlan,
      effectivePlan,
    );
    final unmatchedCount = _countUnmatched(parsedPlan);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.aiImportConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.aiImportConfirmBody),
            if (unmatchedCount > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.aiImportConfirmUnmatched(unmatchedCount),
                key: const Key('ai-import-unmatched-warning'),
                style: context.bodySmall.copyWith(
                  color: theme.warningColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.widgetCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.widgetConfirmButton),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!mounted) return;
    setState(() {
      _isImporting = true;
      // Resolve start date from the user's this/next-week choice.
      // _startFromThisWeek is guaranteed non-null here because the bottom
      // button for step 1 is disabled until a choice is made.
      _startDate = _startFromThisWeek == true
          ? _thisWeeksMonday()
          : _nextMonday();
    });

    try {
      final planProvider = context.read<PlanProvider>();
      if (_syncWeekly || effectivePlan.days.isEmpty) {
        await planProvider.importWeeklyPlanWithMatches(
          effectivePlan,
          _startDate,
          selectionsForImport,
          repeatWeekly: true,
        );
      } else {
        final today = DateTime(now.year, now.month, now.day);
        final todayPlan =
            effectivePlan.days
                .where((day) => day.dayOfWeek == now.weekday)
                .firstOrNull ??
            effectivePlan.days.first;
        final singleDay = DailyPlanImport(
          dayOfWeek: 1,
          targetMuscles: todayPlan.targetMuscles,
          exercises: todayPlan.exercises,
        );
        await planProvider.importWeeklyPlanWithMatches(
          WeeklyPlanImport(name: effectivePlan.name, days: [singleDay]),
          today,
          _resolvedSelectionsForImport(
            parsedPlan,
            effectivePlan,
            onlyOriginalIndex: effectivePlan.days.indexOf(todayPlan),
            forcedWeekday: 1,
          ),
          repeatWeekly: false,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.aiImportSuccessToast),
            backgroundColor: theme.successColor,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.aiImportFailedToast(e.toString())),
            backgroundColor: theme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  /// 确认页看到的自动匹配结果/手动选择必须原样送入保存流程；
  /// 旧实现只传 _manualSelections，自动成功的结果被丢掉后保存时重匹配可能变 unmatched。
  Map<String, Exercise> _resolvedSelectionsForImport(
    WeeklyPlanImport original,
    WeeklyPlanImport effective, {
    int? onlyOriginalIndex,
    int? forcedWeekday,
  }) {
    final resolved = <String, Exercise>{};
    for (var i = 0; i < original.days.length; i++) {
      final originalDay = original.days[i];
      if (onlyOriginalIndex != null && i != onlyOriginalIndex) continue;
      final effectiveWeekday =
          forcedWeekday ??
          (i < effective.days.length
              ? effective.days[i].dayOfWeek
              : originalDay.dayOfWeek);
      for (final entry in originalDay.exercises) {
        final originalKey = 'day${originalDay.dayOfWeek}-${entry.exerciseName}';
        final choice =
            _manualSelections[originalKey] ??
            _matchResults[originalKey]?.exercise;
        if (choice != null) {
          resolved['day$effectiveWeekday-${entry.exerciseName}'] = choice;
        }
      }
    }
    return resolved;
  }

  int _countUnmatched(WeeklyPlanImport plan) {
    var count = 0;
    for (final day in plan.days) {
      for (final entry in day.exercises) {
        final key = 'day${day.dayOfWeek}-${entry.exerciseName}';
        final resolved =
            _manualSelections.containsKey(key) ||
            (_matchResults[key]?.isSuccess ?? false);
        if (!resolved) count++;
      }
    }
    return count;
  }

  // ==================== 底部按钮 ====================
  Widget _buildBottomButton(AppThemeData theme) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    String buttonText;
    bool isEnabled;
    VoidCallback? onPressed;

    if (_activeTab == 1) {
      // Import analysis flow: 3 steps (JSON → start-week → preview)
      switch (_currentStep) {
        case 0:
          buttonText = l10n.aiNextStartWeek;
          isEnabled = _parsedPlan != null;
          onPressed = isEnabled
              ? () {
                  setState(() => _currentStep = 1);
                  _pageController.animateToPage(
                    1,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              : null;
          break;
        case 1:
          buttonText = l10n.aiNextPreviewImport;
          // Force the user to pick this/next week before continuing.
          isEnabled = _parsedPlan != null && _startFromThisWeek != null;
          onPressed = isEnabled
              ? () {
                  setState(() => _currentStep = 2);
                  _pageController.animateToPage(
                    2,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              : null;
          break;
        case 2:
          buttonText = l10n.aiComplete;
          isEnabled = _parsedPlan != null && !_isImporting;
          onPressed = isEnabled ? _importPlan : null;
          break;
        default:
          buttonText = '';
          isEnabled = false;
          onPressed = null;
      }
    } else {
      // New plan flow (existing logic)
      switch (_currentStep) {
        case 0:
          buttonText = l10n.aiNextGeneratePrompt;
          isEnabled = true;
          onPressed = _nextStep;
          break;
        case 1:
          buttonText = l10n.aiNextPasteJson;
          isEnabled = _generatedPrompt != null;
          onPressed = isEnabled ? _nextStep : null;
          break;
        case 2:
          buttonText = l10n.aiNextPreviewImport;
          isEnabled = _parsedPlan != null;
          onPressed = isEnabled ? _nextStep : null;
          break;
        case 3:
          buttonText = l10n.aiComplete;
          isEnabled = _parsedPlan != null && !_isImporting;
          onPressed = isEnabled ? _importPlan : null;
          break;
        default:
          buttonText = '';
          isEnabled = false;
          onPressed = null;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onPressed,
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
            child: Text(
              buttonText,
              style: context.titleLarge.copyWith(
                color: isEnabled
                    ? theme.onAccentColor
                    : theme.secondaryTextColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _nextStep() {
    final maxStep = _activeTab == 1 ? 2 : 3;
    if (_currentStep < maxStep) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
}
