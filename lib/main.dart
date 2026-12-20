import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'l10n/context_l10n.dart';
import 'core/service_locator.dart';
import 'screens/timer_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/veloce_intro_screen.dart';
import 'screens/history_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/training_provider.dart';
import 'providers/check_in_provider.dart';
import 'providers/diet_provider.dart';
import 'providers/plan_provider.dart';
import 'providers/record_provider.dart';
import 'providers/training_progress_provider.dart';
import 'providers/locale_provider.dart';
import 'theme/theme_provider.dart';
import 'theme/app_theme.dart';
import 'utils/dimensions.dart';
import 'services/notification_service.dart';
import 'services/privacy_consent_service.dart';
import 'services/error_reporter_service.dart';
import 'services/exercise_service.dart';
import 'services/timer_service.dart';
import 'services/user_preferences_service.dart';
import 'services/workout_reminder_service.dart';
import 'widgets/privacy_consent_dialog.dart';
import 'animations/page_transitions.dart';
import 'widgets/liquid_glass.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Initialize date formatting for all supported locales (zh + en) so the
  // active locale's date symbols are always available regardless of switch.
  await initializeDateFormatting('zh_CN', null);
  await initializeDateFormatting('en_US', null);

  // Register all service dependencies for DI (before any Provider is created)
  ServiceLocator.setup();

  // Wire the global ScaffoldMessenger key into ErrorReporter so data-loss
  // failures can surface a SnackBar to the user without a BuildContext.
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  ServiceLocator.get<ErrorReporter>().scaffoldMessengerKey =
      scaffoldMessengerKey;

  // Load exercise data from assets
  try {
    await ExerciseService.loadExercises();
    debugPrint('Loaded ${ExerciseService.exercises.length} exercises');
  } catch (e) {
    debugPrint('Failed to load exercises: $e');
    // Continue with fallback built-in exercises
  }

  // Initialize theme provider
  final themeProvider = ThemeProvider();
  await themeProvider.initialize();

  // Initialize locale provider (in-app language switching, persisted).
  final localeProvider = LocaleProvider();
  await localeProvider.initialize();

  // Keep the root locale (consumed by services without a BuildContext) in
  // sync with the user's language preference.
  void syncRootLocale() => ServiceLocator.get<ValueNotifier<Locale>>().value =
      localeProvider.effectiveLocale;
  syncRootLocale();
  localeProvider.addListener(syncRootLocale);

  // Initialize notifications (channel setup only). 权限不在这里申请：
  // 商店要求在用户触发对应功能时申请，通知权限在点「开始运动」时申请
  // （TrainingProvider.requestNotificationPermission）。
  if (!kIsWeb) {
    final notificationService = NotificationService();

    try {
      await notificationService.initialize();
    } catch (e) {
      debugPrint('Failed to initialize notifications: $e');
      // Continue without notifications - app can still function
    }

    // Initialize native timer service channel (receives onTimerTick from Kotlin)
    TimerService.initialize();

    // 重排已保存的健身提醒（设备重启/应用更新后保持一致）。
    try {
      await WorkoutReminderService(
        notifications: notificationService,
      ).rescheduleAll();
    } catch (e) {
      debugPrint('Failed to reschedule workout reminders: $e');
    }
  }

  runApp(
    MyApp(
      themeProvider: themeProvider,
      localeProvider: localeProvider,
      scaffoldMessengerKey: scaffoldMessengerKey,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final LocaleProvider localeProvider;
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey;

  const MyApp({
    super.key,
    required this.themeProvider,
    required this.localeProvider,
    required this.scaffoldMessengerKey,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(create: (_) => TrainingProvider()),
        ChangeNotifierProvider(create: (_) => CheckInProvider()..load()),
        ChangeNotifierProvider(create: (_) => DietProvider()..load()),
        // 健身计划相关Providers
        ChangeNotifierProvider(create: (_) => PlanProvider()..loadPlans()),
        ChangeNotifierProvider(create: (_) => RecordProvider()..loadRecords()),
        ChangeNotifierProvider(create: (_) => TrainingProgressProvider()),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, child) {
          final l10n = lookupAppLocalizations(localeProvider.effectiveLocale);
          return MaterialApp(
            title: l10n.appTitle,
            locale: localeProvider.effectiveLocale,
            scaffoldMessengerKey: scaffoldMessengerKey,
            theme: themeProvider.currentTheme.toThemeData(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VeloceLaunchGate(),
          );
        },
      ),
    );
  }
}

/// 启动闸门：先播 1.6 秒 Veloce 开场动画，再进主导航（首次启动门禁在
/// MainNavigation 内继续接管：隐私同意 → 引导 → 个人资料 → 首页）。
class VeloceLaunchGate extends StatefulWidget {
  const VeloceLaunchGate({super.key});

  @override
  State<VeloceLaunchGate> createState() => _VeloceLaunchGateState();
}

class _VeloceLaunchGateState extends State<VeloceLaunchGate> {
  bool _showIntro = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: _showIntro
          ? VeloceIntroScreen(
              key: const ValueKey('veloce-intro'),
              onFinished: () {
                if (mounted) setState(() => _showIntro = false);
              },
            )
          : MainNavigation(key: MainNavigation.globalKey),
    );
  }
}

/// Decorative background circles - iPhone 5c style
/// Uses LayoutBuilder for responsive positioning based on screen size
class DecorativeCircles extends StatelessWidget {
  final List<Color> colors;

  const DecorativeCircles({super.key, required this.colors});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Top-right circle
            Positioned(
              top: -constraints.maxHeight * 0.12,
              right: -constraints.maxWidth * 0.1,
              child: Container(
                width: constraints.maxWidth * 0.6,
                height: constraints.maxWidth * 0.6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.isNotEmpty
                      ? colors[0]
                      : const Color(0x00000000),
                ),
              ),
            ),
            // Bottom-left circle
            Positioned(
              bottom: -constraints.maxHeight * 0.1,
              left: -constraints.maxWidth * 0.05,
              child: Container(
                width: constraints.maxWidth * 0.5,
                height: constraints.maxWidth * 0.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.length > 1
                      ? colors[1]
                      : const Color(0x00000000),
                ),
              ),
            ),
            // Center-right small circle
            Positioned(
              top: constraints.maxHeight * 0.3,
              right: -constraints.maxWidth * 0.08,
              child: Container(
                width: constraints.maxWidth * 0.3,
                height: constraints.maxWidth * 0.3,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.length > 2
                      ? colors[2]
                      : const Color(0x00000000),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// iOS 26 风格主导航 - 悬浮药丸导航栏
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  /// Global key to access MainNavigation state for tab switching
  // ignore: library_private_types_in_public_api
  static final GlobalKey<_MainNavigationState> globalKey =
      GlobalKey<_MainNavigationState>();

  /// Switch to a specific tab by index
  static void switchToTab(int index) {
    globalKey.currentState?.setCurrentIndex(index);
  }

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runFirstLaunchGates();
    });
  }

  /// 首启串行门禁：先征得隐私政策同意，再展示三页轮播引导。
  /// 未同意隐私政策时不得进入引导页，也不写入任何首启标记。
  Future<void> _runFirstLaunchGates() async {
    if (!await PrivacyConsent.isAccepted()) {
      if (!mounted) return;
      final accepted = await showPrivacyConsentDialog(context);
      if (!accepted || !mounted) return;
    }
    await _maybeShowOnboarding();
    if (!mounted) return;
    await _maybeShowProfileSetup();
  }

  /// 首次启动弹出三页轮播引导；`onboarding_done` 由引导页置位。
  Future<void> _maybeShowOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('onboarding_done') ?? false) return;
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(FadeUpPageRoute(page: const OnboardingScreen()));
  }

  /// 首次进入 App：隐私 → 引导 → 个人资料（年龄/身高/体重/伤病，可跳过）。
  /// 已处理过（保存或跳过）就不再自动弹出；之后可从设置里的个人资料入口修改。
  Future<void> _maybeShowProfileSetup() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(UserPreferencesService.profileSetupDoneKey) ?? false) {
      return;
    }
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(FadeUpPageRoute(page: const ProfileSetupScreen(isFirstRun: true)));
  }

  /// Allow external code to change the current tab
  void setCurrentIndex(int index) {
    setState(() => _currentIndex = index);
  }

  final List<Widget> _screens = const [
    PlanScreen(),
    HistoryScreen(),
    TimerScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;

    return Scaffold(
      // 使用半透明背景
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 橙焰玻璃：近黑底 + 暖橙光团。页面内容都在轻微模糊光晕之上。
          const Positioned.fill(child: VeloceAmbientBackdrop()),
          // Content without bottom padding - nav bar floats over content
          SafeArea(
            bottom: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0.0, 0.02),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOut,
                          ),
                        ),
                    child: child,
                  ),
                );
              },
              child: _screens[_currentIndex],
            ),
          ),
        ],
      ),
      // iOS 26 风格悬浮导航栏 - 统一毛玻璃效果
      // 扁平导航栏 - Flat Vitality 风格
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 16, left: 20, right: 20),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // 悬浮磨砂玻璃导航条：透出底部橙光，文字保持暖白高对比。
            LiquidGlassCard(
              padding: EdgeInsets.zero,
              borderRadius: AppDimensions.navBarRadius,
              blur: 26,
              tint: const Color(0xB8171513),
              borderColor: const Color(0x26FFFFFF),
              boxShadows: [
                BoxShadow(
                  color: VeloceBrand.shadowBlack.withValues(alpha: 0.50),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
              child: SizedBox(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      0,
                      Icons.fitness_center_outlined,
                      Icons.fitness_center,
                      appTheme,
                      l10n.navPlans,
                    ),
                    _buildNavItem(
                      1,
                      Icons.history_outlined,
                      Icons.history,
                      appTheme,
                      l10n.navHistory,
                    ),
                    // Index 2: 空白占位，中心圆形按钮通过 Positioned 覆盖此区域
                    const Expanded(child: SizedBox()),
                    _buildNavItem(
                      3,
                      Icons.bar_chart_outlined,
                      Icons.bar_chart,
                      appTheme,
                      l10n.navStats,
                    ),
                    _buildNavItem(
                      4,
                      Icons.settings_outlined,
                      Icons.settings,
                      appTheme,
                      l10n.navSettings,
                    ),
                  ],
                ),
              ),
            ),
            // Center button aligned at bottom
            Positioned(
              bottom: 0, // Bottom of circle aligns with bottom of nav bar
              child: _buildCenterTimerButton(appTheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData activeIcon,
    AppThemeData appTheme,
    String label,
  ) {
    // 使用 accentColor (深色) 确保可见性
    final activeColor = appTheme.accentColor;
    final inactiveColor = appTheme.textColor.withValues(alpha: 0.5);
    final isSelected = _currentIndex == index;

    final color = isSelected ? activeColor : inactiveColor;

    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _currentIndex = index),
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(isSelected ? activeIcon : icon, color: color, size: 24),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: color,
                      height: 1.2,
                    ),
                    overflow: TextOverflow.clip,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterTimerButton(AppThemeData appTheme) {
    final activeColor = appTheme.accentColor;
    final isSelected = _currentIndex == 2;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.navTimer,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('nav-center-timer-button'),
          onTap: () => setState(() => _currentIndex = 2),
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isSelected
                    ? [
                        Color.lerp(
                          activeColor,
                          VeloceBrand.highlightWhite,
                          0.18,
                        )!,
                        activeColor,
                        Color.lerp(activeColor, VeloceBrand.shadowBlack, 0.16)!,
                      ]
                    : [
                        activeColor.withValues(alpha: 0.5),
                        activeColor.withValues(alpha: 0.35),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: VeloceBrand.highlightWhite.withValues(alpha: 0.28),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(
                    alpha: isSelected ? 0.42 : 0.22,
                  ),
                  blurRadius: 26,
                  spreadRadius: 1,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.timer_rounded,
                color: appTheme.onAccentColor,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
