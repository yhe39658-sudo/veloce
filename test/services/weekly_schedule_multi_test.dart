import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/services/plan_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
  });

  test('每周同步多选：周一+周四各排一次，并触发未来排期补齐', () async {
    final repo = _FakeScheduleRepo();
    final provider = PlanProvider(repository: repo);
    await provider.scheduleWeeklyWeekdays('p1', [4, 1, 1]);
    expect(repo.assigned.map((d) => d.weekday).toSet(), {1, 4});
    expect(repo.assigned, hasLength(2));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final date in repo.assigned) {
      expect(date.isBefore(today), isFalse);
      expect(date.difference(today).inDays, lessThan(7));
    }
    expect(repo.ensureCalls, 1);
  });
}

class _FakeScheduleRepo extends PlanRepository {
  final List<DateTime> assigned = [];
  int ensureCalls = 0;

  @override
  Future<void> assignPlanToDate(String planId, DateTime date) async {
    assigned.add(date);
  }

  @override
  Future<int> ensureRecurringOccurrences({int weeksAhead = 12}) async {
    ensureCalls++;
    return 0;
  }

  @override
  Future<Map<DateTime, List<String>>> getPlansForMonth(DateTime month) async =>
      {};
}
