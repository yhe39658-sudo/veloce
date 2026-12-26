import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/services/update_check_service.dart';

void main() {
  test('版本比较按数字段，不把 1.10 当小于 1.9', () {
    expect(compareVersions('1.13.0', '1.12.1'), greaterThan(0));
    expect(compareVersions('v1.13.0', '1.13.0'), 0);
    expect(compareVersions('1.9.9', '1.10.0'), lessThan(0));
    expect(compareVersions('1.13', '1.13.0'), 0);
  });

  test('读取最新 Release，发现新版本时给出下载入口', () async {
    final service = UpdateCheckService(
      fetchJson: (uri) async => jsonEncode({
        'tag_name': 'v1.14.0',
        'html_url':
            'https://github.com/yhe39658-sudo/veloce/releases/tag/v1.14.0',
        'assets': [
          {
            'name': 'Veloce-v1.14.0.apk',
            'size': 75286591,
            'digest':
                'sha256:e1742e58a0e1ef2947c4db714e7da060b7b831308b9dfadcbe2755162d240708',
            'browser_download_url':
                'https://github.com/yhe39658-sudo/veloce/releases/download/v1.14.0/Veloce-v1.14.0.apk',
          },
        ],
      }),
    );
    final result = await service.check('1.13.0');
    expect(result.isError, isFalse);
    expect(result.hasUpdate, isTrue);
    expect(result.latestVersion, '1.14.0');
    expect(result.apkUrl, contains('Veloce-v1.14.0.apk'));
    expect(
      result.apkSha256,
      'e1742e58a0e1ef2947c4db714e7da060b7b831308b9dfadcbe2755162d240708',
    );
    expect(result.apkSize, 75286591);
    expect(result.releaseUrl, contains('/releases/tag/v1.14.0'));
  });

  test('下载候选：GitHub 直连优先，随后镜像兜底，去重且只接受 https', () {
    final urls = buildUpdateDownloadUrls(
      'https://github.com/yhe39658-sudo/veloce/releases/download/v1.15.0/Veloce-v1.15.0.apk',
    );
    expect(urls, hasLength(3));
    expect(urls.first, startsWith('https://github.com/'));
    expect(
      urls
          .skip(1)
          .every((u) => u.startsWith('https://') && u.contains(urls.first)),
      isTrue,
    );
    expect(buildUpdateDownloadUrls(''), isEmpty);
  });

  test('当前已是最新版本时 hasUpdate=false', () async {
    final service = UpdateCheckService(
      fetchJson: (_) async => jsonEncode({
        'tag_name': 'v1.13.0',
        'html_url': 'https://example.invalid/release',
      }),
    );
    final result = await service.check('1.13.0');
    expect(result.hasUpdate, isFalse);
    expect(result.isError, isFalse);
  });

  test('网络失败或响应异常时返回可展示的错误，不抛异常', () async {
    final offline = UpdateCheckService(
      fetchJson: (_) async => throw Exception('offline'),
    );
    final r1 = await offline.check('1.13.0');
    expect(r1.isError, isTrue);
    final bad = UpdateCheckService(fetchJson: (_) async => 'not-json');
    final r2 = await bad.check('1.13.0');
    expect(r2.isError, isTrue);
    final empty = UpdateCheckService(fetchJson: (_) async => '{}');
    final r3 = await empty.check('1.13.0');
    expect(r3.isError, isTrue);
  });
}
