import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class TrainingRpeResult {
  final int? rpe;
  final String note;
  const TrainingRpeResult({this.rpe, this.note = ''});
}

/// 训练结束的 RPE（1-10）+ 备注记录对话框。
Future<TrainingRpeResult?> showTrainingRpeDialog(
  BuildContext context, {
  required AppThemeData theme,
  required AppLocalizations l10n,
  int? initialRpe,
  String initialNote = '',
}) {
  return showDialog<TrainingRpeResult>(
    context: context,
    builder: (dialogContext) => _TrainingRpeDialog(
      theme: theme,
      l10n: l10n,
      initialRpe: initialRpe,
      initialNote: initialNote,
    ),
  );
}

class _TrainingRpeDialog extends StatefulWidget {
  final AppThemeData theme;
  final AppLocalizations l10n;
  final int? initialRpe;
  final String initialNote;

  const _TrainingRpeDialog({
    required this.theme,
    required this.l10n,
    this.initialRpe,
    this.initialNote = '',
  });

  @override
  State<_TrainingRpeDialog> createState() => _TrainingRpeDialogState();
}

class _TrainingRpeDialogState extends State<_TrainingRpeDialog> {
  late int? _rpe = widget.initialRpe;
  late final TextEditingController _note = TextEditingController(
    text: widget.initialNote,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final l10n = widget.l10n;
    return AlertDialog(
      backgroundColor: theme.surfaceColor,
      title: Text(
        l10n.trainingRpeTitle,
        style: TextStyle(color: theme.textColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.trainingRpeHint,
              style: TextStyle(color: theme.secondaryTextColor, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 1; i <= 10; i++)
                  ChoiceChip(
                    key: Key('training-rpe-$i'),
                    label: Text('$i'),
                    selected: _rpe == i,
                    showCheckmark: false,
                    selectedColor: theme.accentColor.withValues(alpha: 0.25),
                    onSelected: (_) => setState(() => _rpe = i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('training-note-field'),
              controller: _note,
              maxLines: 3,
              style: TextStyle(color: theme.textColor),
              decoration: InputDecoration(
                labelText: l10n.trainingNoteLabel,
                hintText: l10n.trainingNoteHint,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.widgetCancel),
        ),
        TextButton(
          key: const Key('training-rpe-save'),
          onPressed: () => Navigator.pop(
            context,
            TrainingRpeResult(rpe: _rpe, note: _note.text.trim()),
          ),
          child: Text(l10n.widgetConfirmButton),
        ),
      ],
    );
  }
}
