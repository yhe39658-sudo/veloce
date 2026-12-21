import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../services/external_link_service.dart';
import '../services/privacy_consent_service.dart';
import '../services/update_check_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/privacy_consent_dialog.dart';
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

class _AboutVeloceScreenState extends State<AboutVeloceScreen> {
  static const String _repoUrl = 'https://github.com/yhe39658-sudo/veloce';

  late final UpdateCheckService _updateService =
      widget.updateService ?? const UpdateCheckService();
  String _version = '';
  bool _loadingVersion = true;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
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
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.aboutUpdateAvailableTitle(latest)),
        content: Text(
          l10n.aboutUpdateAvailableBody(result.currentVersion, latest),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.widgetCancel),
          ),
          TextButton(
            key: const Key('about-update-download'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.aboutDownloadUpdate),
          ),
        ],
      ),
    );
    if (shouldOpen == true && mounted) {
      final url = result.releaseUrl ?? result.apkUrl;
      if (url != null && url.isNotEmpty) await _openUrl(url);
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
                onTap: _checking ? null : _checkForUpdates,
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
