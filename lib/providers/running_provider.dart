import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../models/run_record.dart';
import '../models/cardio_mode.dart';
import '../services/run_repository.dart';
import '../services/running_location_source.dart';

enum RunningStatus { idle, running, paused, stopped }

enum RunningStartError {
  locationDisabled,
  permissionDenied,
  permissionDeniedForever,
}

/// 跑步模式状态机：计时、GPS 轨迹、距离/配速、保存与历史。
class RunningProvider extends ChangeNotifier {
  final RunRepository _repository;
  final RunningLocationSource _location;
  final Uuid _uuid = const Uuid();
  final CardioMode _mode;

  RunningStatus _status = RunningStatus.idle;
  DateTime? _startedAt;
  DateTime? _endedAt;
  int _elapsedSeconds = 0;
  double _distanceMeters = 0;
  List<RunPoint> _route = [];
  List<RunRecord> _history = [];
  RunRecord? _lastRecord;
  RunningStartError? _startError;
  bool _saveError = false;
  bool _isPreparing = false;
  double? _gpsAccuracyMeters;
  bool _gpsStreamError = false;
  bool _permissionChecked = false;
  LocationPermission? _permission;
  Timer? _ticker;
  StreamSubscription<RunPoint>? _positionSubscription;

  RunningProvider({
    RunRepository? repository,
    RunningLocationSource? locationSource,
    CardioMode mode = CardioMode.running,
  }) : _repository = repository ?? RunRepository(),
       _location = locationSource ?? GeolocatorRunningLocationSource(),
       _mode = mode;

  CardioMode get mode => _mode;
  bool get usesGps => _mode.usesGps;
  RunningStatus get status => _status;
  bool get isIdle => _status == RunningStatus.idle;
  bool get isRunning => _status == RunningStatus.running;
  bool get isPaused => _status == RunningStatus.paused;
  bool get isStopped => _status == RunningStatus.stopped;
  bool get isPreparing => _isPreparing;
  bool get isActive =>
      _status == RunningStatus.running || _status == RunningStatus.paused;
  DateTime? get startedAt => _startedAt;
  DateTime? get endedAt => _endedAt;
  int get elapsedSeconds => _elapsedSeconds;
  double get distanceMeters => _distanceMeters;
  List<RunPoint> get route => List.unmodifiable(_route);
  RunPoint? get lastPoint => _route.isEmpty ? null : _route.last;
  List<RunRecord> get history => List.unmodifiable(_history);
  RunRecord? get lastRecord => _lastRecord;
  RunningStartError? get startError => _startError;
  bool get saveError => _saveError;
  LocationPermission? get permission => _permission;
  bool get permissionChecked => _permissionChecked;
  bool get hasBackgroundLocationPermission =>
      _permission == LocationPermission.always;

  /// 最近一次收到的原始定位精度（米）；还没收到过点为 null。
  double? get gpsAccuracyMeters => _gpsAccuracyMeters;
  bool get gpsStreamError => _gpsStreamError;
  bool get hasGpsFix => _route.isNotEmpty;

  int? get averagePaceSecondsPerKm {
    if (_distanceMeters < 1) return null;
    return (_elapsedSeconds / (_distanceMeters / 1000)).round();
  }

  Future<void> loadHistory() async {
    final all = await _repository.getAllRecords();
    _history = all.where((record) => record.mode == _mode).toList();
    notifyListeners();
  }

  Future<void> refreshPermission() async {
    try {
      _permission = await _location.checkPermission();
      _permissionChecked = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to check location permission: $e');
    }
  }

  Future<LocationPermission?> requestLocationPermission() async {
    try {
      var permission = await _location.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _location.requestPermission();
      }
      _permission = permission;
      _permissionChecked = true;
      notifyListeners();
      return permission;
    } catch (e) {
      debugPrint('Failed to request location permission: $e');
      return _permission;
    }
  }

  /// 申请后台定位（Android 10+ 需在前台权限已授予后再申请「始终允许」）。
  Future<LocationPermission?> requestBackgroundLocationPermission() async {
    try {
      final permission = await _location.requestPermission();
      _permission = permission;
      _permissionChecked = true;
      notifyListeners();
      return permission;
    } catch (e) {
      debugPrint('Failed to request background location permission: $e');
      return _permission;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_status == RunningStatus.running) {
        _elapsedSeconds++;
        notifyListeners();
      }
    });
  }

  void _subscribeLocation() {
    _positionSubscription?.cancel();
    if (!_mode.usesGps) return;
    _positionSubscription = _location.positionStream.listen(
      _onPoint,
      onError: (Object e) {
        debugPrint('Location stream error: $e');
        _gpsStreamError = true;
        notifyListeners();
      },
    );
  }

  void _onPoint(RunPoint point) {
    if (_status != RunningStatus.running && !_isPreparing) return;
    _gpsAccuracyMeters = point.accuracy;
    _gpsStreamError = false;
    // 精度太差的点不当作有效定位（但精度值要显示给用户看）。
    if (point.accuracy != null && point.accuracy! > 100) {
      notifyListeners();
      return;
    }
    final last = _route.isEmpty ? null : _route.last;
    if (last != null) {
      final delta = haversineMeters(
        last.latitude,
        last.longitude,
        point.latitude,
        point.longitude,
      );
      // 小于 1.5 米视为 GPS 抖动。
      if (delta < 1.5) {
        notifyListeners();
        return;
      }
      if (delta > 500) {
        // 旧锚点可能是室内网络定位/粗糙首点；如果新点更准，就换锚点，
        // 不能永远拿坏点和真 GPS 比距离把后面所有点都丢掉。
        final lastAccuracy = last.accuracy;
        final isMoreAccurate = point.accuracy == null
            ? lastAccuracy == null
            : lastAccuracy == null || point.accuracy! <= lastAccuracy;
        if (!isMoreAccurate) {
          notifyListeners();
          return;
        }
        if (_route.length == 1) {
          _route[_route.length - 1] = point;
        } else {
          // 真正的大跳变（隧道/断网）不把直线硬连起来，保留已累计距离，另起一段。
          _route = [point];
        }
        notifyListeners();
        return;
      }
      _distanceMeters += delta;
    }
    _route.add(point);
    notifyListeners();
  }

  Future<bool> start() async {
    if (_status == RunningStatus.running || _status == RunningStatus.paused) {
      return true;
    }
    final prepared = await prepareRun();
    if (!prepared) return false;
    beginRunAfterCountdown();
    return true;
  }

  /// 倒计时开始前调用：检查定位开关/申请权限 → 先订阅 GPS 流等待首个定位点。
  /// 此时不计时、不入轨迹统计之外的动作；`beginRunAfterCountdown` 才开始计时。
  Future<bool> prepareRun() async {
    if (_status == RunningStatus.running || _status == RunningStatus.paused) {
      return true;
    }
    if (_isPreparing) return true;
    _startError = null;
    _saveError = false;
    _gpsAccuracyMeters = null;
    _gpsStreamError = false;
    notifyListeners();

    if (_mode.usesGps) {
      var serviceEnabled = false;
      try {
        serviceEnabled = await _location.isLocationServiceEnabled();
      } catch (e) {
        debugPrint('Failed to check location service: $e');
      }
      if (!serviceEnabled) {
        _startError = RunningStartError.locationDisabled;
        notifyListeners();
        return false;
      }

      final permission = await requestLocationPermission();
      if (permission == LocationPermission.denied) {
        _startError = RunningStartError.permissionDenied;
        notifyListeners();
        return false;
      }
      if (permission == LocationPermission.deniedForever) {
        _startError = RunningStartError.permissionDeniedForever;
        notifyListeners();
        return false;
      }
    }

    _startedAt = null;
    _endedAt = null;
    _elapsedSeconds = 0;
    _distanceMeters = 0;
    _route = [];
    _lastRecord = null;
    _isPreparing = true;
    _subscribeLocation();
    notifyListeners();
    return true;
  }

  /// 倒计时到 GO：开始计时（已收到的 GPS 点/距离保留）。
  void beginRunAfterCountdown() {
    if (!_isPreparing) return;
    _isPreparing = false;
    _startedAt = DateTime.now();
    _endedAt = null;
    _elapsedSeconds = 0;
    _status = RunningStatus.running;
    _startTicker();
    notifyListeners();
  }

  /// 倒计时中途取消：停止预热并回到空闲。
  void cancelPreparedRun() {
    if (!_isPreparing) return;
    _isPreparing = false;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _route = [];
    _distanceMeters = 0;
    _elapsedSeconds = 0;
    _gpsAccuracyMeters = null;
    _gpsStreamError = false;
    _status = RunningStatus.idle;
    notifyListeners();
  }

  void pause() {
    if (_status != RunningStatus.running) return;
    _status = RunningStatus.paused;
    _ticker?.cancel();
    _ticker = null;
    // 取消订阅而不是 pause：暂停期间的定位点直接丢弃，恢复后再重新订阅。
    _positionSubscription?.cancel();
    _positionSubscription = null;
    notifyListeners();
  }

  void resume() {
    if (_status != RunningStatus.paused) return;
    _status = RunningStatus.running;
    _startTicker();
    _subscribeLocation();
    notifyListeners();
  }

  Future<RunRecord?> finishRun({double? manualDistanceMeters}) async {
    if (!isActive || _startedAt == null) return null;
    _ticker?.cancel();
    _ticker = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    final endedAt = DateTime.now();
    final savedDistance = _mode == CardioMode.swimming
        ? (manualDistanceMeters ?? _distanceMeters)
        : _distanceMeters;
    final record = RunRecord(
      id: _uuid.v4(),
      startedAt: _startedAt!,
      endedAt: endedAt,
      durationSeconds: _elapsedSeconds,
      distanceMeters: savedDistance,
      route: List.unmodifiable(_route),
      mode: _mode,
    );
    try {
      await _repository.addRecord(record);
      _lastRecord = record;
      _endedAt = endedAt;
      _status = RunningStatus.stopped;
      _saveError = false;
      _history.insert(0, record);
      notifyListeners();
      return record;
    } catch (e) {
      debugPrint('Failed to save run record: $e');
      _saveError = true;
      // 保存失败：回到暂停态，保留数据；用户可继续或再次结束重试保存。
      _status = RunningStatus.paused;
      notifyListeners();
      return null;
    }
  }

  /// 放弃当前未保存的跑步，回到空闲。
  Future<void> discardRun() async {
    _ticker?.cancel();
    _ticker = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _status = RunningStatus.idle;
    _isPreparing = false;
    _startedAt = null;
    _endedAt = null;
    _elapsedSeconds = 0;
    _distanceMeters = 0;
    _route = [];
    _gpsAccuracyMeters = null;
    _gpsStreamError = false;
    _lastRecord = null;
    _startError = null;
    _saveError = false;
    notifyListeners();
  }

  /// 已保存后的「返回」：清空本次展示，历史仍保留。
  Future<void> reset() async {
    if (isActive) return;
    _status = RunningStatus.idle;
    _isPreparing = false;
    _startedAt = null;
    _endedAt = null;
    _elapsedSeconds = 0;
    _distanceMeters = 0;
    _route = [];
    _gpsAccuracyMeters = null;
    _gpsStreamError = false;
    _lastRecord = null;
    _startError = null;
    _saveError = false;
    notifyListeners();
  }

  Future<void> deleteHistoryRecord(String id) async {
    await _repository.deleteRecord(id);
    _history.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  Future<bool> openAppSettings() => _location.openAppSettings();

  Future<bool> openLocationSettings() => _location.openLocationSettings();

  @override
  void dispose() {
    _ticker?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }
}
