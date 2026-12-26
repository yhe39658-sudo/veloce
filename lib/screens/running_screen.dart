import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/context_l10n.dart';
import '../models/cardio_mode.dart';
import '../models/run_record.dart';
import '../providers/running_provider.dart';
import '../services/battery_optimization_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../utils/cardio_format.dart';
import '../widgets/liquid_glass.dart';

/// 跑步模式：开始 → 计时 + GPS 轨迹 → 距离/配速 → 结束保存。
/// 地图用 flutter_map + OpenStreetMap 免费开源瓦片（遵守 OSM 署名）。
class RunningScreen extends StatefulWidget {
  final RunningProvider? provider;

  /// 从训练页双击中央橙色按钮进入时为 true：定位权限已就绪就直接
  /// 3-2-1 开跑；未授权则停在开跑前设置，不主动弹系统权限框。
  final bool autoStart;

  /// 跑步 / 快走 / 游泳；由计划里的有氧动作自动决定，不再靠单独入口。
  final CardioMode mode;

  /// 从训练计划进入时为 true：保存成功直接把 RunRecord 返回给训练页。
  final bool returnResultOnSave;

  const RunningScreen({
    super.key,
    this.provider,
    this.autoStart = false,
    this.mode = CardioMode.running,
    this.returnResultOnSave = false,
  });

  @override
  State<RunningScreen> createState() => _RunningScreenState();
}

class _RunningScreenState extends State<RunningScreen>
    with WidgetsBindingObserver {
  late final RunningProvider _provider;
  late final bool _ownsProvider;
  final MapController _mapController = MapController();
  bool _mapReady = false;
  RunPoint? _lastCenteredPoint;
  bool _busy = false;
  int? _countdownValue; // 3/2/1/0(GO)/null
  int _countdownGeneration = 0;
  double _mapZoom = 16;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? RunningProvider(mode: widget.mode);
    _provider.addListener(_onProviderUpdate);
    _provider.loadHistory();
    if (_provider.usesGps) {
      _provider.refreshPermission();
      _provider.prewarmLocation();
    }
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoStart());
    }
  }

  Future<void> _maybeAutoStart() async {
    if (!mounted || !widget.autoStart) return;
    if (!_provider.usesGps) {
      await _start();
      return;
    }
    await _provider.refreshPermission();
    if (!mounted) return;
    final permission = _provider.permission;
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      await _start();
    }
  }

  void _onProviderUpdate() {
    if (!mounted) return;
    final point = _provider.latestPoint;
    if (_mapReady && point != null && !identical(point, _lastCenteredPoint)) {
      _lastCenteredPoint = point;
      _mapController.move(
        LatLng(point.latitude, point.longitude),
        _mapController.camera.zoom,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 从系统设置页授完「精确位置 / 始终允许」回来，立即刷新引导卡状态。
    if (state == AppLifecycleState.resumed && _provider.usesGps) {
      _provider.refreshPermission();
      if (!_provider.isActive && !_provider.isPreparing) {
        _provider.prewarmLocation();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _provider.removeListener(_onProviderUpdate);
    if (_ownsProvider) _provider.dispose();
    _mapController.dispose();
    super.dispose();
  }

  String _pad(int value) => value.toString().padLeft(2, '0');

  String _modeTitle(AppLocalizations l10n) {
    switch (_provider.mode) {
      case CardioMode.walking:
        return l10n.cardioModeWalking;
      case CardioMode.swimming:
        return l10n.cardioModeSwimming;
      case CardioMode.running:
        return l10n.cardioModeRunning;
    }
  }

  String _startLabel(AppLocalizations l10n) {
    switch (_provider.mode) {
      case CardioMode.walking:
        return l10n.runningStartWalking;
      case CardioMode.swimming:
        return l10n.runningStartSwimming;
      case CardioMode.running:
        return l10n.runningStart;
    }
  }

  String _prepTitle(AppLocalizations l10n) {
    switch (_provider.mode) {
      case CardioMode.walking:
        return l10n.walkingPrepTitle;
      case CardioMode.swimming:
        return l10n.swimmingPrepTitle;
      case CardioMode.running:
        return l10n.runningPrepTitle;
    }
  }

  IconData _modeIcon() {
    switch (_provider.mode) {
      case CardioMode.walking:
        return Icons.directions_walk_rounded;
      case CardioMode.swimming:
        return Icons.pool_rounded;
      case CardioMode.running:
        return Icons.directions_run_rounded;
    }
  }

  String _historyTitle(AppLocalizations l10n) {
    switch (_provider.mode) {
      case CardioMode.walking:
        return l10n.runningHistoryTitleWalking;
      case CardioMode.swimming:
        return l10n.runningHistoryTitleSwimming;
      case CardioMode.running:
        return l10n.runningHistoryTitle;
    }
  }

  String _historyEmpty(AppLocalizations l10n) {
    switch (_provider.mode) {
      case CardioMode.walking:
        return l10n.runningHistoryEmptyWalking;
      case CardioMode.swimming:
        return l10n.runningHistoryEmptySwimming;
      case CardioMode.running:
        return l10n.runningHistoryEmpty;
    }
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) return '$h:${_pad(m)}:${_pad(s)}';
    return '${_pad(m)}:${_pad(s)}';
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  String? _formatPace(RunningProvider provider, AppLocalizations l10n) {
    final pace = provider.averagePaceSecondsPerKm;
    if (pace == null) return null;
    final minutes = pace ~/ 60;
    final seconds = pace % 60;
    return l10n.runningPaceUnit('$minutes:${_pad(seconds)}');
  }

  String _permissionText(RunningProvider provider, AppLocalizations l10n) {
    if (!provider.permissionChecked) return l10n.runningPermissionChecking;
    switch (provider.permission) {
      case LocationPermission.always:
        return l10n.runningPermissionAlways;
      case LocationPermission.whileInUse:
        return l10n.runningPermissionWhileInUse;
      default:
        return l10n.runningPermissionDenied;
    }
  }

  String? _startErrorMessage(RunningStartError? error, AppLocalizations l10n) {
    switch (error) {
      case RunningStartError.locationDisabled:
        return l10n.runningStartErrorLocationDisabled;
      case RunningStartError.permissionDenied:
        return l10n.runningStartErrorPermissionDenied;
      case RunningStartError.permissionDeniedForever:
        return l10n.runningStartErrorPermissionDeniedForever;
      case null:
        return null;
    }
  }

  Future<void> _start() async {
    if (_busy || _countdownValue != null) return;
    setState(() => _busy = true);
    final prepared = await _provider.prepareRun();
    if (!mounted) return;
    if (prepared && _provider.usesGps && !_provider.hasGpsFix) {
      // 倒计时必须等首个精度 ≤20m 的 fix；期间维持「正在定位/信号弱」状态。
      final deadline = DateTime.now().add(const Duration(seconds: 25));
      while (mounted &&
          _provider.isPreparing &&
          !_provider.hasGpsFix &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
    }
    if (!mounted) return;
    if (prepared && _provider.usesGps && !_provider.hasGpsFix) {
      setState(() => _busy = false);
      return;
    }
    setState(() => _busy = false);
    if (!prepared) return;
    final generation = ++_countdownGeneration;
    await _runCountdown(generation);
  }

  Future<void> _runCountdown(int generation) async {
    for (var number = 3; number >= 1; number--) {
      if (!mounted || generation != _countdownGeneration) return;
      setState(() => _countdownValue = number);
      _countdownFeedback(number);
      await Future.delayed(const Duration(seconds: 1));
    }
    if (!mounted || generation != _countdownGeneration) return;
    setState(() => _countdownValue = 0); // GO
    _countdownFeedback(0);
    _provider.beginRunAfterCountdown();
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted || generation != _countdownGeneration) return;
    setState(() => _countdownValue = null);
  }

  void _countdownFeedback(int number) {
    try {
      if (number == 0) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.selectionClick();
      }
      SystemSound.play(SystemSoundType.click);
    } catch (e) {
      debugPrint('Countdown feedback unavailable: $e');
    }
  }

  void _cancelCountdown() {
    if (_countdownValue == null) return;
    _countdownGeneration++;
    setState(() => _countdownValue = null);
    _provider.cancelPreparedRun();
  }

  Future<void> _finish() async {
    final l10n = context.l10n;
    double? swimDistanceMeters;
    if (_provider.mode == CardioMode.swimming) {
      // 游泳没有 GPS：结束时录入本次距离，再由 RunningProvider 保存。
      // 录入期间先暂停计时，取消则恢复。
      final wasRunning = _provider.isRunning;
      if (wasRunning) _provider.pause();
      swimDistanceMeters = await _showSwimDistanceDialog(
        _provider.elapsedSeconds,
      );
      if (swimDistanceMeters == null) {
        if (wasRunning && mounted) _provider.resume();
        return;
      }
      if (!mounted) return;
    }
    if (_provider.mode != CardioMode.swimming) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.runningFinishConfirmTitle),
          content: Text(l10n.runningFinishConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.runningCancel),
            ),
            TextButton(
              key: const Key('run-finish-confirm-button'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.runningFinish),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    final record = await _provider.finishRun(
      manualDistanceMeters: swimDistanceMeters,
    );
    if (!mounted) return;
    if (record == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.runningSaveError)));
      return;
    }
    if (widget.returnResultOnSave) {
      Navigator.of(context).pop<RunRecord>(record);
    }
  }

  Future<bool> _confirmDiscard() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.runningDiscardConfirmTitle),
        content: Text(l10n.runningDiscardConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.runningCancel),
          ),
          TextButton(
            key: const Key('run-discard-confirm-button'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.runningDiscard),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<double?> _showSwimDistanceDialog(int durationSeconds) {
    return showDialog<double>(
      context: context,
      builder: (_) => _SwimDistanceDialog(durationSeconds: durationSeconds),
    );
  }

  Future<void> _discardAndExit() async {
    if (await _confirmDiscard() && mounted) {
      await _provider.discardRun();
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _discardHere() async {
    if (await _confirmDiscard() && mounted) {
      await _provider.discardRun();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        final canPop = !_provider.isActive && _countdownValue == null;
        return PopScope(
          canPop: canPop,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_countdownValue != null) {
              _cancelCountdown();
            } else {
              _discardAndExit();
            }
          },
          child: Stack(
            children: [
              VeloceAmbientBackdrop(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  appBar: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    iconTheme: IconThemeData(color: theme.textColor),
                    title: Text(
                      _modeTitle(context.l10n),
                      style: context.headlineMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.textColor,
                      ),
                    ),
                    actions: [
                      if (_provider.isActive)
                        TextButton(
                          key: const Key('run-discard-button'),
                          onPressed: _discardHere,
                          child: Text(
                            context.l10n.runningDiscard,
                            style: TextStyle(color: theme.errorColor),
                          ),
                        ),
                    ],
                  ),
                  body: _buildBody(context, theme),
                ),
              ),
              if (_countdownValue != null)
                Positioned.fill(
                  child: _RunCountdownOverlay(
                    value: _countdownValue!,
                    goLabel: context.l10n.runningGo,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppThemeData theme) {
    final l10n = context.l10n;
    final startErrorText = _startErrorMessage(_provider.startError, l10n);
    if (_provider.isStopped && _provider.lastRecord != null) {
      return _buildStopped(context, theme, _provider.lastRecord!);
    }
    if (_provider.usesGps) {
      return _buildGpsExperience(context, theme);
    }
    if (_provider.isActive) {
      return _buildActive(context, theme);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        theme.accentColor,
                        VeloceBrand.highlightWhite,
                        0.18,
                      )!,
                      theme.accentColor,
                      Color.lerp(
                        theme.accentColor,
                        VeloceBrand.shadowBlack,
                        0.16,
                      )!,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.accentColor.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(_modeIcon(), color: theme.onAccentColor, size: 29),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _prepTitle(l10n),
                      style: context.headlineLarge.copyWith(
                        fontSize: 27,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _provider.mode == CardioMode.swimming
                          ? l10n.swimmingPrepSubtitle
                          : l10n.runningPrepSubtitle,
                      style: context.bodySmall.copyWith(
                        color: theme.secondaryTextColor,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_provider.usesGps)
          _buildSetupCard(context, theme, l10n)
        else
          _buildSwimmingInfoCard(context, theme, l10n),
        const SizedBox(height: 18),
        if (startErrorText != null)
          _buildErrorBox(context, theme, startErrorText, _provider.startError),
        const SizedBox(height: 18),
        _buildStartButton(context, theme, l10n),
        const SizedBox(height: 28),
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: theme.accentColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXxs),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _historyTitle(l10n),
              style: context.titleLarge.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_provider.history.isEmpty)
          LiquidGlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            borderRadius: AppDimensions.radiusSheet,
            blur: 16,
            tint: const Color(0x8C181716),
            child: Column(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.accentColor.withValues(alpha: 0.10),
                    border: Border.all(
                      color: theme.accentColor.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Icon(_modeIcon(), color: theme.accentColor, size: 24),
                ),
                const SizedBox(height: 10),
                Text(
                  _historyEmpty(l10n),
                  textAlign: TextAlign.center,
                  style: context.bodyMedium.copyWith(
                    color: theme.secondaryTextColor,
                  ),
                ),
              ],
            ),
          )
        else
          for (final record in _provider.history.take(8))
            _RunHistoryCard(record: record),
      ],
    );
  }

  Widget _buildStartButton(
    BuildContext context,
    AppThemeData theme,
    AppLocalizations l10n,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        key: const Key('run-start-button'),
        onPressed:
            _busy ||
                (_provider.usesGps &&
                    !_provider.hasGpsFix &&
                    !_provider.isActive)
            ? null
            : _start,
        style: glassPrimaryButtonStyle(theme, height: 58),
        icon: Icon(_modeIcon(), size: 24),
        label: Text(_startLabel(l10n)),
      ),
    );
  }

  void _recenterMap() {
    final point = _provider.latestPoint;
    if (point == null) {
      _provider.prewarmLocation();
      return;
    }
    if (_mapReady) {
      final target = LatLng(point.latitude, point.longitude);
      _lastCenteredPoint = point;
      _mapController.move(target, 17);
      setState(() => _mapZoom = 17);
    }
  }

  Widget _buildGpsExperience(BuildContext context, AppThemeData theme) {
    final l10n = context.l10n;
    final active = _provider.isActive;
    final startErrorText = _startErrorMessage(_provider.startError, l10n);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildMap(context, theme, fill: true, bare: true),
        // 地图全屏铺底；上方仅浮数据条与定位状态，底部只放当前主操作。
        Positioned(
          left: 12,
          right: 12,
          top: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFloatingStatsBar(context, theme),
              const SizedBox(height: 8),
              Center(child: _buildGpsStatusPill(context, theme, l10n)),
              if (!active && _provider.gpsSignalWeak) ...[
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xD90B0D0F),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusChip,
                      ),
                      border: Border.all(
                        color: theme.warningColor.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      l10n.runningGpsWeak,
                      key: const Key('run-gps-weak-hint'),
                      style: context.labelLarge.copyWith(
                        color: theme.warningColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (active) ...[
          Positioned(
            right: 12,
            bottom: bottomInset + 100,
            child: Column(
              children: [
                _buildMapControlButton(
                  key: const Key('run-recenter-button'),
                  tooltip: l10n.runningRecenter,
                  icon: Icons.my_location_rounded,
                  theme: theme,
                  onTap: _recenterMap,
                ),
                const SizedBox(height: 8),
                _buildScaleBar(theme),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: bottomInset + 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_provider.saveError) ...[
                  Text(
                    l10n.runningSaveError,
                    style: context.bodySmall.copyWith(color: theme.errorColor),
                  ),
                  const SizedBox(height: 8),
                ],
                if (_provider.isPaused) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xD90B0D0F),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusChip,
                      ),
                    ),
                    child: Text(
                      l10n.runningPause,
                      style: context.labelLarge.copyWith(
                        color: theme.accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                _buildActiveActionBar(context, theme),
              ],
            ),
          ),
        ] else ...[
          Positioned(
            right: 12,
            bottom: MediaQuery.sizeOf(context).height * 0.40,
            child: Column(
              children: [
                _buildMapControlButton(
                  key: const Key('run-recenter-button'),
                  tooltip: l10n.runningRecenter,
                  icon: Icons.my_location_rounded,
                  theme: theme,
                  onTap: _recenterMap,
                ),
                const SizedBox(height: 8),
                _buildScaleBar(theme),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: bottomInset + 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (startErrorText != null)
                  _buildErrorBox(
                    context,
                    theme,
                    startErrorText,
                    _provider.startError,
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.34,
                  ),
                  child: SingleChildScrollView(
                    child: _buildSetupCard(context, theme, l10n),
                  ),
                ),
                const SizedBox(height: 10),
                _buildStartButton(context, theme, l10n),
              ],
            ),
          ),
        ],
        if (!active && _provider.usesGps)
          Positioned(
            left: 14,
            bottom: active
                ? bottomInset + 110
                : MediaQuery.sizeOf(context).height * 0.34 + 34,
            child: Text(
              l10n.runningMapAttribution,
              style: context.bodySmall.copyWith(
                fontSize: 10,
                color: theme.textColor.withValues(alpha: 0.82),
                backgroundColor: const Color(0x990B0D0F),
              ),
            ),
          )
        else if (active)
          Positioned(
            left: 14,
            bottom: bottomInset + 94,
            child: Text(
              l10n.runningMapAttribution,
              style: context.bodySmall.copyWith(
                fontSize: 10,
                color: theme.textColor.withValues(alpha: 0.82),
                backgroundColor: const Color(0x990B0D0F),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFloatingStatsBar(BuildContext context, AppThemeData theme) {
    final l10n = context.l10n;
    final distance = _provider.distanceMeters;
    final pace = _provider.averagePaceSecondsPerKm;
    final paceText = pace == null
        ? '--'
        : l10n.runningPaceUnit('${pace ~/ 60}:${_pad(pace % 60)}');
    Widget label(String text) => Text(
      text,
      style: context.bodySmall.copyWith(
        color: VeloceBrand.highlightWhite.withValues(alpha: 0.72),
        fontSize: 11,
      ),
    );
    return Container(
      key: const Key('run-floating-stats'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xD90B0D0F),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSheet),
        border: Border.all(
          color: VeloceBrand.highlightWhite.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: VeloceBrand.shadowBlack.withValues(alpha: 0.30),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(l10n.runningDistance),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _formatDistance(distance),
                    key: const Key('run-distance-value'),
                    style: context.titleLarge.copyWith(
                      fontFamily: 'Rajdhani',
                      fontSize: 40,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: theme.accentColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(l10n.runningDuration),
                Text(
                  _formatDuration(_provider.elapsedSeconds),
                  key: const Key('run-duration-value'),
                  style: context.titleLarge.copyWith(
                    fontFamily: 'Rajdhani',
                    fontSize: 23,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: VeloceBrand.highlightWhite,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(l10n.runningPace),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    paceText,
                    key: const Key('run-pace-value'),
                    style: context.titleLarge.copyWith(
                      fontFamily: 'Rajdhani',
                      fontSize: 23,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: VeloceBrand.highlightWhite,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapControlButton({
    required Key key,
    required String tooltip,
    required IconData icon,
    required AppThemeData theme,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        key: key,
        color: const Color(0xE60B0D0F),
        shape: CircleBorder(
          side: BorderSide(
            color: VeloceBrand.highlightWhite.withValues(alpha: 0.16),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 21, color: const Color(0xFFFFFFFF)),
          ),
        ),
      ),
    );
  }

  Widget _buildScaleBar(AppThemeData theme) {
    final zoom = _mapZoom;
    final lat = _provider.latestPoint?.latitude ?? 39.9;
    final mpp =
        156543.03392 *
        math.cos(lat * math.pi / 180) /
        math.pow(2, zoom.clamp(3, 21));
    const nice = <double>[5, 10, 20, 50, 100, 200, 500, 1000, 2000, 5000];
    double picked = nice.first;
    for (final value in nice) {
      if (value / mpp <= 84) picked = value;
    }
    final width = (picked / mpp).clamp(30.0, 90.0);
    final text = picked >= 1000
        ? '${(picked / 1000).toStringAsFixed(picked % 1000 == 0 ? 0 : 1)} km'
        : '${picked.round()} m';
    return Container(
      key: const Key('run-scale-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xCC0B0D0F),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: context.bodySmall.copyWith(
              color: VeloceBrand.highlightWhite,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: width,
            height: 3,
            decoration: BoxDecoration(
              color: VeloceBrand.highlightWhite,
              border: Border.all(
                color: VeloceBrand.highlightWhite.withValues(alpha: 0.7),
                width: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 游泳模式没有 GPS 权限卡：说明计时/结束录入距离的规则。
  Widget _buildSwimmingInfoCard(
    BuildContext context,
    AppThemeData theme,
    AppLocalizations l10n,
  ) {
    return LiquidGlassCard(
      borderRadius: AppDimensions.radiusSheet,
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.accentColor.withValues(alpha: 0.14),
                  border: Border.all(
                    color: theme.accentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.pool_rounded,
                  color: theme.accentColor,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.cardioModeSwimming,
                  style: context.titleLarge.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.swimmingPrepHint,
            style: context.bodyMedium.copyWith(
              color: theme.secondaryTextColor,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupCard(
    BuildContext context,
    AppThemeData theme,
    AppLocalizations l10n,
  ) {
    final permission = _provider.permission;
    return LiquidGlassCard(
      borderRadius: AppDimensions.radiusSheet,
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      boxShadows: [
        BoxShadow(
          color: VeloceBrand.shadowBlack.withValues(alpha: 0.38),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.accentColor.withValues(alpha: 0.14),
                  border: Border.all(
                    color: theme.accentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.gps_fixed_rounded,
                  color: theme.accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.runningSetupTitle,
                style: context.titleLarge.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildGuideRow(
            Icons.gps_fixed_rounded,
            l10n.runningGuidePrecise,
            theme,
          ),
          const SizedBox(height: 8),
          _buildGuideRow(
            Icons.location_on_outlined,
            l10n.runningGuideBackground,
            theme,
          ),
          const SizedBox(height: 8),
          _buildGuideRow(
            Icons.battery_saver_rounded,
            l10n.runningGuideBattery,
            theme,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: permission == LocationPermission.always
                  ? theme.accentColor.withValues(alpha: 0.12)
                  : const Color(0x0FFFFFFF),
              borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
              border: Border.all(
                color: permission == LocationPermission.always
                    ? theme.accentColor.withValues(alpha: 0.34)
                    : const Color(0x20FFFFFF),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: permission == LocationPermission.always
                        ? theme.accentColor
                        : theme.secondaryTextColor,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _permissionText(_provider, l10n),
                    key: const Key('run-permission-status'),
                    style: context.bodySmall.copyWith(
                      color: permission == LocationPermission.always
                          ? theme.accentColor
                          : theme.textColor.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                key: const Key('run-request-permission-button'),
                onPressed: () => _provider.requestLocationPermission(),
                icon: const Icon(Icons.my_location_rounded, size: 18),
                style: glassSecondaryButtonStyle(theme),
                label: Text(l10n.runningRequestPermission),
              ),
              if (permission == LocationPermission.whileInUse)
                OutlinedButton.icon(
                  key: const Key('run-request-background-button'),
                  onPressed: () =>
                      _provider.requestBackgroundLocationPermission(),
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  style: glassSecondaryButtonStyle(theme),
                  label: Text(l10n.runningRequestBackgroundPermission),
                ),
              if (permission == LocationPermission.deniedForever ||
                  permission == LocationPermission.denied)
                OutlinedButton.icon(
                  key: const Key('run-open-settings-button'),
                  onPressed: () => _provider.openAppSettings(),
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  style: glassSecondaryButtonStyle(theme),
                  label: Text(l10n.runningOpenSettings),
                ),
              OutlinedButton.icon(
                key: const Key('run-battery-button'),
                onPressed: () async {
                  await BatteryOptimizationService.requestIgnoreBatteryOptimizations();
                },
                icon: const Icon(Icons.battery_saver_rounded, size: 18),
                style: glassSecondaryButtonStyle(theme),
                label: Text(l10n.runningBatteryWhitelist),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuideRow(IconData icon, String text, AppThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: theme.accentColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: context.bodySmall.copyWith(
              color: theme.textColor.withValues(alpha: 0.86),
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBox(
    BuildContext context,
    AppThemeData theme,
    String message,
    RunningStartError? error,
  ) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: context.bodySmall.copyWith(color: theme.errorColor),
          ),
          if (error == RunningStartError.locationDisabled)
            TextButton(
              key: const Key('run-open-location-button'),
              onPressed: () async {
                await _provider.openLocationSettings();
                await _provider.refreshPermission();
              },
              child: Text(l10n.runningOpenLocationSettings),
            ),
          if (error == RunningStartError.permissionDeniedForever)
            TextButton(
              onPressed: () => _provider.openAppSettings(),
              child: Text(l10n.runningOpenSettings),
            ),
        ],
      ),
    );
  }

  Widget _buildActive(BuildContext context, AppThemeData theme) {
    final l10n = context.l10n;
    if (_provider.mode == CardioMode.swimming) {
      return _buildSwimmingActive(context, theme);
    }
    final errorAndPaused = <Widget>[
      if (_provider.saveError) ...[
        const SizedBox(height: 10),
        Text(
          l10n.runningSaveError,
          textAlign: TextAlign.center,
          style: context.bodySmall.copyWith(color: theme.errorColor),
        ),
      ],
      if (_provider.isPaused) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: theme.accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
            border: Border.all(
              color: theme.accentColor.withValues(alpha: 0.28),
            ),
          ),
          child: Text(
            l10n.runningPause,
            style: context.labelLarge.copyWith(color: theme.accentColor),
          ),
        ),
      ],
    ];
    final actions = _buildActiveActionBar(context, theme);
    return LayoutBuilder(
      builder: (context, constraints) {
        // 高屏：地图吃掉剩余高度，操作按钮固定在屏幕下方，留白不再堆在底部。
        if (constraints.maxHeight >= 560) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatsRow(context, theme),
                const SizedBox(height: 12),
                Expanded(child: _buildMap(context, theme, fill: true)),
                ...errorAndPaused,
                const SizedBox(height: 16),
                actions,
              ],
            ),
          );
        }
        // 矮屏/分屏：退回滚动布局，保证不溢出。
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _buildStatsRow(context, theme),
            const SizedBox(height: 12),
            _buildMap(context, theme),
            ...errorAndPaused,
            const SizedBox(height: 16),
            actions,
          ],
        );
      },
    );
  }

  /// 游泳模式：不用 GPS/地图，只做橙焰玻璃计时盘 + 暂停/结束（结束录入距离）。
  Widget _buildSwimmingActive(BuildContext context, AppThemeData theme) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: LiquidGlassCard(
                borderRadius: 38,
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
                borderColor: theme.accentColor.withValues(alpha: 0.26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.accentColor.withValues(alpha: 0.14),
                        border: Border.all(
                          color: theme.accentColor.withValues(alpha: 0.38),
                        ),
                      ),
                      child: Icon(
                        Icons.pool_rounded,
                        color: theme.accentColor,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _modeTitle(l10n),
                      style: context.labelLarge.copyWith(
                        color: theme.accentColor,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formatDuration(_provider.elapsedSeconds),
                        key: const Key('run-duration-value'),
                        style: context.titleLarge.copyWith(
                          fontFamily: 'Rajdhani',
                          fontSize: 88,
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          color: theme.textColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          shadows: [
                            Shadow(
                              color: theme.accentColor.withValues(alpha: 0.25),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 28,
                      height: 3,
                      decoration: BoxDecoration(
                        color: theme.accentColor,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusXxs,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.swimmingActiveHint,
                      textAlign: TextAlign.center,
                      style: context.bodySmall.copyWith(
                        color: theme.secondaryTextColor,
                        height: 1.5,
                      ),
                    ),
                    if (_provider.isPaused) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.runningPause,
                        style: context.labelLarge.copyWith(
                          color: theme.accentColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildActiveActionBar(context, theme),
        ],
      ),
    );
  }

  Widget _buildActiveActionBar(BuildContext context, AppThemeData theme) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Tooltip(
          message: _provider.isRunning ? l10n.runningPause : l10n.runningResume,
          child: Material(
            color: const Color(0xD90B0D0F),
            shape: CircleBorder(
              side: BorderSide(
                color: theme.accentColor.withValues(alpha: 0.75),
                width: 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('run-pause-button'),
              customBorder: const CircleBorder(),
              onTap: _provider.isRunning ? _provider.pause : _provider.resume,
              child: SizedBox(
                width: 68,
                height: 68,
                child: Icon(
                  _provider.isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 34,
                  color: theme.accentColor,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            key: const Key('run-finish-button'),
            onPressed: _finish,
            style: glassPrimaryButtonStyle(theme, height: 58),
            icon: const Icon(Icons.flag_rounded, size: 22),
            label: Text(l10n.runningFinish),
          ),
        ),
      ],
    );
  }

  Widget _buildStopped(
    BuildContext context,
    AppThemeData theme,
    RunRecord record,
  ) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        LiquidGlassCard(
          padding: const EdgeInsets.all(14),
          borderRadius: AppDimensions.radiusSheet,
          borderColor: theme.accentColor.withValues(alpha: 0.30),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: theme.accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.runningSaved,
                      style: context.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.accentColor,
                      ),
                    ),
                    Text(
                      l10n.runningSavedSummary,
                      style: context.bodySmall.copyWith(
                        color: theme.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildStatsRow(context, theme, record: record),
        const SizedBox(height: 12),
        if (_provider.usesGps) _buildMap(context, theme, record: record),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            key: const Key('run-done-button'),
            onPressed: () => _provider.reset(),
            style: glassPrimaryButtonStyle(theme),
            child: Text(l10n.runningDone),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    AppThemeData theme, {
    RunRecord? record,
  }) {
    final l10n = context.l10n;
    final duration = record?.durationSeconds ?? _provider.elapsedSeconds;
    final distance = record?.distanceMeters ?? _provider.distanceMeters;
    String? paceText;
    if (record != null) {
      final pace = record.averagePaceSecondsPerKm;
      if (pace != null) {
        paceText = l10n.runningPaceUnit('${pace ~/ 60}:${_pad(pace % 60)}');
      }
    } else {
      paceText = _formatPace(_provider, l10n);
    }
    final waitingForGps =
        record == null && _provider.usesGps && !_provider.hasGpsFix;
    final distanceText = waitingForGps
        ? l10n.runningGpsLocating
        : _formatDistance(distance);
    final paceValue = waitingForGps
        ? l10n.runningGpsLocating
        : (paceText ?? '--');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 参考主流跑步 App：距离是主角，时长/配速为辅；层级一眼能分出来。
        _statCard(
          context,
          theme,
          l10n.runningDistance,
          distanceText,
          const Key('run-distance-value'),
          emphasized: true,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _statCard(
                context,
                theme,
                l10n.runningDuration,
                _formatDuration(duration),
                const Key('run-duration-value'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statCard(
                context,
                theme,
                l10n.runningPace,
                paceValue,
                const Key('run-pace-value'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context,
    AppThemeData theme,
    String label,
    String value,
    Key key, {
    bool emphasized = false,
  }) {
    final valueText = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        value,
        key: key,
        style: context.titleLarge.copyWith(
          fontFamily: 'Rajdhani',
          fontSize: emphasized ? 44 : 26,
          height: 1.0,
          letterSpacing: 0.2,
          fontWeight: FontWeight.w700,
          color: theme.accentColor,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    return LiquidGlassCard(
      borderRadius: emphasized
          ? AppDimensions.radiusSheet
          : AppDimensions.radiusXl,
      padding: EdgeInsets.symmetric(
        horizontal: emphasized ? 16 : 12,
        vertical: emphasized ? 12 : 11,
      ),
      blur: 16,
      tint: const Color(0xA6191816),
      child: emphasized
          ? Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: context.bodySmall.copyWith(
                          color: theme.secondaryTextColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      valueText,
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.accentColor.withValues(alpha: 0.12),
                    border: Border.all(
                      color: theme.accentColor.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Icon(
                    Icons.route_rounded,
                    color: theme.accentColor,
                    size: 21,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.bodySmall.copyWith(
                    color: theme.secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                valueText,
              ],
            ),
    );
  }

  Widget _buildMap(
    BuildContext context,
    AppThemeData theme, {
    RunRecord? record,
    bool fill = false,
    bool bare = false,
  }) {
    final l10n = context.l10n;
    final route = record?.route ?? _provider.route;
    final points = route
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
    final latest = record?.route.isNotEmpty == true
        ? record!.route.last
        : _provider.latestPoint;
    final last = latest == null
        ? null
        : LatLng(latest.latitude, latest.longitude);
    final initialCenter = last ?? const LatLng(39.9087, 116.3975);
    final mapStack = Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: 16,
            // 高对比暗色路网（CARTO dark，基于 OSM 数据），保留路名与路网对比。
            backgroundColor: const Color(0xFF0E1012),
            onPositionChanged: (camera, hasGesture) {
              if (hasGesture && mounted) {
                setState(() => _mapZoom = camera.zoom);
              }
            },
            onMapReady: () {
              _mapReady = true;
              final point = _provider.latestPoint;
              if (point != null && record == null) {
                _lastCenteredPoint = point;
                _mapController.move(
                  LatLng(point.latitude, point.longitude),
                  16,
                );
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png',
              userAgentPackageName: 'com.yhe39658.veloce',
              maxZoom: 20,
              maxNativeZoom: 20,
            ),
            if (points.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    strokeWidth: 14,
                    color: theme.accentColor.withValues(alpha: 0.16),
                  ),
                  Polyline(
                    points: points,
                    strokeWidth: 9,
                    color: theme.accentColor.withValues(alpha: 0.35),
                  ),
                  Polyline(
                    points: points,
                    strokeWidth: 5,
                    color: theme.accentColor,
                  ),
                ],
              ),
            if (last != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: last,
                    width: 52,
                    height: 52,
                    child: _buildRunnerMarker(latest, theme),
                  ),
                ],
              ),
          ],
        ),
        if (record == null && _provider.usesGps && !bare)
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: Center(child: _buildGpsStatusPill(context, theme, l10n)),
          ),
        if (!bare)
          Positioned(
            left: 8,
            right: 8,
            bottom: 4,
            child: Text(
              l10n.runningMapAttribution,
              textAlign: TextAlign.center,
              style: context.bodySmall.copyWith(
                fontSize: 10,
                color: theme.textColor,
                backgroundColor: theme.surfaceColor.withValues(alpha: 0.75),
              ),
            ),
          ),
      ],
    );
    if (bare) return ClipRect(child: mapStack);
    return LiquidGlassCard(
      padding: const EdgeInsets.all(6),
      borderRadius: AppDimensions.radiusSheet,
      blur: 16,
      tint: const Color(0x8A151515),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        child: fill ? mapStack : SizedBox(height: 300, child: mapStack),
      ),
    );
  }

  Widget _buildRunnerMarker(RunPoint? latest, AppThemeData theme) {
    final heading = ((latest?.headingDegrees ?? 0) % 360) * math.pi / 180;
    return Transform.rotate(
      angle: heading,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.accentColor.withValues(alpha: 0.18),
              border: Border.all(
                color: theme.accentColor.withValues(alpha: 0.24),
                width: 1.5,
              ),
            ),
          ),
          Positioned(
            top: 1,
            child: Icon(
              Icons.navigation_rounded,
              size: 15,
              color: VeloceBrand.highlightWhite,
            ),
          ),
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: VeloceBrand.highlightWhite,
              boxShadow: [
                BoxShadow(
                  color: theme.accentColor.withValues(alpha: 0.55),
                  blurRadius: 9,
                ),
              ],
            ),
          ),
          Container(
            width: 19,
            height: 19,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGpsStatusPill(
    BuildContext context,
    AppThemeData theme,
    AppLocalizations l10n,
  ) {
    final hasFix = _provider.hasGpsFix;
    final hasError = _provider.gpsStreamError;
    final accuracy = _provider.gpsAccuracyMeters;
    final weak = _provider.gpsSignalWeak;
    final title = hasError
        ? l10n.runningGpsUnavailable
        : hasFix
        ? l10n.runningGpsLocked
        : weak
        ? l10n.runningGpsWeak
        : l10n.runningGpsLocatingMap;
    final icon = hasError
        ? Icons.gps_off_rounded
        : hasFix
        ? Icons.gps_fixed_rounded
        : weak
        ? Icons.signal_cellular_alt_2_bar_rounded
        : Icons.gps_not_fixed_rounded;
    final titleColor = hasError
        ? theme.errorColor
        : hasFix
        ? theme.accentColor
        : weak
        ? theme.warningColor
        : theme.textColor;
    return Container(
      key: const Key('run-gps-status'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: theme.surfaceColor.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
        border: Border.all(
          color: (hasFix ? theme.accentColor : theme.textColor).withValues(
            alpha: 0.28,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: titleColor),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  key: const Key('run-gps-status-text'),
                  style: context.bodySmall.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasFix && accuracy != null)
                  Text(
                    l10n.runningGpsAccuracy(accuracy.round()),
                    key: const Key('run-gps-accuracy-text'),
                    style: context.bodySmall.copyWith(
                      fontSize: 10,
                      color: theme.secondaryTextColor,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RunHistoryCard extends StatelessWidget {
  final RunRecord record;

  const _RunHistoryCard({required this.record});

  String _pad(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final dist = record.distanceMeters < 1000
        ? '${record.distanceMeters.round()} m'
        : '${(record.distanceMeters / 1000).toStringAsFixed(2)} km';
    final pace = record.averagePaceSecondsPerKm;
    final paceText = pace == null
        ? '--'
        : l10n.runningPaceUnit('${pace ~/ 60}:${_pad(pace % 60)}');
    final started = record.startedAt;
    final dateText =
        '${started.year}-${_pad(started.month)}-${_pad(started.day)} '
        '${_pad(started.hour)}:${_pad(started.minute)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LiquidGlassCard(
        padding: const EdgeInsets.all(14),
        borderRadius: AppDimensions.radiusXl,
        blur: 16,
        tint: const Color(0x9C181716),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateText,
              style: context.bodySmall.copyWith(
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    dist,
                    style: context.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.accentColor,
                    ),
                  ),
                ),
                Text(
                  '${_formatDuration(record.durationSeconds)} · ${l10n.runningPace} $paceText',
                  style: context.bodySmall.copyWith(color: theme.textColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) return '$h:${_pad(m)}:${_pad(s)}';
    return '${_pad(m)}:${_pad(s)}';
  }
}

/// 跑步开始前的全屏 3→2→1→GO 倒计时（每个数字 1 秒，缩放入场）。
/// 倒计时期间 RunningProvider 已在后台预热 GPS 流，到 GO 才开始计时。
class _RunCountdownOverlay extends StatelessWidget {
  final int value; // 3,2,1,0=GO
  final String goLabel;

  const _RunCountdownOverlay({required this.value, required this.goLabel});

  @override
  Widget build(BuildContext context) {
    final isGo = value == 0;
    return Material(
      color: VeloceBrand.black,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.8,
            colors: [
              VeloceBrand.orange.withValues(alpha: 0.16),
              VeloceBrand.black,
              VeloceBrand.black,
            ],
            stops: const [0.0, 0.42, 1.0],
          ),
        ),
        child: Center(
          child: Semantics(
            liveRegion: true,
            label: isGo ? goLabel : '$value',
            child: TweenAnimationBuilder<double>(
              key: ValueKey(value),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: isGo ? 300 : 430),
              curve: Curves.easeOutBack,
              builder: (context, t, child) {
                final opacity = isGo
                    ? t.clamp(0.0, 1.0)
                    : (t * 2).clamp(0.0, 1.0);
                final scale = isGo ? 0.72 + 0.28 * t : 0.55 + 0.45 * t;
                return Opacity(
                  opacity: opacity,
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: Container(
                width: isGo ? 240 : 250,
                height: isGo ? 240 : 250,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: VeloceBrand.orange.withValues(alpha: 0.06),
                  border: Border.all(
                    color: VeloceBrand.orange.withValues(alpha: 0.55),
                    width: 2,
                  ),
                ),
                child: Text(
                  isGo ? goLabel : '$value',
                  key: Key('run-countdown-$value'),
                  style: TextStyle(
                    fontFamily: isGo ? null : 'Rajdhani',
                    fontSize: isGo ? 86 : 168,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isGo ? 2 : 0,
                    color: VeloceBrand.orange,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 游泳结束时录入本次距离（默认公里，可切米）；返回米数或 null。
class _SwimDistanceDialog extends StatefulWidget {
  final int durationSeconds;

  const _SwimDistanceDialog({required this.durationSeconds});

  @override
  State<_SwimDistanceDialog> createState() => _SwimDistanceDialogState();
}

class _SwimDistanceDialogState extends State<_SwimDistanceDialog> {
  final TextEditingController _controller = TextEditingController();
  String _unit = 'km';
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.watch<ThemeProvider>().currentTheme;
    return AlertDialog(
      title: Text(l10n.trainingCardioDistanceTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.trainingCardioDurationLabel}  ${formatCardioClock(widget.durationSeconds)}',
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('run-swim-distance-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: l10n.trainingCardioDistanceFieldLabel,
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 10),
          Text(
            l10n.trainingCardioUnitLabel,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const Key('run-swim-unit-km'),
                label: Text(l10n.cardioKilometersShort),
                selected: _unit == 'km',
                onSelected: (_) => setState(() => _unit = 'km'),
              ),
              ChoiceChip(
                key: const Key('run-swim-unit-m'),
                label: Text(l10n.cardioMetersShort),
                selected: _unit == 'm',
                onSelected: (_) => setState(() => _unit = 'm'),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.widgetCancel),
        ),
        TextButton(
          key: const Key('run-swim-distance-confirm'),
          onPressed: () {
            final raw = _controller.text.trim().replaceAll(',', '.');
            final value = double.tryParse(raw);
            if (value == null || value <= 0) {
              setState(() => _error = l10n.trainingCardioDistanceInvalid);
              return;
            }
            Navigator.pop(context, _unit == 'km' ? value * 1000 : value);
          },
          child: Text(l10n.trainingCardioDistanceSave),
        ),
      ],
    );
  }
}
