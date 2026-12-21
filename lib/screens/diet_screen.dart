import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/context_l10n.dart';
import '../models/diet_entry.dart';
import '../providers/diet_provider.dart';
import '../providers/record_provider.dart';
import '../services/calorie_calculator_service.dart';
import '../services/user_preferences_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import 'diet_ai_import_screen.dart';

/// 饮食计划主页：按餐分组展示，手动添加/编辑/删除，AppBar 进 AI 导入。
class DietScreen extends StatefulWidget {
  const DietScreen({super.key});

  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {
  bool _didEnsureLoad = false;
  UserPreferences _preferences = const UserPreferences();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await UserPreferencesService().loadPreferences();
      if (mounted) setState(() => _preferences = prefs);
    } catch (e) {
      debugPrint('Failed to load preferences for energy balance: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didEnsureLoad) {
      _didEnsureLoad = true;
      // 首帧后再决定是否补一次 load，避免 build 阶段 notifyListeners。
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final provider = context.read<DietProvider>();
        if (!provider.isLoading && provider.entries.isEmpty) {
          provider.load();
        }
      });
    }
  }

  String _mealLabel(String meal, AppLocalizations l10n) {
    switch (meal) {
      case 'breakfast':
        return l10n.dietMealBreakfast;
      case 'lunch':
        return l10n.dietMealLunch;
      case 'dinner':
        return l10n.dietMealDinner;
      default:
        return l10n.dietMealSnack;
    }
  }

  String _macroText(DietEntry entry, AppLocalizations l10n) =>
      '${l10n.dietProtein} ${_fmt(entry.proteinG)}g · ${l10n.dietCarbs} ${_fmt(entry.carbsG)}g · ${l10n.dietFat} ${_fmt(entry.fatG)}g';

  String _fmt(double value) => value == value.roundToDouble()
      ? '${value.round()}'
      : value.toStringAsFixed(1);

  Future<void> _openEditor({
    String defaultMeal = 'breakfast',
    DietEntry? existing,
  }) async {
    final draft = await showDialog<DietEntryDraft>(
      context: context,
      builder: (context) => _DietEntryDialog(
        existing: existing,
        initialMeal: existing?.mealType ?? defaultMeal,
      ),
    );
    if (draft == null || !mounted) return;
    final provider = context.read<DietProvider>();
    if (existing == null) {
      await provider.addEntry(
        mealType: draft.mealType,
        name: draft.name,
        calories: draft.calories,
        proteinG: draft.proteinG,
        carbsG: draft.carbsG,
        fatG: draft.fatG,
      );
    } else {
      await provider.updateEntry(
        existing.copyWith(
          mealType: draft.mealType,
          name: draft.name,
          calories: draft.calories,
          proteinG: draft.proteinG,
          carbsG: draft.carbsG,
          fatG: draft.fatG,
        ),
      );
    }
  }

  Future<void> _delete(DietEntry entry) async {
    await context.read<DietProvider>().deleteEntry(entry.id);
  }

  Future<void> _openAiImport() async {
    final count = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => const DietAiImportScreen()),
    );
    if (count != null && count > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.dietAiImportSuccess(count))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final provider = context.watch<DietProvider>();
    RecordProvider? recordProvider;
    try {
      recordProvider = context.watch<RecordProvider>();
    } catch (_) {
      recordProvider = null;
    }
    final balance = CalorieCalculatorService.dailyBalance(
      preferences: _preferences,
      records: recordProvider?.records ?? const [],
      date: DateTime.now(),
      intakeKcal: provider.totalCalories,
    );
    const meals = ['breakfast', 'lunch', 'dinner', 'snack'];

    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.dietTitle,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
        actions: [
          TextButton.icon(
            key: const Key('diet-ai-button'),
            onPressed: _openAiImport,
            icon: Icon(Icons.auto_awesome, size: 18, color: theme.accentColor),
            label: Text(
              l10n.dietAiImport,
              style: context.labelLarge.copyWith(
                color: theme.accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: provider.isLoading && provider.entries.isEmpty
          ? Center(child: CircularProgressIndicator(color: theme.accentColor))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                _buildSummary(theme, l10n, provider),
                const SizedBox(height: 14),
                _buildEnergyCard(theme, l10n, balance),
                const SizedBox(height: 20),
                if (provider.entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.restaurant_outlined,
                          size: 52,
                          color: theme.accentColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.dietEmptyBody,
                          textAlign: TextAlign.center,
                          style: context.bodyMedium.copyWith(
                            color: theme.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final meal in meals)
                  ..._buildMealSection(context, theme, l10n, provider, meal),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('diet-add-button'),
        onPressed: () => _openEditor(defaultMeal: 'breakfast'),
        backgroundColor: theme.accentColor,
        foregroundColor: theme.onAccentColor,
        icon: const Icon(Icons.add),
        label: Text(l10n.dietAddFood),
      ),
    );
  }

  Widget _buildSummary(
    AppThemeData theme,
    AppLocalizations l10n,
    DietProvider provider,
  ) {
    final textStyle = context.headlineLarge.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.accentColor,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.surfaceColorRaised,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: AppElevation.resting(theme.shadowColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.dietTotalCalories,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.dietCaloriesUnit(provider.totalCalories),
            key: const Key('diet-total-calories'),
            style: textStyle.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 10),
          Text(
            '${l10n.dietProtein} ${_fmt(provider.totalProtein)}g · ${l10n.dietCarbs} ${_fmt(provider.totalCarbs)}g · ${l10n.dietFat} ${_fmt(provider.totalFat)}g',
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyCard(
    AppThemeData theme,
    AppLocalizations l10n,
    DailyEnergyBalance balance,
  ) {
    final total = balance.totalExpenditureKcal;
    final deficit = balance.deficitKcal;
    Widget metric(String label, String value, Key key) => Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              key: key,
              style: context.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.textColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      key: const Key('diet-energy-card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.surfaceColorRaised,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: AppElevation.resting(theme.shadowColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.caloriesTitle,
                  style: context.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                l10n.caloriesEstimateDisclaimer,
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              metric(
                l10n.caloriesIntake,
                l10n.dietCaloriesUnit(balance.intakeKcal),
                const Key('diet-intake-value'),
              ),
              metric(
                l10n.caloriesExpenditure,
                total == null ? '—' : l10n.dietCaloriesUnit(total.round()),
                const Key('diet-burn-value'),
              ),
              metric(
                l10n.caloriesDeficit,
                deficit == null
                    ? '—'
                    : (deficit >= 0
                          ? l10n.dietCaloriesUnit(deficit)
                          : l10n.caloriesSurplus(-deficit)),
                const Key('diet-deficit-value'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (total == null)
            Text(
              l10n.caloriesProfileIncomplete,
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            )
          else
            Text(
              '${l10n.caloriesBmr} ${l10n.dietCaloriesUnit(balance.bmrKcal!.round())} · '
              '${l10n.caloriesDailyActivity} ${l10n.dietCaloriesUnit((balance.dailyActivityKcal ?? 0).round())} · '
              '${l10n.caloriesWorkout} ${l10n.dietCaloriesUnit(balance.workoutKcal)}',
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildMealSection(
    BuildContext context,
    AppThemeData theme,
    AppLocalizations l10n,
    DietProvider provider,
    String meal,
  ) {
    final entries = provider.entriesForMeal(meal);
    final mealCalories = entries.fold<int>(
      0,
      (sum, entry) => sum + entry.calories,
    );
    return [
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Row(
          children: [
            Text(
              _mealLabel(meal, l10n),
              style: context.titleLarge.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.dietCaloriesUnit(mealCalories),
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            const Spacer(),
            IconButton(
              key: Key('diet-add-$meal'),
              tooltip: l10n.dietAddFood,
              onPressed: () => _openEditor(defaultMeal: meal),
              icon: Icon(Icons.add_circle_outline, color: theme.accentColor),
            ),
          ],
        ),
      ),
      if (entries.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            l10n.dietNoFoodsInMeal,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
        )
      else
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: theme.surfaceColorRaised,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              child: ListTile(
                key: Key('diet-entry-${entry.id}'),
                onTap: () => _openEditor(existing: entry),
                title: Text(
                  entry.name,
                  style: context.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  _macroText(entry, l10n),
                  style: context.bodySmall.copyWith(
                    color: theme.secondaryTextColor,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.dietCaloriesUnit(entry.calories),
                      style: context.labelLarge.copyWith(
                        color: theme.accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      key: Key('diet-delete-${entry.id}'),
                      tooltip: l10n.dietDeleteFood,
                      onPressed: () => _delete(entry),
                      icon: Icon(Icons.delete_outline, color: theme.errorColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
      const SizedBox(height: 6),
    ];
  }
}

class _DietEntryDialog extends StatefulWidget {
  final DietEntry? existing;
  final String initialMeal;

  const _DietEntryDialog({this.existing, required this.initialMeal});

  @override
  State<_DietEntryDialog> createState() => _DietEntryDialogState();
}

class _DietEntryDialogState extends State<_DietEntryDialog> {
  late String _meal;
  late final TextEditingController _nameController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _meal = widget.existing?.mealType ?? widget.initialMeal;
    _nameController = TextEditingController(text: e?.name ?? '');
    _caloriesController = TextEditingController(
      text: e != null && e.calories > 0 ? '${e.calories}' : '',
    );
    _proteinController = TextEditingController(
      text: e != null && e.proteinG > 0 ? _fmt(e.proteinG) : '',
    );
    _carbsController = TextEditingController(
      text: e != null && e.carbsG > 0 ? _fmt(e.carbsG) : '',
    );
    _fatController = TextEditingController(
      text: e != null && e.fatG > 0 ? _fmt(e.fatG) : '',
    );
  }

  String _fmt(double value) => value == value.roundToDouble()
      ? '${value.round()}'
      : value.toStringAsFixed(1);

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  double _parseMacro(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final meals = ['breakfast', 'lunch', 'dinner', 'snack'];
    String mealLabel(String m) {
      switch (m) {
        case 'breakfast':
          return l10n.dietMealBreakfast;
        case 'lunch':
          return l10n.dietMealLunch;
        case 'dinner':
          return l10n.dietMealDinner;
        default:
          return l10n.dietMealSnack;
      }
    }

    return AlertDialog(
      backgroundColor: theme.surfaceColor,
      title: Text(
        widget.existing == null
            ? l10n.dietAddFoodTitle
            : l10n.dietEditFoodTitle,
        style: TextStyle(color: theme.textColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dietMealLabel,
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in meals)
                  ChoiceChip(
                    key: Key('diet-meal-$m'),
                    label: Text(mealLabel(m)),
                    selected: _meal == m,
                    onSelected: (_) => setState(() => _meal = m),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _field(
              keyName: 'diet-name-field',
              controller: _nameController,
              label: l10n.dietFoodName,
              hint: l10n.dietFoodNameHint,
              theme: theme,
            ),
            const SizedBox(height: 10),
            _field(
              keyName: 'diet-calories-field',
              controller: _caloriesController,
              label: l10n.dietCaloriesLabel,
              hint: '0',
              theme: theme,
              numeric: true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    keyName: 'diet-protein-field',
                    controller: _proteinController,
                    label: l10n.dietProteinLabel,
                    hint: '0',
                    theme: theme,
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    keyName: 'diet-carbs-field',
                    controller: _carbsController,
                    label: l10n.dietCarbsLabel,
                    hint: '0',
                    theme: theme,
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    keyName: 'diet-fat-field',
                    controller: _fatController,
                    label: l10n.dietFatLabel,
                    hint: '0',
                    theme: theme,
                    numeric: true,
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: context.bodySmall.copyWith(color: theme.errorColor),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.dietCancel),
        ),
        TextButton(
          key: const Key('diet-save-button'),
          onPressed: () {
            final name = _nameController.text.trim();
            final calories = int.tryParse(_caloriesController.text.trim()) ?? 0;
            if (name.isEmpty || calories <= 0) {
              setState(() => _error = l10n.dietCaloriesInvalid);
              return;
            }
            Navigator.pop(
              context,
              DietEntryDraft(
                mealType: _meal,
                name: name,
                calories: calories,
                proteinG: _parseMacro(_proteinController),
                carbsG: _parseMacro(_carbsController),
                fatG: _parseMacro(_fatController),
              ),
            );
          },
          child: Text(
            l10n.dietSave,
            style: TextStyle(
              color: theme.accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _field({
    required String keyName,
    required TextEditingController controller,
    required String label,
    required String hint,
    required AppThemeData theme,
    bool numeric = false,
  }) {
    return TextField(
      key: Key(keyName),
      controller: controller,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      inputFormatters: numeric
          ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}'))]
          : null,
      style: context.bodyMedium.copyWith(color: theme.textColor),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        labelStyle: context.bodySmall,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
