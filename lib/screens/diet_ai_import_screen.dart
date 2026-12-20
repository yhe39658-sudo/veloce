import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../models/diet_entry.dart';
import '../providers/diet_provider.dart';
import '../services/diet_text_parser.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';

/// 饮食计划 AI 导入：复制提示词 → 粘贴 AI 回复（JSON 或文字）→ 预览 → 导入。
class DietAiImportScreen extends StatefulWidget {
  const DietAiImportScreen({super.key});

  @override
  State<DietAiImportScreen> createState() => _DietAiImportScreenState();
}

class _DietAiImportScreenState extends State<DietAiImportScreen> {
  final TextEditingController _inputController = TextEditingController();
  List<DietEntryDraft>? _drafts;
  String? _error;
  bool _isImporting = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _mealLabel(String mealType) {
    final l10n = context.l10n;
    switch (mealType) {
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

  Future<void> _copyPrompt() async {
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    await Clipboard.setData(ClipboardData(text: buildDietAiPrompt(zh: zh)));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.dietAiPromptCopied)));
  }

  void _parse() {
    final l10n = context.l10n;
    final text = _inputController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _error = l10n.dietAiEmptyInput;
        _drafts = null;
      });
      return;
    }
    final parsed = parseDietInput(text);
    setState(() {
      _drafts = parsed;
      _error = parsed == null ? l10n.dietAiParseError : null;
    });
  }

  Future<void> _import() async {
    final drafts = _drafts;
    if (drafts == null || drafts.isEmpty || _isImporting) return;
    setState(() => _isImporting = true);
    try {
      final count = await context.read<DietProvider>().importDrafts(drafts);
      if (mounted) Navigator.pop(context, count);
    } catch (e) {
      debugPrint('Diet import failed: $e');
      if (mounted) {
        setState(() {
          _isImporting = false;
          _error = context.l10n.dietImportFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final prompt = buildDietAiPrompt(zh: zh);
    final drafts = _drafts;

    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.dietAiTitle,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dietAiPromptHeading,
              style: context.titleLarge.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.surfaceColorRaised,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              ),
              child: SelectableText(
                prompt,
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('diet-ai-copy-prompt'),
              onPressed: _copyPrompt,
              icon: const Icon(Icons.copy),
              label: Text(l10n.dietAiCopyPrompt),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.dietAiPasteHeading,
              style: context.titleLarge.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('diet-ai-input'),
              controller: _inputController,
              minLines: 6,
              maxLines: 12,
              decoration: InputDecoration(
                hintText: l10n.dietAiPasteHint,
                hintStyle: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
                border: const OutlineInputBorder(),
                errorText: _error,
                errorMaxLines: 3,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('diet-ai-parse-button'),
                onPressed: _parse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accentColor,
                  foregroundColor: theme.onAccentColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                child: Text(l10n.dietAiParse),
              ),
            ),
            if (drafts != null && drafts.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                l10n.dietAiPreviewHeading(drafts.length),
                key: const Key('diet-ai-preview-heading'),
                style: context.titleLarge.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final draft in drafts)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: theme.surfaceColorRaised,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              draft.name,
                              style: context.labelLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_mealLabel(draft.mealType)} · ${l10n.dietProtein} ${draft.proteinG}g · ${l10n.dietCarbs} ${draft.carbsG}g · ${l10n.dietFat} ${draft.fatG}g',
                              style: context.bodySmall.copyWith(
                                color: theme.secondaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.dietCaloriesUnit(draft.calories),
                        style: context.labelLarge.copyWith(
                          color: theme.accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('diet-ai-import-button'),
                  onPressed: _isImporting ? null : _import,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accentColor,
                    foregroundColor: theme.onAccentColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  child: Text(l10n.dietAiImportConfirm),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
