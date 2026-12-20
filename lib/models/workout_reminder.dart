/// 健身提醒：每天固定时间，或在某个指定日期只提醒一次。
class WorkoutReminder {
  final int id;
  final int hour;
  final int minute;
  final bool repeatDaily;
  final DateTime? date; // repeatDaily=false 时的本地日期（只看年月日）
  final bool enabled;

  const WorkoutReminder({
    required this.id,
    required this.hour,
    required this.minute,
    required this.repeatDaily,
    this.date,
    this.enabled = true,
  });

  String get timeText =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// 从 [now] 起的下一次提醒时间；一次性提醒已过期返回 null。
  DateTime? nextOccurrence(DateTime now) {
    if (repeatDaily) {
      var candidate = DateTime(now.year, now.month, now.day, hour, minute);
      if (!candidate.isAfter(now)) {
        candidate = DateTime(now.year, now.month, now.day + 1, hour, minute);
      }
      return candidate;
    }
    final day = date;
    if (day == null) return null;
    final candidate = DateTime(day.year, day.month, day.day, hour, minute);
    return candidate.isAfter(now) ? candidate : null;
  }

  WorkoutReminder copyWith({
    int? id,
    int? hour,
    int? minute,
    bool? repeatDaily,
    DateTime? date,
    bool? enabled,
  }) {
    return WorkoutReminder(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeatDaily: repeatDaily ?? this.repeatDaily,
      date: repeatDaily == true ? null : (date ?? this.date),
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'hour': hour,
    'minute': minute,
    'repeatDaily': repeatDaily,
    'date': repeatDaily ? null : date?.toIso8601String(),
    'enabled': enabled,
  };

  factory WorkoutReminder.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] as String?;
    return WorkoutReminder(
      id: json['id'] as int? ?? 0,
      hour: (json['hour'] as int? ?? 20).clamp(0, 23),
      minute: (json['minute'] as int? ?? 0).clamp(0, 59),
      repeatDaily: json['repeatDaily'] as bool? ?? true,
      date: rawDate == null ? null : DateTime.tryParse(rawDate),
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutReminder &&
          other.id == id &&
          other.hour == hour &&
          other.minute == minute &&
          other.repeatDaily == repeatDaily &&
          other.date == date &&
          other.enabled == enabled;

  @override
  int get hashCode => Object.hash(id, hour, minute, repeatDaily, date, enabled);
}
