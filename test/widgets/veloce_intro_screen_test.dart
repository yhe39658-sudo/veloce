import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/screens/veloce_intro_screen.dart';

void main() {
  testWidgets('开场动画：黑底 logo → VELOCE 字标 → 1.6 秒后只回调一次', (tester) async {
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(home: VeloceIntroScreen(onFinished: () => finished++)),
    );
    await tester.pump();
    expect(find.byKey(const Key('veloce-intro-wordmark')), findsOneWidget);
    expect(find.text('VELOCE'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(finished, 0);

    await tester.pump(const Duration(milliseconds: 801));
    expect(finished, 0, reason: '不能提前结束');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(finished, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(finished, 1, reason: 'onFinished 只能触发一次');
  });

  testWidgets('开场时长可配置且默认在 1.2–1.8 秒内', (tester) async {
    const intro = VeloceIntroScreen(onFinished: _noop);
    expect(intro.duration.inMilliseconds, inInclusiveRange(1200, 1800));
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: VeloceIntroScreen(
          duration: const Duration(milliseconds: 1200),
          onFinished: () => finished++,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1199));
    expect(finished, 0);
    await tester.pump(const Duration(milliseconds: 2));
    await tester.pump();
    expect(finished, 1);
  });
}

void _noop() {}
