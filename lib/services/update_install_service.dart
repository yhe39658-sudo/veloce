import 'package:flutter/services.dart';

/// 原生 DownloadManager 的一次下载快照。
class UpdateDownloadSnapshot {
  final String status; // idle / downloading / success / failed
  final int progress; // 0-100；-1 表示总大小未知
  final int downloadedBytes;
  final int totalBytes;
  final String? filePath;
  final String? error;
  final String? version;

  const UpdateDownloadSnapshot({
    required this.status,
    this.progress = 0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.filePath,
    this.error,
    this.version,
  });

  bool get isRunning => status == 'downloading';
  bool get isSuccess => status == 'success';
  bool get isFailed => status == 'failed';
  bool get isIdle => status == 'idle';

  factory UpdateDownloadSnapshot.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) {
      return const UpdateDownloadSnapshot(status: 'idle');
    }
    return UpdateDownloadSnapshot(
      status: map['status'] as String? ?? 'idle',
      progress: (map['progress'] as num?)?.toInt() ?? 0,
      downloadedBytes: (map['downloadedBytes'] as num?)?.toInt() ?? 0,
      totalBytes: (map['totalBytes'] as num?)?.toInt() ?? 0,
      filePath: map['filePath'] as String?,
      error: map['error'] as String?,
      version: map['version'] as String?,
    );
  }
}

/// App 内更新的原生下载/安装桥：
/// - DownloadManager 负责后台下载、系统重试与 Range 断点续传；
/// - 主地址失败时按镜像顺序重试；
/// - 安装通过 FileProvider + 系统安装界面，Android 8+ 会引导未知来源权限。
class UpdateInstallService {
  static const MethodChannel _channel = MethodChannel(
    'com.yhe39658.veloce/timer_service',
  );

  static Future<UpdateDownloadSnapshot> startDownload({
    required List<String> urls,
    required String fileName,
    required String version,
    String? sha256,
  }) async {
    try {
      final result = await _channel
          .invokeMethod<Map<dynamic, dynamic>>('startUpdateDownload', {
            'urls': urls,
            'fileName': fileName,
            'version': version,
            if (sha256 != null && sha256.isNotEmpty) 'sha256': sha256,
          });
      return UpdateDownloadSnapshot.fromMap(result);
    } catch (e) {
      return UpdateDownloadSnapshot(status: 'failed', error: '$e');
    }
  }

  static Future<UpdateDownloadSnapshot> getDownloadStatus() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getUpdateDownloadStatus',
      );
      return UpdateDownloadSnapshot.fromMap(result);
    } catch (e) {
      return UpdateDownloadSnapshot(status: 'failed', error: '$e');
    }
  }

  static Future<void> cancelDownload() async {
    try {
      await _channel.invokeMethod('cancelUpdateDownload');
    } catch (_) {}
  }

  /// 返回 started / permission_required / failed。
  static Future<String> installApk(String filePath) async {
    try {
      final result = await _channel.invokeMethod<String>('installUpdateApk', {
        'filePath': filePath,
      });
      return result ?? 'failed';
    } catch (_) {
      return 'failed';
    }
  }
}
