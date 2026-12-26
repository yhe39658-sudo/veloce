import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// 一次检查更新的结果。error 非空时表示网络/解析失败（不向用户抛异常）。
class UpdateCheckResult {
  final String currentVersion;
  final String? latestVersion;
  final String? releaseUrl;
  final String? apkUrl;
  final String? apkSha256; // GitHub asset digest（去掉 sha256: 前缀）；旧响应可能为空
  final int? apkSize;
  final String? releaseNotes;
  final String? error;

  const UpdateCheckResult({
    required this.currentVersion,
    this.latestVersion,
    this.releaseUrl,
    this.apkUrl,
    this.apkSha256,
    this.apkSize,
    this.releaseNotes,
    this.error,
  });

  bool get isError => error != null;
  bool get hasUpdate =>
      latestVersion != null &&
      compareVersions(latestVersion!, currentVersion) > 0;
}

/// 比较 x.y.z 版本号；非数字后缀忽略，未写段按 0 处理。
int compareVersions(String a, String b) {
  List<int> parse(String v) {
    final core = v.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
    final parts = core.split('.');
    final out = <int>[];
    for (final p in parts) {
      final digits = RegExp(r'^\d+').firstMatch(p)?.group(0);
      out.add(digits == null ? 0 : int.tryParse(digits) ?? 0);
    }
    return out;
  }

  final pa = parse(a);
  final pb = parse(b);
  final len = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < len; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

/// 查询 GitHub 最新 Release；只读取公开 API，不下载 APK，不访问其他来源。
class UpdateCheckService {
  static final Uri latestReleaseUri = Uri.parse(
    'https://api.github.com/repos/yhe39658-sudo/veloce/releases/latest',
  );

  final Future<String> Function(Uri uri)? fetchJson;
  final Duration timeout;

  const UpdateCheckService({
    this.fetchJson,
    this.timeout = const Duration(seconds: 10),
  });

  Future<UpdateCheckResult> check(String currentVersion) async {
    try {
      final raw =
          await (fetchJson?.call(latestReleaseUri) ??
                  _defaultFetch(latestReleaseUri))
              .timeout(timeout);
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return UpdateCheckResult(
          currentVersion: currentVersion,
          error: 'invalid response',
        );
      }
      final tag = ('${decoded['tag_name'] ?? decoded['name'] ?? ''}').trim();
      final latest = tag.replaceFirst(RegExp(r'^[vV]'), '');
      String? apkUrl;
      String? apkSha256;
      int? apkSize;
      final assets = decoded['assets'];
      if (assets is List) {
        for (final asset in assets) {
          if (asset is Map) {
            final name = '${asset['name'] ?? ''}';
            if (name.toLowerCase().endsWith('.apk')) {
              apkUrl = '${asset['browser_download_url'] ?? ''}';
              final digest = '${asset['digest'] ?? ''}';
              if (digest.startsWith('sha256:')) {
                apkSha256 = digest.substring('sha256:'.length);
              }
              apkSize = asset['size'] is num
                  ? (asset['size'] as num).toInt()
                  : null;
              break;
            }
          }
        }
      }
      if (latest.isEmpty) {
        return UpdateCheckResult(
          currentVersion: currentVersion,
          error: 'missing version',
        );
      }
      return UpdateCheckResult(
        currentVersion: currentVersion,
        latestVersion: latest,
        releaseUrl: decoded['html_url'] as String?,
        apkUrl: apkUrl,
        apkSha256: apkSha256,
        apkSize: apkSize,
        releaseNotes: decoded['body'] as String?,
      );
    } catch (e) {
      return UpdateCheckResult(currentVersion: currentVersion, error: '$e');
    }
  }

  Future<String> _defaultFetch(Uri uri) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.headers.set('Accept', 'application/vnd.github+json');
      request.headers.set('User-Agent', 'Veloce-App');
      final response = await request.close().timeout(timeout);
      if (response.statusCode != 200) {
        throw HttpException('GitHub API HTTP ${response.statusCode}');
      }
      return await response.transform(utf8.decoder).join().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }
}

/// 下载候选地址：GitHub 直连优先，国内直连不稳时依次尝试公共镜像。
List<String> buildUpdateDownloadUrls(String apkUrl) {
  final trimmed = apkUrl.trim();
  if (trimmed.isEmpty) return const [];
  final urls = <String>[trimmed];
  if (trimmed.startsWith('https://github.com/')) {
    urls.add('https://gh-proxy.com/$trimmed');
    urls.add('https://ghproxy.net/$trimmed');
  }
  return urls.toSet().toList();
}
