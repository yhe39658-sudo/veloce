import 'package:flutter/services.dart';

/// 通过 Android 原生 Intent 打开外部链接；失败返回 false，由调用方兜底复制链接。
class ExternalLinkService {
  ExternalLinkService._();

  static const MethodChannel _channel = MethodChannel(
    'com.yhe39658.veloce/timer_service',
  );

  static Future<bool> openUrl(String url) async {
    if (url.trim().isEmpty) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
