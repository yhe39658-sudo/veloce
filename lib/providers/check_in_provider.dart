import 'package:flutter/foundation.dart';

import '../services/check_in_service.dart';

/// 每日训练签到状态：手动签到 / 点「开始运动」自动签到共用一份。
class CheckInProvider extends ChangeNotifier {
  final CheckInService _service;
  final Set<String> _dates = {};
  bool _isLoaded = false;

  CheckInProvider({CheckInService? service})
    : _service = service ?? CheckInService();

  Set<String> get checkedInDates => Set.unmodifiable(_dates);
  bool get isLoaded => _isLoaded;
  bool isCheckedInOn(DateTime date) => _dates.contains(checkInDateKey(date));
  bool get checkedInToday => isCheckedInOn(DateTime.now());
  int get streak => calculateCheckInStreak(_dates, DateTime.now());

  Future<void> load() async {
    try {
      final dates = await _service.loadCheckedInDates();
      _dates
        ..clear()
        ..addAll(dates);
    } catch (e) {
      debugPrint('Failed to load check-ins: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// 今天签到。返回 true 表示这次新签成功；今天已经签过返回 false。
  Future<bool> checkInToday({String source = 'manual'}) async {
    final now = DateTime.now();
    final key = checkInDateKey(now);
    if (_dates.contains(key)) return false;
    try {
      final inserted = await _service.checkIn(now, source: source);
      if (inserted) {
        _dates.add(key);
        notifyListeners();
        return true;
      }
      // 可能是别处（或上次运行）已经签过，重新拉一遍保持状态一致。
      await load();
      return false;
    } catch (e) {
      debugPrint('Failed to check in: $e');
      return false;
    }
  }
}
