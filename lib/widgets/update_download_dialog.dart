import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/update_install_service.dart';
import '../theme/app_theme.dart';
import '../utils/dimensions.dart';

/// 更新下载进度弹窗：显示字节进度、失败重试、后台下载与取消。
class UpdateDownloadDialog extends StatelessWidget {
  final String version;
  final AppThemeData theme;
  final ValueListenable<UpdateDownloadSnapshot?> snapshot;
  final ValueListenable<String?> installStatus;
  final VoidCallback onBackground;
  final VoidCallback onCancel;
  final VoidCallback onRetry;
  final VoidCallback onInstall;

  const UpdateDownloadDialog({
    super.key,
    required this.version,
    required this.theme,
    required this.snapshot,
    required this.installStatus,
    required this.onBackground,
    required this.onCancel,
    required this.onRetry,
    required this.onInstall,
  });

  String _fmtBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    return AlertDialog(
      backgroundColor: theme.surfaceColor,
      title: Row(
        children: [
          Icon(Icons.system_update_alt_rounded, color: theme.accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.aboutUpdateAvailableTitle(version),
              style: TextStyle(color: theme.textColor, fontSize: 18),
            ),
          ),
        ],
      ),
      content: ValueListenableBuilder<UpdateDownloadSnapshot?>(
        valueListenable: snapshot,
        builder: (context, data, _) {
          final snap =
              data ??
              const UpdateDownloadSnapshot(status: 'downloading', progress: -1);
          final failed = snap.isFailed;
          final success = snap.isSuccess;
          final checksumError = (snap.error ?? '').contains('checksum');
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  success
                      ? l10n.aboutDownloadSuccess
                      : failed
                      ? l10n.aboutDownloadChecksum
                      : l10n.aboutDownloadProgress,
                  key: const Key('update-download-status-text'),
                  style: TextStyle(color: theme.textColor),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: LinearProgressIndicator(
                    key: const Key('update-download-progress'),
                    minHeight: 8,
                    value: success
                        ? 1.0
                        : snap.progress >= 0
                        ? snap.progress / 100
                        : null,
                    backgroundColor: theme.dividerColor,
                    color: failed ? theme.errorColor : theme.accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_fmtBytes(snap.downloadedBytes)} / ${_fmtBytes(snap.totalBytes)}',
                      key: const Key('update-download-size-text'),
                      style: TextStyle(
                        color: theme.secondaryTextColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (!failed && !success)
                      Text(
                        snap.progress >= 0 ? '${snap.progress}%' : '…',
                        key: const Key('update-download-percent-text'),
                        style: TextStyle(
                          color: theme.accentColor,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                if (failed) ...[
                  const SizedBox(height: 12),
                  Text(
                    checksumError
                        ? l10n.aboutDownloadChecksum
                        : l10n.aboutDownloadFailedDetail(snap.error ?? '—'),
                    key: const Key('update-download-error'),
                    style: TextStyle(color: theme.errorColor, fontSize: 13),
                  ),
                ],
                ValueListenableBuilder<String?>(
                  valueListenable: installStatus,
                  builder: (context, status, _) {
                    if (status == null) return const SizedBox.shrink();
                    final text = status == 'permission_required'
                        ? l10n.aboutDownloadPermission
                        : status == 'failed'
                        ? l10n.aboutDownloadInstallFailed
                        : l10n.aboutDownloadSuccess;
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        text,
                        key: const Key('update-install-status-text'),
                        style: TextStyle(
                          color: status == 'failed'
                              ? theme.errorColor
                              : theme.accentColor,
                          fontSize: 13,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      actions: [
        ValueListenableBuilder<UpdateDownloadSnapshot?>(
          valueListenable: snapshot,
          builder: (context, data, _) {
            final snap = data;
            if (snap?.isFailed == true) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: const Key('update-download-close'),
                    onPressed: onBackground,
                    child: Text(l10n.widgetCancel),
                  ),
                  TextButton(
                    key: const Key('update-download-retry'),
                    onPressed: onRetry,
                    child: Text(l10n.aboutDownloadRetry),
                  ),
                ],
              );
            }
            if (snap?.isSuccess == true) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: const Key('update-download-close'),
                    onPressed: onBackground,
                    child: Text(l10n.widgetCancel),
                  ),
                  TextButton(
                    key: const Key('update-download-install'),
                    onPressed: onInstall,
                    child: Text(l10n.aboutInstallUpdate),
                  ),
                ],
              );
            }
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  key: const Key('update-download-cancel'),
                  onPressed: onCancel,
                  child: Text(l10n.aboutDownloadCancel),
                ),
                TextButton(
                  key: const Key('update-download-background'),
                  onPressed: onBackground,
                  child: Text(l10n.aboutDownloadBackground),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
