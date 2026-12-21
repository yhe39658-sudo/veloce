import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../services/external_link_service.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/liquid_glass.dart';

/// 意见反馈：邮件（主题带版本号）或 GitHub Issue，邮箱可复制。
class FeedbackScreen extends StatelessWidget {
  final String version;

  const FeedbackScreen({super.key, this.version = ''});

  static const String email = 'yhe39658@gmail.com';
  static const String issuesUrl =
      'https://github.com/yhe39658-sudo/veloce/issues/new';

  Future<void> _open(BuildContext context, String url) async {
    final ok = await ExternalLinkService.openUrl(url);
    if (!context.mounted || ok) return;
    await Clipboard.setData(ClipboardData(text: email));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.aboutLinkOpenFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final subject = 'Veloce v$version ${l10n.feedbackMailSubject}';
    final mailto = 'mailto:$email?subject=${Uri.encodeComponent(subject)}';
    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.settingsFeedback,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: VeloceAmbientBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            Text(
              l10n.feedbackIntro,
              style: context.bodyMedium.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 16),
            LiquidGlassCard(
              padding: EdgeInsets.zero,
              borderRadius: AppDimensions.radiusSheet,
              tint: const Color(0xA6161514),
              child: Column(
                children: [
                  ListTile(
                    key: const Key('feedback-email-tile'),
                    leading: Icon(Icons.mail_outline, color: theme.accentColor),
                    title: Text(
                      l10n.feedbackEmailTitle,
                      style: TextStyle(color: theme.textColor),
                    ),
                    subtitle: Text(
                      l10n.feedbackEmailSubtitle,
                      style: context.bodySmall,
                    ),
                    trailing: Icon(
                      Icons.open_in_new,
                      color: theme.secondaryTextColor,
                    ),
                    onTap: () => _open(context, mailto),
                  ),
                  Divider(color: theme.dividerColor, height: 1),
                  ListTile(
                    key: const Key('feedback-issue-tile'),
                    leading: Icon(
                      Icons.bug_report_outlined,
                      color: theme.accentColor,
                    ),
                    title: Text(
                      l10n.feedbackIssueTitle,
                      style: TextStyle(color: theme.textColor),
                    ),
                    subtitle: Text(
                      l10n.feedbackIssueSubtitle,
                      style: context.bodySmall,
                    ),
                    trailing: Icon(
                      Icons.open_in_new,
                      color: theme.secondaryTextColor,
                    ),
                    onTap: () => _open(context, issuesUrl),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LiquidGlassCard(
              borderRadius: AppDimensions.radiusSheet,
              tint: const Color(0xA6161514),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      email,
                      key: const Key('feedback-email-text'),
                      style: context.bodyMedium.copyWith(
                        color: theme.textColor,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('feedback-copy-email'),
                    onPressed: () async {
                      await Clipboard.setData(const ClipboardData(text: email));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.settingsEmailCopied)),
                      );
                    },
                    icon: const Icon(Icons.content_copy, size: 18),
                    label: Text(l10n.feedbackCopyEmail),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
