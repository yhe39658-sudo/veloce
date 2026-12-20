import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/providers/training_provider.dart';

/// 单次休息可指定时长（计划模式按动作取休息秒数），且不污染空闲态的默认休息。
void main() {
  late TrainingProvider provider;

  setUp(() {
    provider = TrainingProvider();
  });

  tearDown(() {
    provider.dispose();
  });

  group('TrainingProvider.startRest(durationSeconds: ...)', () {
    test('不传时长时仍用 setRestDuration 设置的全局默认值', () {
      provider.setRestDuration(60);
      provider.startExercise();
      provider.startRest();

      expect(provider.isResting, isTrue);
      expect(provider.restRemaining, 60);
      expect(provider.restDuration, 60);
    });

    test('传入时长时本次倒计时从该秒数开始', () {
      provider.setRestDuration(60);
      provider.startExercise();
      provider.startRest(durationSeconds: 30);

      expect(provider.isResting, isTrue);
      expect(provider.restRemaining, 30);
      expect(provider.restDuration, 30);
    });

    test('单次覆盖不会改掉全局默认，下次不传仍回落到默认值', () {
      provider.setRestDuration(60);
      provider.startExercise();
      provider.startRest(durationSeconds: 30);
      provider.skipRest();

      // 回到运动中：空闲/自由训练的全局默认值仍是 60。
      expect(provider.restDuration, 60);

      provider.startRest();
      expect(provider.restRemaining, 60);
      expect(provider.restDuration, 60);
    });

    test('下一次传入不同值的休息时长（90 秒）不会沿用上一次的 30 秒', () {
      provider.startExercise();
      provider.startRest(durationSeconds: 30);
      provider.skipRest();

      provider.startRest(durationSeconds: 90);
      expect(provider.restRemaining, 90);
      expect(provider.restDuration, 90);
    });

    test('暂停/恢复休息期间保持本次指定的时长', () {
      provider.setRestDuration(60);
      provider.startExercise();
      provider.startRest(durationSeconds: 45);
      provider.pauseRest();

      expect(provider.restDuration, 45);
      provider.resumeRest();
      expect(provider.isResting, isTrue);
      expect(provider.restRemaining, 45);
      expect(provider.restDuration, 45);
    });

    test('非运动中调用 startRest(durationSeconds:) 仍为 no-op', () {
      provider.setRestDuration(60);
      provider.startRest(durationSeconds: 30);

      expect(provider.state, TrainingState.idle);
      expect(provider.restDuration, 60);
      expect(provider.restRemaining, 0);
    });
  });
}
