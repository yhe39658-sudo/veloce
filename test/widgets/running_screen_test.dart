import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/cardio_mode.dart';
import 'package:workout_timer/models/run_record.dart';
import 'package:workout_timer/providers/running_provider.dart';
import 'package:workout_timer/screens/running_screen.dart';
import 'package:workout_timer/services/run_repository.dart';
import 'package:workout_timer/services/running_location_source.dart';
import 'package:workout_timer/theme/theme_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('跑步页：开始→GPS 距离更新→暂停/继续→结束保存', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final location = _FakeLocation();
    final repository = _FakeRepo();
    final provider = RunningProvider(
      repository: repository,
      locationSource: location,
    );
    addTearDown(provider.dispose);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RunningScreen(provider: provider),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('开始跑步'), findsOneWidget);
    expect(find.text('开跑前设置'), findsOneWidget);
    expect(find.textContaining('精确位置'), findsWidgets);
    expect(find.textContaining('始终允许'), findsWidgets);
    expect(find.textContaining('电池优化白名单'), findsWidgets);
    expect(tester.takeException(), isNull);
    // 预热收到首个 ≤20m 的 fix 后才允许开跑。
    location.add(
      RunPoint(
        latitude: 39.9,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 19, 7, 59),
        accuracy: 8,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(provider.hasGpsFix, isTrue);
    final startRect = tester.getRect(find.byKey(const Key('run-start-button')));
    expect(startRect.width, greaterThan(350), reason: '开始按钮是整行胶囊，不是被裁的小圆');

    await tester.tap(find.byKey(const Key('run-start-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // 点开始 → 全屏 3-2-1 倒计时。倒计时期间已经开始等 GPS，但计时还没开始。
    expect(provider.isPreparing, isTrue);
    expect(provider.isRunning, isFalse);
    expect(find.byKey(const Key('run-countdown-3')), findsOneWidget);
    location.add(
      RunPoint(
        latitude: 39.9,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 19, 8),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(provider.route, hasLength(1));
    expect(provider.isRunning, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('run-countdown-2')), findsOneWidget);
    expect(provider.isRunning, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('run-countdown-1')), findsOneWidget);
    expect(provider.isRunning, isFalse);
    await tester.pump(const Duration(seconds: 1));
    // GO → 立即开始计时；GPS 预热期间收到的第一个点保留。
    expect(find.byKey(const Key('run-countdown-0')), findsOneWidget);
    expect(provider.isPreparing, isFalse);
    expect(provider.isRunning, isTrue);
    expect(provider.route, hasLength(1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('run-countdown-0')), findsNothing);
    expect(find.byKey(const Key('run-pause-button')), findsOneWidget);
    expect(find.byKey(const Key('run-finish-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
    // 高屏时地图吃满剩余高度，操作栏贴近屏幕底部，不再堆在中间留大洞。
    expect(tester.getRect(find.byType(FlutterMap)).height, greaterThan(300));
    final finishRect = tester.getRect(
      find.byKey(const Key('run-finish-button')),
    );
    expect(finishRect.bottom, greaterThan(980));
    expect(finishRect.right, lessThanOrEqualTo(430));

    location.add(
      RunPoint(
        latitude: 39.901,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 19, 8, 1),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('111 m'), findsOneWidget);

    await tester.tap(find.byKey(const Key('run-pause-button')));
    await tester.pump();
    expect(provider.isPaused, isTrue);
    await tester.tap(find.byKey(const Key('run-pause-button')));
    await tester.pump();
    expect(provider.isRunning, isTrue);

    await tester.tap(find.byKey(const Key('run-finish-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('run-finish-confirm-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('run-finish-confirm-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(provider.isStopped, isTrue);
    expect(repository.saved, hasLength(1));
    expect(find.text('已保存'), findsOneWidget);
    expect(find.byKey(const Key('run-done-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('run-done-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(provider.isIdle, isTrue);
    expect(find.text('开始跑步'), findsOneWidget);
  });

  testWidgets('双击进入（autoStart）：定位已授权时自动进入 3-2-1 倒计时', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final location = _FakeLocation();
    final provider = RunningProvider(
      repository: _FakeRepo(),
      locationSource: location,
    );
    addTearDown(provider.dispose);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RunningScreen(provider: provider, autoStart: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(provider.isPreparing, isTrue);
    expect(provider.isRunning, isFalse);
    // 倒计时等待首个 ≤20m 的 fix。
    location.add(
      RunPoint(
        latitude: 39.9,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 19, 8),
        accuracy: 8,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('run-countdown-3')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(provider.isPreparing, isFalse);
    expect(provider.isRunning, isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('run-countdown-0')), findsNothing);
    await provider.discardRun();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('双击进入（autoStart）：未授权时停在设置页，不自动弹权限框', (tester) async {
    final location = _FakeLocation(permission: LocationPermission.denied);
    final provider = RunningProvider(
      repository: _FakeRepo(),
      locationSource: location,
    );
    addTearDown(provider.dispose);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RunningScreen(provider: provider, autoStart: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('开始跑步'), findsOneWidget);
    expect(find.byKey(const Key('run-countdown-3')), findsNothing);
    expect(location.requestCount, 0);
    expect(provider.isRunning, isFalse);
  });

  testWidgets('GPS 状态：≤20m 才可开跑；弱信号不显示已定位，也不计入距离', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final location = _FakeLocation();
    final provider = RunningProvider(
      repository: _FakeRepo(),
      locationSource: location,
    );
    addTearDown(provider.dispose);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RunningScreen(provider: provider),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('正在定位…'), findsOneWidget);
    expect(find.text('0 m'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
    expect(find.textContaining('当前精度'), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('run-start-button')))
          .onPressed,
      isNull,
    );

    // 收到一个精度差的点：只作地图大致预览，显示「信号弱」，不显示已定位/精度数字。
    location.add(
      RunPoint(
        latitude: 39.9,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 20, 9),
        accuracy: 180,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('信号弱，去开阔处'), findsWidgets);
    expect(find.textContaining('当前精度'), findsNothing);
    expect(provider.route, isEmpty);
    expect(provider.hasGpsFix, isFalse);

    // 28m 仍不够开跑阈值，不显示已定位。
    location.add(
      RunPoint(
        latitude: 39.9002,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 20, 9, 0, 1),
        accuracy: 28,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('GPS 已定位'), findsNothing);
    expect(find.text('信号弱，去开阔处'), findsWidgets);
    expect(provider.hasGpsFix, isFalse);

    location.add(
      RunPoint(
        latitude: 39.9012,
        longitude: 116.4,
        timestamp: DateTime(2026, 12, 20, 9, 0, 2),
        accuracy: 12,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('当前精度 ±12 米'), findsOneWidget);
    expect(find.text('GPS 已定位'), findsOneWidget);
    expect(find.text('当前精度 ±12 米'), findsOneWidget);
    expect(find.text('0 m'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('run-start-button')))
          .onPressed,
      isNotNull,
    );

    await provider.discardRun();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('游泳模式：不弹 GPS 权限、自动倒计时，结束录入 1.5km 保存', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final location = _FakeLocation(permission: LocationPermission.denied)
      ..serviceEnabled = false;
    final repository = _FakeRepo();
    final provider = RunningProvider(
      repository: repository,
      locationSource: location,
      mode: CardioMode.swimming,
    );
    addTearDown(provider.dispose);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RunningScreen(provider: provider, autoStart: true),
        ),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('run-countdown-3')), findsOneWidget);
    expect(location.requestCount, 0);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(provider.isRunning, isTrue);
    expect(find.byType(FlutterMap), findsNothing);
    expect(find.text('游泳模式'), findsWidgets);
    expect(find.byKey(const Key('run-duration-value')), findsOneWidget);

    await tester.tap(find.byKey(const Key('run-finish-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('run-swim-distance-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('run-swim-distance-field')),
      '1.5',
    );
    await tester.tap(find.byKey(const Key('run-swim-distance-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(provider.isStopped, isTrue);
    expect(repository.saved.single.mode, CardioMode.swimming);
    expect(repository.saved.single.distanceMeters, 1500);
    expect(find.byKey(const Key('run-done-button')), findsOneWidget);
    expect(find.byType(FlutterMap), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

class _FakeLocation implements RunningLocationSource {
  LocationPermission permission;
  int requestCount = 0;
  bool serviceEnabled = true;

  _FakeLocation({this.permission = LocationPermission.whileInUse});

  final StreamController<RunPoint> _controller =
      StreamController<RunPoint>.broadcast();

  void add(RunPoint point) => _controller.add(point);

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requestCount++;
    return permission;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Stream<RunPoint> get positionStream => _controller.stream;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<RunPoint?> getLastKnownPosition() async => null;
}

class _FakeRepo extends RunRepository {
  final List<RunRecord> saved = [];

  @override
  Future<void> addRecord(RunRecord record) async => saved.add(record);

  @override
  Future<List<RunRecord>> getAllRecords() async => List.of(saved);
}
