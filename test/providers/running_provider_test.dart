import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:workout_timer/models/cardio_mode.dart';
import 'package:workout_timer/models/run_record.dart';
import 'package:workout_timer/providers/running_provider.dart';
import 'package:workout_timer/services/run_repository.dart';
import 'package:workout_timer/services/running_location_source.dart';

void main() {
  late _FakeLocation location;
  late _FakeRunRepository repository;
  late RunningProvider provider;

  setUp(() {
    location = _FakeLocation();
    repository = _FakeRunRepository();
    provider = RunningProvider(
      repository: repository,
      locationSource: location,
    );
  });

  tearDown(() {
    provider.dispose();
    location.dispose();
  });

  test('定位开关关闭时不开始，给出 locationDisabled', () async {
    location.serviceEnabled = false;
    expect(await provider.start(), isFalse);
    expect(provider.status, RunningStatus.idle);
    expect(provider.startError, RunningStartError.locationDisabled);
    expect(location.permissionRequests, 0);
  });

  test('没有定位权限时不开始，给出 permissionDenied', () async {
    location.permission = LocationPermission.denied;
    location.requestResult = LocationPermission.denied;
    expect(await provider.start(), isFalse);
    expect(provider.status, RunningStatus.idle);
    expect(provider.startError, RunningStartError.permissionDenied);
    expect(location.permissionRequests, 1);
  });

  test('开始→收 GPS 点累计距离→暂停丢弃点→继续→结束保存', () async {
    expect(await provider.start(), isTrue);
    expect(provider.isRunning, isTrue);
    expect(provider.startedAt, isNotNull);

    final first = RunPoint(
      latitude: 39.9000,
      longitude: 116.4000,
      timestamp: _fixedTime,
    );
    location.add(first);
    await pumpEventQueue();
    expect(provider.route, hasLength(1));
    expect(provider.distanceMeters, 0);

    location.add(
      RunPoint(
        latitude: 39.9010,
        longitude: 116.4000,
        timestamp: _fixedTime,
        accuracy: 5,
      ),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(2));
    expect(provider.distanceMeters, closeTo(111.2, 0.5));

    // GPS 抖动（<1.5m）不累计也不入轨迹。
    location.add(
      RunPoint(latitude: 39.901001, longitude: 116.4000, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(2));

    provider.pause();
    expect(provider.isPaused, isTrue);
    location.add(
      RunPoint(latitude: 39.91, longitude: 116.40, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(2), reason: '暂停期间的定位点不该入轨迹');

    provider.resume();
    expect(provider.isRunning, isTrue);
    location.add(
      RunPoint(latitude: 39.9020, longitude: 116.4000, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(3));
    expect(provider.distanceMeters, closeTo(222.4, 1.0));

    final record = await provider.finishRun();
    expect(record, isNotNull);
    expect(record!.route, hasLength(3));
    expect(record.distanceMeters, closeTo(222.4, 1.0));
    expect(provider.status, RunningStatus.stopped);
    expect(provider.lastRecord, record);
    expect(repository.saved, hasLength(1));
    expect(provider.history, hasLength(1));
    expect(provider.history.first.id, record.id);
  });

  test('保存失败保留数据并可再次结束保存重试', () async {
    expect(await provider.start(), isTrue);
    location.add(
      RunPoint(latitude: 39.9, longitude: 116.4, timestamp: _fixedTime),
    );
    location.add(
      RunPoint(latitude: 39.901, longitude: 116.4, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    repository.failOnAdd = true;
    final failed = await provider.finishRun();
    expect(failed, isNull);
    expect(provider.saveError, isTrue);
    expect(provider.isPaused, isTrue);
    expect(provider.route, hasLength(2));
    expect(repository.saved, isEmpty);

    repository.failOnAdd = false;
    final retried = await provider.finishRun();
    expect(retried, isNotNull);
    expect(provider.isStopped, isTrue);
    expect(provider.saveError, isFalse);
    expect(repository.saved, hasLength(1));
    expect(provider.route, hasLength(2));
  });

  test('放弃本次跑步：回到空闲，不保存不入历史', () async {
    expect(await provider.start(), isTrue);
    location.add(
      RunPoint(latitude: 39.9, longitude: 116.4, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    await provider.discardRun();
    expect(provider.status, RunningStatus.idle);
    expect(provider.route, isEmpty);
    expect(provider.distanceMeters, 0);
    expect(repository.saved, isEmpty);
    expect(provider.history, isEmpty);
  });

  test('加载/删除历史；申请后台定位权限更新状态', () async {
    repository.saved.add(
      RunRecord(
        id: 'old',
        startedAt: DateTime(2026, 12, 18, 8),
        endedAt: DateTime(2026, 12, 18, 8, 20),
        durationSeconds: 1200,
        distanceMeters: 3000,
      ),
    );
    await provider.loadHistory();
    expect(provider.history, hasLength(1));
    await provider.deleteHistoryRecord('old');
    expect(provider.history, isEmpty);
    expect(repository.saved, isEmpty);

    location.permission = LocationPermission.whileInUse;
    await provider.refreshPermission();
    expect(provider.hasBackgroundLocationPermission, isFalse);
    location.requestResult = LocationPermission.always;
    final updated = await provider.requestBackgroundLocationPermission();
    expect(updated, LocationPermission.always);
    expect(provider.hasBackgroundLocationPermission, isTrue);
  });

  test('倒计时预热：prepareRun 已订阅 GPS 但不计时；GO 才计时并保留预热点', () async {
    expect(await provider.prepareRun(), isTrue);
    expect(provider.isPreparing, isTrue);
    expect(provider.isRunning, isFalse);
    expect(provider.startedAt, isNull);
    location.add(
      RunPoint(latitude: 39.9, longitude: 116.4, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(1));
    expect(provider.elapsedSeconds, 0);
    expect(provider.startedAt, isNull);

    provider.beginRunAfterCountdown();
    expect(provider.isPreparing, isFalse);
    expect(provider.isRunning, isTrue);
    expect(provider.startedAt, isNotNull);
    expect(provider.route, hasLength(1), reason: '倒计时期间等到的首个 GPS 点保留');
  });

  test('倒计时中途取消：退订 GPS 并清掉预热轨迹', () async {
    expect(await provider.prepareRun(), isTrue);
    location.add(
      RunPoint(latitude: 39.9, longitude: 116.4, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(1));
    provider.cancelPreparedRun();
    expect(provider.isPreparing, isFalse);
    expect(provider.status, RunningStatus.idle);
    expect(provider.route, isEmpty);
    location.add(
      RunPoint(latitude: 39.901, longitude: 116.4, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.route, isEmpty);
  });

  test('Android 定位设置优先 fused，保留 1 秒回调供无 GMS 时切换混合流', () {
    final settings = buildAndroidRunningSettings(
      notificationTitle: 't',
      notificationText: 'b',
    );
    expect(settings.forceLocationManager, isFalse);
    expect(settings.distanceFilter, 0);
    expect(settings.intervalDuration, const Duration(seconds: 1));
    expect(settings.accuracy, LocationAccuracy.high);
    expect(settings.foregroundNotificationConfig, isNotNull);
  });

  test('弱精度点不算有效定位，仍更新当前精度；精度改善后开始收点', () async {
    expect(await provider.start(), isTrue);
    @pragma('vm:prefer-inline')
    RunPoint point({required double lat, double? accuracy}) => RunPoint(
      latitude: lat,
      longitude: 116.4,
      timestamp: _fixedTime,
      accuracy: accuracy,
    );

    location.add(point(lat: 39.9, accuracy: 180));
    await pumpEventQueue();
    expect(provider.hasGpsFix, isFalse);
    expect(provider.route, isEmpty);
    expect(provider.gpsAccuracyMeters, 180);

    location.add(point(lat: 39.9002, accuracy: 12));
    await pumpEventQueue();
    expect(provider.hasGpsFix, isTrue);
    expect(provider.route, hasLength(1));
    expect(provider.gpsAccuracyMeters, 12);
    expect(provider.gpsStreamError, isFalse);
  });

  test('超过30米的网络粗点不入轨迹；真 GPS 更准后从新锚点开始', () async {
    expect(await provider.start(), isTrue);
    location.add(
      RunPoint(
        latitude: 39.9,
        longitude: 116.4,
        timestamp: _fixedTime,
        accuracy: 90,
      ),
    );
    await pumpEventQueue();
    expect(provider.route, isEmpty);
    expect(provider.hasGpsFix, isFalse);

    // 室内网络定位的坏首点 → 真 GPS 点差 >2km，但精度更好，必须换锚。
    location.add(
      RunPoint(
        latitude: 39.92,
        longitude: 116.4,
        timestamp: _fixedTime,
        accuracy: 8,
      ),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(1));
    expect(provider.route.last.latitude, 39.92);
    expect(provider.hasGpsFix, isTrue);
    expect(provider.distanceMeters, 0);

    location.add(
      RunPoint(
        latitude: 39.921,
        longitude: 116.4,
        timestamp: _fixedTime,
        accuracy: 8,
      ),
    );
    await pumpEventQueue();
    expect(provider.route, hasLength(2));
    expect(provider.distanceMeters, closeTo(111.2, 0.5));
  });

  test('定位流报错会标出 gpsStreamError；收到新点后清除', () async {
    expect(await provider.start(), isTrue);
    location.addError(Exception('gps unavailable'));
    await pumpEventQueue();
    expect(provider.gpsStreamError, isTrue);
    location.add(
      RunPoint(latitude: 39.9, longitude: 116.4, timestamp: _fixedTime),
    );
    await pumpEventQueue();
    expect(provider.gpsStreamError, isFalse);
  });

  test('游泳模式不走 GPS/权限：计时结束手动录入距离，历史按模式分开', () async {
    final swim = RunningProvider(
      repository: repository,
      locationSource: location,
      mode: CardioMode.swimming,
    );
    location.serviceEnabled = false;
    location.permission = LocationPermission.denied;
    location.requestResult = LocationPermission.denied;
    try {
      expect(await swim.start(), isTrue);
      expect(swim.isRunning, isTrue);
      expect(location.permissionRequests, 0);
      expect(swim.route, isEmpty);
      final record = await swim.finishRun(manualDistanceMeters: 1500);
      expect(record, isNotNull);
      expect(record!.mode, CardioMode.swimming);
      expect(record.distanceMeters, 1500);
      expect(record.route, isEmpty);
      expect(record.averagePaceSecondsPerKm, isNotNull);
      expect(repository.saved.single.mode, CardioMode.swimming);

      await provider.loadHistory();
      expect(provider.history, isEmpty, reason: '跑步模式历史不看游泳记录');
      await swim.loadHistory();
      expect(swim.history, hasLength(1));
    } finally {
      swim.dispose();
    }
  });
}

final _fixedTime = DateTime(2026, 12, 19, 8);

class _FakeLocation implements RunningLocationSource {
  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission requestResult = LocationPermission.whileInUse;
  int permissionRequests = 0;
  final StreamController<RunPoint> _controller =
      StreamController<RunPoint>.broadcast();

  void add(RunPoint point) => _controller.add(point);
  void addError(Object error) => _controller.addError(error);

  Future<void> dispose() => _controller.close();

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    permission = requestResult;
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

class _FakeRunRepository extends RunRepository {
  final List<RunRecord> saved = [];
  bool failOnAdd = false;

  @override
  Future<void> addRecord(RunRecord record) async {
    if (failOnAdd) throw Exception('fake save error');
    saved.add(record);
  }

  @override
  Future<List<RunRecord>> getAllRecords() async => List.of(saved);

  @override
  Future<void> deleteRecord(String id) async {
    saved.removeWhere((record) => record.id == id);
  }
}
