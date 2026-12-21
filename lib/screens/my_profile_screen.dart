import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../widgets/liquid_glass.dart';
import 'profile_setup_screen.dart';
import 'user_preferences_screen.dart';

/// 我的资料：把「个人资料」和「AI 训练偏好」合并到一页的两个 Tab。
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.primaryColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.textColor),
          title: Text(
            l10n.settingsMyProfileTitle,
            style: context.headlineMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.textColor,
            ),
          ),
          bottom: TabBar(
            labelColor: theme.accentColor,
            unselectedLabelColor: theme.secondaryTextColor,
            indicatorColor: theme.accentColor,
            tabs: [
              Tab(text: l10n.settingsProfileSection),
              Tab(text: l10n.settingsAiPreferencesSection),
            ],
          ),
        ),
        body: VeloceAmbientBackdrop(
          child: const TabBarView(
            children: [
              ProfileSetupScreen(embedded: true),
              UserPreferencesScreen(embedded: true),
            ],
          ),
        ),
      ),
    );
  }
}
