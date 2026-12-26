import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../core/service_locator.dart';
import '../l10n/app_localizations.dart';
import '../models/run_record.dart';
import 'timer_service.dart';

/// 可注入的定位来源：生产用 geolocator，测试用假实现。
abstract class RunningLocationSource {
  Future<bool> isLocationServiceEnabled();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Stream<RunPoint> get positionStream;
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();

  /// 优先返回系统缓存的最后位置（可能来自网络/基站，精度一般），用于开跑前先出图。
  Future<RunPoint?> getLastKnownPosition() async => null;
}

/// 真机 GPS：前台高精度定位 + Android 前台服务通知，锁屏/切后台继续收点。
class GeolocatorRunningLocationSource implements RunningLocationSource {
  AppLocalizations? _l10n() {
    try {
      final locale = ServiceLocator.get<ValueNotifier<Locale>>().value;
      return lookupAppLocalizations(locale);
    } catch (_) {
      return lookupAppLocalizations(const Locale('zh'));
    }
  }

  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  @override
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  @override
  Stream<RunPoint> get positionStream {
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (isAndroid) return _androidFusedWithHybridFallback();
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      ),
    ).map(_fromPosition);
  }

  RunPoint _fromPosition(Position position) => RunPoint(
    latitude: position.latitude,
    longitude: position.longitude,
    timestamp: position.timestamp,
    accuracy: position.accuracy,
    speedMps: position.speed,
    headingDegrees: position.heading,
  );

  RunPoint? _fromNativeMap(Map<String, dynamic> map) {
    final lat = (map['latitude'] as num?)?.toDouble();
    final lng = (map['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    final millis = (map['timestamp'] as num?)?.toInt();
    return RunPoint(
      latitude: lat,
      longitude: lng,
      timestamp: millis != null && millis > 0
          ? DateTime.fromMillisecondsSinceEpoch(millis)
          : DateTime.now(),
      accuracy: (map['accuracy'] as num?)?.toDouble(),
      speedMps: (map['speed'] as num?)?.toDouble(),
      headingDegrees: (map['heading'] as num?)?.toDouble(),
    );
  }

  /// Android：优先 Google Fused（geolocator 默认路径）；无 GMS/3 秒没有点时，
  /// 自动切到系统 LocationManager 的 GPS + NETWORK（Wi-Fi/基站）混合流。
  Stream<RunPoint> _androidFusedWithHybridFallback() {
    late StreamController<RunPoint> controller;
    StreamSubscription<Position>? fusedSub;
    StreamSubscription<Map<String, dynamic>>? hybridSub;
    Timer? fallbackTimer;
    var fusedGotPoint = false;
    var hybridStarted = false;

    void startHybrid() {
      if (hybridStarted) return;
      hybridStarted = true;
      fusedSub?.cancel();
      fusedSub = null;
      hybridSub = TimerService.hybridLocationController.stream.listen((map) {
        final point = _fromNativeMap(map);
        if (point != null) controller.add(point);
      });
      TimerService.startHybridLocationUpdates();
    }

    controller = StreamController<RunPoint>(
      onListen: () {
        final l10n = _l10n();
        try {
          final settings = buildAndroidRunningSettings(
            notificationTitle:
                l10n?.runningNotificationTitle ?? 'Veloce 正在记录跑步',
            notificationText: l10n?.runningNotificationText ?? '正在记录 GPS 轨迹',
          );
          fusedSub = Geolocator.getPositionStream(locationSettings: settings)
              .listen(
                (position) {
                  fusedGotPoint = true;
                  controller.add(_fromPosition(position));
                },
                onError: (Object e) {
                  debugPrint('Fused location unavailable, using hybrid: $e');
                  startHybrid();
                },
              );
          fallbackTimer = Timer(const Duration(seconds: 3), () {
            if (!fusedGotPoint && !controller.isClosed) startHybrid();
          });
        } catch (e) {
          debugPrint('Fused location start failed, using hybrid: $e');
          startHybrid();
        }
      },
      onCancel: () async {
        fallbackTimer?.cancel();
        await fusedSub?.cancel();
        await hybridSub?.cancel();
        if (hybridStarted) await TimerService.stopHybridLocationUpdates();
      },
    );
    return controller.stream;
  }

  @override
  Future<RunPoint?> getLastKnownPosition() async {
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (isAndroid) {
      final native = await TimerService.getLastKnownLocation();
      if (native != null) {
        final point = _fromNativeMap(native);
        if (point != null) return point;
      }
    }
    try {
      final position = await Geolocator.getLastKnownPosition();
      return position == null ? null : _fromPosition(position);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}

/// 真机跑步定位设置。
///
/// 国产 Android 手机很多没有可用的 Google Play 服务，FusedLocationProvider
/// 会一直不返回点；强制走系统 LocationManager（GPS/网络 provider）。
/// distanceFilter 设 0：第一秒就允许出点，由 RunningProvider 自己做抖动过滤，
/// 避免等走出 3 米才收到第一个点。
@visibleForTesting
AndroidSettings buildAndroidRunningSettings({
  required String notificationTitle,
  required String notificationText,
  bool forceLocationManager = false,
}) => AndroidSettings(
  accuracy: LocationAccuracy.high,
  distanceFilter: 0,
  intervalDuration: const Duration(seconds: 1),
  forceLocationManager: forceLocationManager,
  foregroundNotificationConfig: ForegroundNotificationConfig(
    notificationTitle: notificationTitle,
    notificationText: notificationText,
    notificationChannelName: 'Running GPS',
    notificationIcon: const AndroidResource(
      name: 'ic_launcher',
      defType: 'mipmap',
    ),
    enableWakeLock: true,
    setOngoing: true,
  ),
);
