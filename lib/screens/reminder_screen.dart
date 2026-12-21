import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/context_l10n.dart';
import '../models/workout_reminder.dart';
import '../services/workout_reminder_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';

/// 健身提醒设置：添加/编辑/开关/删除「每天」或「指定日期」的本地通知。
class ReminderScreen extends StatefulWidget {
  final WorkoutReminderService? service;

  const ReminderScreen({super.key, this.service});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late final WorkoutReminderService _service =
      widget.service ?? WorkoutReminderService();
  List<WorkoutReminder> _reminders = [];
  bool _isLoading = true;
  final TextEditingController _messageController = TextEditingController();
  String _customMessage = '';

  @override
  void initState() {
    super.initState();
    _loadCustomMessage();
    _load();
  }

  Future<void> _loadCustomMessage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _customMessage = prefs.getString('custom_message') ?? '';
        _messageController.text = _customMessage;
      });
    } catch (e) {
      debugPrint('Failed to load custom reminder message: $e');
    }
  }

  Future<void> _saveCustomMessage(String value) async {
    _customMessage = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('custom_message', value);
    } catch (e) {
      debugPrint('Failed to save custom reminder message: $e');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final reminders = await _service.loadReminders();
    if (!mounted) return;
    setState(() {
      _reminders = reminders;
      _isLoading = false;
    });
  }

  String _reminderSummary(WorkoutReminder reminder) {
    if (reminder.repeatDaily) {
      return '${context.l10n.reminderDaily} · ${reminder.timeText}';
    }
    final date = reminder.date;
    final dateText = date == null
        ? '--'
        : '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return '${context.l10n.reminderOnce} · $dateText ${reminder.timeText}';
  }

  Future<void> _openEditor([WorkoutReminder? existing]) async {
    final draft = await showDialog<_ReminderDraft>(
      context: context,
      builder: (context) => _ReminderEditorDialog(existing: existing),
    );
    if (draft == null || !mounted) return;

    final now = DateTime.now();
    if (!draft.repeatDaily) {
      final date = draft.date;
      if (date == null) return;
      final candidate = DateTime(
        date.year,
        date.month,
        date.day,
        draft.hour,
        draft.minute,
      );
      if (!candidate.isAfter(now)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.reminderTimePast)));
        return;
      }
    }

    await _service.requestNotificationPermission();
    await _service.requestExactAlarmPermission();
    try {
      if (existing == null) {
        await _service.addReminder(
          hour: draft.hour,
          minute: draft.minute,
          repeatDaily: draft.repeatDaily,
          date: draft.date,
        );
      } else {
        final updated = WorkoutReminder(
          id: existing.id,
          hour: draft.hour,
          minute: draft.minute,
          repeatDaily: draft.repeatDaily,
          date: draft.repeatDaily ? null : draft.date,
          enabled: existing.enabled,
        );
        await _service.updateReminder(updated);
      }
      await _load();
      if (!mounted) return;
      final sample = _reminders.isNotEmpty
          ? _reminders.last
          : WorkoutReminder(
              id: 0,
              hour: draft.hour,
              minute: draft.minute,
              repeatDaily: draft.repeatDaily,
              date: draft.date,
            );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.reminderSaved(
              _reminderSummary(
                existing == null
                    ? sample
                    : _reminders.firstWhere(
                        (r) => r.id == existing.id,
                        orElse: () => sample,
                      ),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to save reminder: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.reminderSaveFailed)),
        );
      }
    }
  }

  Future<void> _toggle(WorkoutReminder reminder, bool value) async {
    await _service.updateReminder(reminder.copyWith(enabled: value));
    await _load();
  }

  Future<void> _delete(WorkoutReminder reminder) async {
    await _service.deleteReminder(reminder.id);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.reminderDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.reminderTitle,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: TextField(
              key: const Key('reminder-custom-message-field'),
              controller: _messageController,
              style: TextStyle(color: theme.textColor),
              maxLength: 120,
              onChanged: _saveCustomMessage,
              decoration: InputDecoration(
                labelText: l10n.settingsCustomMessageSection,
                hintText: l10n.settingsCustomMessageHint,
                hintStyle: TextStyle(color: theme.secondaryTextColor),
                filled: true,
                fillColor: theme.surfaceColorRaised,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(color: theme.accentColor),
                  )
                : _reminders.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            size: 56,
                            color: theme.accentColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.reminderEmptyTitle,
                            style: context.titleLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.reminderEmptyBody,
                            textAlign: TextAlign.center,
                            style: context.bodyMedium.copyWith(
                              color: theme.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                    itemCount: _reminders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final reminder = _reminders[index];
                      return Material(
                        key: Key('reminder-item-${reminder.id}'),
                        color: theme.surfaceColorRaised,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusXl,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            16,
                            6,
                            8,
                            6,
                          ),
                          onTap: () => _openEditor(reminder),
                          title: Text(
                            reminder.timeText,
                            style: context.headlineLarge.copyWith(
                              fontWeight: FontWeight.w700,
                              color: reminder.enabled
                                  ? theme.textColor
                                  : theme.secondaryTextColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          subtitle: Text(
                            reminder.repeatDaily
                                ? l10n.reminderDaily
                                : l10n.reminderOnceOn(
                                    _dateLabel(
                                      reminder.date,
                                      l10n.reminderOnce,
                                    ),
                                  ),
                            style: context.bodySmall.copyWith(
                              color: theme.secondaryTextColor,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                key: Key('reminder-switch-${reminder.id}'),
                                value: reminder.enabled,
                                activeThumbColor: theme.accentColor,
                                onChanged: (value) => _toggle(reminder, value),
                              ),
                              IconButton(
                                key: Key('reminder-delete-${reminder.id}'),
                                tooltip: l10n.reminderDeleteTooltip,
                                onPressed: () => _delete(reminder),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: theme.errorColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('reminder-add-button'),
        onPressed: () => _openEditor(),
        backgroundColor: theme.accentColor,
        foregroundColor: theme.onAccentColor,
        icon: const Icon(Icons.add_alarm),
        label: Text(l10n.reminderAdd),
      ),
    );
  }

  String _dateLabel(DateTime? date, String fallback) {
    if (date == null) return fallback;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _ReminderDraft {
  final int hour;
  final int minute;
  final bool repeatDaily;
  final DateTime? date;

  const _ReminderDraft({
    required this.hour,
    required this.minute,
    required this.repeatDaily,
    this.date,
  });
}

class _ReminderEditorDialog extends StatefulWidget {
  final WorkoutReminder? existing;

  const _ReminderEditorDialog({this.existing});

  @override
  State<_ReminderEditorDialog> createState() => _ReminderEditorDialogState();
}

class _ReminderEditorDialogState extends State<_ReminderEditorDialog> {
  late int _hour;
  late int _minute;
  late bool _repeatDaily;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final now = DateTime.now();
    _hour = existing?.hour ?? 20;
    _minute = existing?.minute ?? 0;
    _repeatDaily = existing?.repeatDaily ?? true;
    final existingDate = existing?.date;
    _date = existingDate ?? DateTime(now.year, now.month, now.day + 1);
  }

  String get _timeText =>
      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

  String get _dateText =>
      '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = _date.isBefore(today) ? _date : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: firstDate,
      lastDate: today.add(const Duration(days: 365 * 3)),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    return AlertDialog(
      backgroundColor: theme.surfaceColor,
      title: Text(
        widget.existing == null
            ? l10n.reminderNewTitle
            : l10n.reminderEditTitle,
        style: TextStyle(color: theme.textColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reminderTimeLabel,
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              key: const Key('reminder-time-button'),
              onPressed: _pickTime,
              icon: Icon(Icons.schedule, color: theme.accentColor),
              label: Text(
                _timeText,
                style: context.headlineLarge.copyWith(
                  color: theme.textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.reminderRepeatLabel,
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                _choice(
                  key: const Key('reminder-repeat-daily'),
                  label: l10n.reminderDaily,
                  selected: _repeatDaily,
                  theme: theme,
                  onTap: () => setState(() => _repeatDaily = true),
                ),
                _choice(
                  key: const Key('reminder-repeat-once'),
                  label: l10n.reminderOnce,
                  selected: !_repeatDaily,
                  theme: theme,
                  onTap: () => setState(() => _repeatDaily = false),
                ),
              ],
            ),
            if (!_repeatDaily) ...[
              const SizedBox(height: 16),
              Text(
                l10n.reminderDateLabel,
                style: context.bodySmall.copyWith(
                  color: theme.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                key: const Key('reminder-date-button'),
                onPressed: _pickDate,
                icon: Icon(Icons.event, color: theme.accentColor),
                label: Text(
                  _dateText,
                  style: context.bodyMedium.copyWith(color: theme.textColor),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.reminderCancel),
        ),
        TextButton(
          key: const Key('reminder-save-button'),
          onPressed: () => Navigator.pop(
            context,
            _ReminderDraft(
              hour: _hour,
              minute: _minute,
              repeatDaily: _repeatDaily,
              date: _repeatDaily
                  ? null
                  : DateTime(_date.year, _date.month, _date.day),
            ),
          ),
          child: Text(
            l10n.reminderSave,
            style: TextStyle(
              color: theme.accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _choice({
    Key? key,
    required String label,
    required bool selected,
    required AppThemeData theme,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.accentColor
              : theme.accentColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
        ),
        child: Text(
          label,
          style: context.labelLarge.copyWith(
            color: selected ? theme.onAccentColor : theme.accentColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
