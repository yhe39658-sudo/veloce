import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/providers/training_provider.dart';

void main() {
  test('休息倒计时结束停在休息结束，长按确认后 3-2-1 才回到运动', () async {
    final provider = TrainingProvider();
    provider.setRestDuration(1);
    provider.startExercise();
    provider.startRest();
    expect(provider.isResting, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(provider.isRestEnded, isTrue);
    expect(provider.isExercising, isFalse);
    expect(provider.currentSet, 1);
    // 等待期间不会自动回运动。
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(provider.isRestEnded, isTrue);
    expect(provider.currentSet, 1);

    provider.confirmRestEnded();
    expect(provider.isPreparing, isTrue);
    expect(provider.prepareRemaining, 3);
    expect(provider.isExercising, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(provider.prepareRemaining, 2);
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    expect(provider.prepareRemaining, 1);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(provider.isExercising, isTrue);
    expect(provider.currentSet, 2);
    provider.dispose();
  }, timeout: const Timeout(Duration(seconds: 15)));

  test('倒计时中跳过休息：直接进入运动，不经过休息结束/预备倒数', () async {
    final provider = TrainingProvider();
    provider.setRestDuration(60);
    provider.startExercise();
    provider.startRest();
    provider.skipRest();
    expect(provider.isExercising, isTrue);
    expect(provider.isRestEnded, isFalse);
    expect(provider.isPreparing, isFalse);
    expect(provider.currentSet, 2);
    provider.dispose();
  });
}
