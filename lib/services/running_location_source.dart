import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../core/service_locator.dart';
import '../l10n/app_localizations.dart';
import '../models/run_record.dart';

/// 可注入的定位来源：生产用 geolocator，测试用假实现。
abstract class RunningLocationSource {
  Future<bool> isLocationServiceEnabled();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Stream<RunPoint> get positionStream;
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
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
    final l10n = _l10n();
    final LocationSettings settings;
    if (isAndroid) {
      settings = buildAndroidRunningSettings(
        notificationTitle: l10n?.runningNotificationTitle ?? 'Veloce 正在记录跑步',
        notificationText: l10n?.runningNotificationText ?? '正在记录 GPS 轨迹',
      );
    } else {
      settings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      );
    }
    return Geolocator.getPositionStream(locationSettings: settings).map(
      (position) => RunPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: position.timestamp,
        accuracy: position.accuracy,
      ),
    );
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
}) => AndroidSettings(
  accuracy: LocationAccuracy.high,
  distanceFilter: 0,
  intervalDuration: const Duration(seconds: 1),
  forceLocationManager: true,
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
