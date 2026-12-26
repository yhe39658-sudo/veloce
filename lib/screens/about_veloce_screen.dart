import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../services/external_link_service.dart';
import '../services/privacy_consent_service.dart';
import '../services/update_check_service.dart';
import '../services/update_install_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/privacy_consent_dialog.dart';
import '../widgets/update_download_dialog.dart';
import 'privacy_policy_screen.dart';
import 'feedback_screen.dart';

/// 关于 Veloce：合并版本、检查更新、GitHub、隐私政策、开源许可、致谢、
/// 开发者和联系邮箱，设置页只保留一个「关于 Veloce」入口。
class AboutVeloceScreen extends StatefulWidget {
  final UpdateCheckService? updateService;
  final Future<String> Function()? versionLoader;

  const AboutVeloceScreen({super.key, this.updateService, this.versionLoader});

  @override
  State<AboutVeloceScreen> createState() => _AboutVeloceScreenState();
}

class _AboutVeloceScreenState extends State<AboutVeloceScreen>
    with WidgetsBindingObserver {
  static const String _repoUrl = 'https://github.com/yhe39658-sudo/veloce';

  late final UpdateCheckService _updateService =
      widget.updateService ?? const UpdateCheckService();
  String _version = '';
  bool _loadingVersion = true;
  bool _checking = false;
  final ValueNotifier<UpdateDownloadSnapshot?> _downloadNotifier =
      ValueNotifier(null);
  final ValueNotifier<String?> _installStatus = ValueNotifier(null);
  Timer? _downloadPollTimer;
  bool _pollingDownload = false;
  bool _updateInProgress = false;
  bool _waitingInstallPermission = false;
  String? _installPath;
  UpdateCheckResult? _lastUpdate;
  UpdateDownloadSnapshot? _download;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _downloadNotifier.addListener(_onDownloadSnapshotChanged);
    _loadVersion();
    unawaited(_restoreDownloadStatus());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _downloadPollTimer?.cancel();
    _downloadNotifier.removeListener(_onDownloadSnapshotChanged);
    _downloadNotifier.dispose();
    _installStatus.dispose();
    super.dispose();
  }

  void _onDownloadSnapshotChanged() {
    if (!mounted) return;
    setState(() => _download = _downloadNotifier.value);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_waitingInstallPermission && _installPath != null) {
      _waitingInstallPermission = false;
      unawaited(_tryInstall(_installPath!));
    } else if (_updateInProgress) {
      unawaited(_pollDownload());
    }
  }

  Future<void> _restoreDownloadStatus() async {
    final snap = await UpdateInstallService.getDownloadStatus();
    if (!mounted || snap.isIdle) return;
    _downloadNotifier.value = snap;
    if (snap.isRunning) {
      _updateInProgress = true;
      _startDownloadPolling();
    }
  }

  Future<void> _loadVersion() async {
    try {
      final version = widget.versionLoader != null
          ? await widget.versionLoader!()
          : (await PackageInfo.fromPlatform()).version;
      if (mounted) setState(() => _version = version);
    } catch (e) {
      debugPrint('Failed to read package info: $e');
    } finally {
      if (mounted) setState(() => _loadingVersion = false);
    }
  }

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _openUrl(String url) async {
    final ok = await ExternalLinkService.openUrl(url);
    if (!mounted || ok) return;
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.aboutLinkOpenFailed)));
  }

  Future<void> _openPrivacyPolicy() async {
    final withdrawn = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const PrivacyPolicyScreen(allowWithdraw: true),
      ),
    );
    if (withdrawn == true && mounted) {
      await showPrivacyConsentDialog(context);
    }
  }

  Future<void> _checkForUpdates() async {
    if (_checking) return;
    final l10n = context.l10n;
    final theme = context.read<ThemeProvider>().currentTheme;
    if (_version.isEmpty) await _loadVersion();
    if (!mounted) return;
    setState(() => _checking = true);
    final result = await _updateService.check(
      _version.isEmpty ? '0.0.0' : _version,
    );
    if (!mounted) return;
    setState(() => _checking = false);
    if (result.isError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.aboutUpdateCheckFailed)));
      return;
    }
    if (!result.hasUpdate) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.aboutUpToDate)));
      return;
    }
    final latest = result.latestVersion!;
    final shouldDownload = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.system_update_alt_rounded, color: theme.accentColor),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.aboutUpdateAvailableTitle(latest))),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aboutUpdateAvailableBody(result.currentVersion, latest),
                ),
                if ((result.releaseNotes ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.aboutUpdateNotesTitle,
                    style: context.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.releaseNotes!.trim(),
                    key: const Key('about-update-notes'),
                    style: context.bodySmall.copyWith(
                      color: theme.secondaryTextColor,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.aboutUpdateLater),
          ),
          FilledButton(
            key: const Key('about-update-download'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.aboutUpdateNow),
          ),
        ],
      ),
    );
    if (shouldDownload == true && mounted) {
      await _startUpdateDownload(result);
    }
  }

  Future<void> _startUpdateDownload(UpdateCheckResult result) async {
    final l10n = context.l10n;
    final apkUrl = result.apkUrl;
    if (apkUrl == null || apkUrl.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.aboutUpdateCheckFailed)));
      return;
    }
    _lastUpdate = result;
    _updateInProgress = true;
    _waitingInstallPermission = false;
    _installPath = null;
    _installStatus.value = null;
    final version = result.latestVersion ?? '';
    _downloadNotifier.value = UpdateDownloadSnapshot(
      status: 'downloading',
      progress: -1,
      version: version,
    );
    _openProgressDialog(result);
    await _beginNativeDownload(result);
  }

  void _openProgressDialog(UpdateCheckResult result) {
    final version = result.latestVersion ?? '';
    final theme = context.read<ThemeProvider>().currentTheme;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => UpdateDownloadDialog(
          version: version,
          theme: theme,
          snapshot: _downloadNotifier,
          installStatus: _installStatus,
          onBackground: () => Navigator.pop(dialogContext),
          onCancel: () async {
            Navigator.pop(dialogContext);
            await UpdateInstallService.cancelDownload();
            _updateInProgress = false;
            _installStatus.value = null;
            _downloadNotifier.value = const UpdateDownloadSnapshot(
              status: 'idle',
            );
          },
          onRetry: () => unawaited(_retryDownload()),
          onInstall: () {
            final path = _downloadNotifier.value?.filePath;
            if (path != null && path.isNotEmpty) {
              unawaited(_tryInstall(path));
            }
          },
        ),
      ),
    );
  }

  Future<void> _beginNativeDownload(UpdateCheckResult result) async {
    final apkUrl = result.apkUrl;
    if (apkUrl == null || apkUrl.isEmpty) return;
    final version = result.latestVersion ?? '';
    final urls = buildUpdateDownloadUrls(apkUrl);
    final snap = await UpdateInstallService.startDownload(
      urls: urls,
      fileName: 'Veloce-v$version-update.apk',
      version: version,
      sha256: result.apkSha256,
    );
    if (!mounted) return;
    _downloadNotifier.value = snap;
    if (snap.isRunning) {
      _startDownloadPolling();
    } else if (snap.isSuccess && snap.filePath != null) {
      await _tryInstall(snap.filePath!);
    } else if (snap.isFailed) {
      _updateInProgress = false;
    }
  }

  Future<void> _retryDownload() async {
    final result = _lastUpdate;
    if (result == null) return;
    _updateInProgress = true;
    _installStatus.value = null;
    _downloadNotifier.value = UpdateDownloadSnapshot(
      status: 'downloading',
      progress: -1,
      version: result.latestVersion ?? '',
    );
    await _beginNativeDownload(result);
  }

  void _startDownloadPolling() {
    _downloadPollTimer?.cancel();
    _downloadPollTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      unawaited(_pollDownload());
    });
    unawaited(_pollDownload());
  }

  Future<void> _pollDownload() async {
    if (_pollingDownload) return;
    _pollingDownload = true;
    try {
      final snap = await UpdateInstallService.getDownloadStatus();
      if (!mounted) return;
      _downloadNotifier.value = snap;
      if (snap.isRunning) return;
      _downloadPollTimer?.cancel();
      _downloadPollTimer = null;
      if (snap.isSuccess && snap.filePath != null) {
        await _tryInstall(snap.filePath!);
      } else if (snap.isFailed) {
        _updateInProgress = false;
      }
    } finally {
      _pollingDownload = false;
    }
  }

  Future<void> _tryInstall(String filePath) async {
    final result = await UpdateInstallService.installApk(filePath);
    if (!mounted) return;
    _installStatus.value = result;
    if (result == 'permission_required') {
      _waitingInstallPermission = true;
      _installPath = filePath;
    } else if (result == 'started') {
      _waitingInstallPermission = false;
      _updateInProgress = false;
    } else {
      _waitingInstallPermission = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.settingsAboutVeloce,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: VeloceAmbientBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFA24A),
                          VeloceBrand.orange,
                          Color(0xFFCC4F00),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: theme.accentColor.withValues(alpha: 0.30),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.bolt_rounded,
                      color: theme.onAccentColor,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'VELOCE',
                    style: context.headlineLarge.copyWith(
                      fontFamily: 'Rajdhani',
                      letterSpacing: 4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _loadingVersion ? '…' : 'v$_version',
                    key: const Key('about-version-text'),
                    style: context.bodySmall.copyWith(
                      color: theme.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _group(theme, [
              ListTile(
                key: const Key('about-version-tile'),
                leading: Icon(Icons.info_outline, color: theme.accentColor),
                title: Text(
                  l10n.settingsVersion,
                  style: TextStyle(color: theme.textColor),
                ),
                trailing: Text(
                  _loadingVersion ? l10n.settingsVersionLoading : _version,
                  style: TextStyle(color: theme.secondaryTextColor),
                ),
              ),
              _divider(theme),
              ListTile(
                key: const Key('about-check-update'),
                leading: _checking
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.accentColor,
                        ),
                      )
                    : Icon(Icons.system_update_alt, color: theme.accentColor),
                title: Text(
                  _checking ? l10n.aboutCheckingUpdate : l10n.aboutCheckUpdate,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: _download?.isRunning == true
                    ? Text(
                        '${l10n.aboutDownloadProgress} '
                        '${(_download?.progress ?? -1) >= 0 ? '${_download?.progress}%' : ''}',
                        key: const Key('about-update-downloading'),
                        style: context.bodySmall,
                      )
                    : null,
                onTap: _download?.isRunning == true && _lastUpdate != null
                    ? () => _openProgressDialog(_lastUpdate!)
                    : (_checking ? null : _checkForUpdates),
              ),
              _divider(theme),
              ListTile(
                key: const Key('about-feedback-tile'),
                leading: Icon(
                  Icons.chat_bubble_outline,
                  color: theme.accentColor,
                ),
                title: Text(
                  l10n.settingsFeedback,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: Text(
                  l10n.settingsFeedbackSubtitle,
                  style: context.bodySmall,
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: theme.secondaryTextColor,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FeedbackScreen(version: _version),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            _group(theme, [
              ListTile(
                key: const Key('about-github-tile'),
                isThreeLine: true,
                leading: Icon(Icons.code, color: theme.accentColor),
                title: Text(
                  l10n.settingsGitHub,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: Text(
                  l10n.settingsGitHubName,
                  style: context.bodySmall,
                ),
                trailing: Icon(
                  Icons.open_in_new,
                  color: theme.secondaryTextColor,
                ),
                onTap: () => _openUrl(_repoUrl),
              ),
              _divider(theme),
              ListTile(
                key: const Key('about-privacy-tile'),
                leading: Icon(
                  Icons.privacy_tip_outlined,
                  color: theme.accentColor,
                ),
                title: Text(
                  l10n.settingsPrivacyPolicy,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: Text(
                  l10n.settingsPrivacyPolicySubtitle,
                  style: context.bodySmall,
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: theme.secondaryTextColor,
                ),
                onTap: _openPrivacyPolicy,
              ),
              _divider(theme),
              ListTile(
                key: const Key('about-licenses-tile'),
                leading: Icon(
                  Icons.description_outlined,
                  color: theme.accentColor,
                ),
                title: Text(
                  l10n.aboutOpenSourceLicenses,
                  style: TextStyle(color: theme.textColor),
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: theme.secondaryTextColor,
                ),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Veloce',
                  applicationVersion: _version,
                  applicationLegalese:
                      'MIT License · Based on Kaiji-Z/workout-timer',
                ),
              ),
              _divider(theme),
              ListTile(
                key: const Key('about-acknowledgements-tile'),
                isThreeLine: true,
                leading: Icon(Icons.favorite_border, color: theme.accentColor),
                title: Text(
                  l10n.aboutAcknowledgements,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: Text(l10n.settingsBasedOn, style: context.bodySmall),
              ),
            ]),
            const SizedBox(height: 14),
            _group(theme, [
              ListTile(
                key: const Key('about-developer-tile'),
                leading: Icon(Icons.person_outline, color: theme.accentColor),
                title: Text(
                  l10n.settingsDeveloper,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: Text(
                  l10n.settingsDeveloperName,
                  style: context.bodySmall,
                ),
              ),
              _divider(theme),
              ListTile(
                key: const Key('about-email-tile'),
                leading: Icon(Icons.mail_outline, color: theme.accentColor),
                title: Text(
                  l10n.settingsContactEmail,
                  style: TextStyle(color: theme.textColor),
                ),
                subtitle: Text(
                  PrivacyConsent.developerContactEmail,
                  style: context.bodySmall,
                ),
                trailing: Icon(
                  Icons.content_copy,
                  color: theme.secondaryTextColor,
                  size: 20,
                ),
                onTap: () => _copy(
                  PrivacyConsent.developerContactEmail,
                  l10n.settingsEmailCopied,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _group(AppThemeData theme, List<Widget> children) {
    return LiquidGlassCard(
      padding: EdgeInsets.zero,
      borderRadius: AppDimensions.radiusSheet,
      tint: const Color(0xA6161514),
      child: Column(children: children),
    );
  }

  Widget _divider(AppThemeData theme) =>
      Divider(color: theme.dividerColor, height: 1);
}
