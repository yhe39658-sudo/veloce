import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/context_l10n.dart';
import '../services/user_preferences_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';

/// 个人资料：年龄、身高、体重、有无伤病。
///
/// 首次进入 App 时在引导流程后展示（可跳过）；设置页的「个人资料」入口重新
/// 打开同一页面补填/修改。体重沿用既有 `pref_body_weight`，与统计/自重系数共用。
class ProfileSetupScreen extends StatefulWidget {
  /// true = 首次启动的资料引导（显示「跳过」）；false = 从设置进入编辑。
  final bool isFirstRun;

  /// true = 嵌入「我的资料」合并页，不画自己的 AppBar。
  final bool embedded;

  const ProfileSetupScreen({
    super.key,
    this.isFirstRun = false,
    this.embedded = false,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final UserPreferencesService _preferencesService = UserPreferencesService();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _injuryNotesController = TextEditingController();

  UserPreferences _preferences = const UserPreferences();
  bool _isLoading = true;
  bool _hasInjury = false;
  String _gender = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await _preferencesService.loadPreferences();
    if (!mounted) return;
    setState(() {
      _preferences = prefs;
      _hasInjury = prefs.hasInjury;
      _gender = prefs.gender;
      if (prefs.age > 0) _ageController.text = '${prefs.age}';
      if (prefs.heightCm > 0) {
        _heightController.text = _trimNumber(prefs.heightCm);
      }
      if (prefs.bodyWeight > 0) {
        _weightController.text = _trimNumber(prefs.bodyWeight);
      }
      _injuryNotesController.text = prefs.injuryNotes;
      _isLoading = false;
    });
  }

  String _trimNumber(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _injuryNotesController.dispose();
    super.dispose();
  }

  Future<void> _markSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(UserPreferencesService.profileSetupDoneKey, true);
  }

  Future<void> _skip() async {
    await _markSetupDone();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final l10n = context.l10n;
    final ageText = _ageController.text.trim();
    final heightText = _heightController.text.trim();
    final weightText = _weightController.text.trim();

    final age = ageText.isEmpty ? 0 : int.tryParse(ageText);
    if (age == null || (age != 0 && (age < 10 || age > 120))) {
      _showError(l10n.profileInvalidAge);
      return;
    }

    final height = heightText.isEmpty ? 0.0 : double.tryParse(heightText);
    if (height == null || (height != 0 && (height < 100 || height > 250))) {
      _showError(l10n.profileInvalidHeight);
      return;
    }

    final weight = weightText.isEmpty ? 0.0 : double.tryParse(weightText);
    if (weight == null || (weight != 0 && (weight < 20 || weight > 300))) {
      _showError(l10n.profileInvalidWeight);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final updated = _preferences.copyWith(
        age: age,
        heightCm: height,
        bodyWeight: weight,
        hasInjury: _hasInjury,
        gender: _gender,
        injuryNotes: _hasInjury ? _injuryNotesController.text.trim() : '',
      );
      await _preferencesService.savePreferences(updated);
      await _markSetupDone();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Failed to save profile: $e');
      if (mounted) _showError(l10n.prefSaveFailed);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;

    final scaffold = Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: !widget.isFirstRun,
              iconTheme: IconThemeData(color: theme.textColor),
              actions: [
                if (widget.isFirstRun)
                  TextButton(
                    key: const Key('profile-skip-button'),
                    onPressed: _skip,
                    child: Text(
                      l10n.profileSkip,
                      style: context.labelLarge.copyWith(
                        color: theme.secondaryTextColor,
                      ),
                    ),
                  ),
              ],
              title: Text(
                l10n.profileTitle,
                style: context.headlineMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.textColor,
                ),
              ),
            ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: theme.accentColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isFirstRun
                        ? l10n.profileFirstRunHeading
                        : l10n.profileEditHeading,
                    style: context.headlineLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.profileSubheading,
                    style: context.bodyMedium.copyWith(
                      color: theme.secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildCard(
                    theme,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profileGenderLabel,
                          style: context.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInjuryChoice(
                                key: const Key('profile-gender-male'),
                                label: l10n.profileGenderMale,
                                selected: _gender == 'male',
                                theme: theme,
                                onTap: () => setState(() => _gender = 'male'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildInjuryChoice(
                                key: const Key('profile-gender-female'),
                                label: l10n.profileGenderFemale,
                                selected: _gender == 'female',
                                theme: theme,
                                onTap: () => setState(() => _gender = 'female'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildNumberField(
                                key: const Key('profile-age-field'),
                                controller: _ageController,
                                label: l10n.profileAgeLabel,
                                hint: l10n.profileAgeHint,
                                suffix: l10n.profileAgeUnit,
                                theme: theme,
                                allowDecimal: false,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildNumberField(
                                key: const Key('profile-height-field'),
                                controller: _heightController,
                                label: l10n.profileHeightLabel,
                                hint: l10n.profileHeightHint,
                                suffix: l10n.profileHeightUnit,
                                theme: theme,
                                allowDecimal: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildNumberField(
                          key: const Key('profile-weight-field'),
                          controller: _weightController,
                          label: l10n.profileWeightLabel,
                          hint: l10n.profileWeightHint,
                          suffix: l10n.profileWeightUnit,
                          theme: theme,
                          allowDecimal: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildCard(
                    theme,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profileInjuryQuestion,
                          style: context.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInjuryChoice(
                                key: const Key('profile-no-injury'),
                                label: l10n.profileNoInjury,
                                selected: !_hasInjury,
                                theme: theme,
                                onTap: () => setState(() => _hasInjury = false),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildInjuryChoice(
                                key: const Key('profile-has-injury'),
                                label: l10n.profileHasInjury,
                                selected: _hasInjury,
                                theme: theme,
                                onTap: () => setState(() => _hasInjury = true),
                              ),
                            ),
                          ],
                        ),
                        if (_hasInjury) ...[
                          const SizedBox(height: 12),
                          TextField(
                            key: const Key('profile-injury-notes-field'),
                            controller: _injuryNotesController,
                            maxLines: 3,
                            decoration: _inputDecoration(
                              theme,
                              hint: l10n.profileInjuryNotesHint,
                            ),
                            style: context.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      key: const Key('profile-save-button'),
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.accentColor,
                        foregroundColor: theme.onAccentColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusLg,
                          ),
                        ),
                      ),
                      child: Text(
                        l10n.profileSave,
                        style: context.titleLarge.copyWith(
                          color: theme.onAccentColor,
                        ),
                      ),
                    ),
                  ),
                  if (widget.isFirstRun) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        key: const Key('profile-skip-link'),
                        onPressed: _skip,
                        child: Text(
                          l10n.profileSkipForNow,
                          style: context.bodyMedium.copyWith(
                            color: theme.secondaryTextColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
    if (!widget.isFirstRun) return scaffold;
    // 首次资料页：系统返回等同「跳过」——也标记已处理，不再反复弹。
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _skip();
      },
      child: scaffold,
    );
  }

  Widget _buildCard(AppThemeData theme, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      decoration: BoxDecoration(
        color: theme.surfaceColorRaised,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: AppElevation.resting(theme.shadowColor),
      ),
      child: child,
    );
  }

  Widget _buildNumberField({
    Key? key,
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
    required AppThemeData theme,
    required bool allowDecimal,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          key: key,
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(allowDecimal ? r'^\d*\.?\d{0,1}' : r'^\d*'),
            ),
          ],
          decoration: _inputDecoration(theme, hint: hint, suffix: suffix),
          style: context.bodyLarge,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    AppThemeData theme, {
    required String hint,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: context.bodyMedium.copyWith(
        color: theme.secondaryTextColor.withValues(alpha: 0.5),
      ),
      suffixText: suffix,
      suffixStyle: context.bodyMedium.copyWith(color: theme.secondaryTextColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        borderSide: BorderSide(color: theme.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        borderSide: BorderSide(color: theme.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        borderSide: BorderSide(color: theme.accentColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  Widget _buildInjuryChoice({
    Key? key,
    required String label,
    required bool selected,
    required AppThemeData theme,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? theme.accentColor
                : theme.accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
          ),
          child: Text(
            label,
            style: context.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ? theme.onAccentColor : theme.accentColor,
            ),
          ),
        ),
      ),
    );
  }
}
