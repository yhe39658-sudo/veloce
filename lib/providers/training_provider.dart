import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/service_locator.dart';
import '../services/notification_service.dart';
import '../services/timer_service.dart';

/// 训练状态枚举
enum TrainingState {
  idle, // 空闲，未开始
  exercising, // 运动中（正向计时）
  exercisePaused, // 运动暂停
  resting, // 休息中（倒计时）
  restPaused, // 休息暂停
  restEnded, // 休息倒计时结束，等待长按确认（持续响铃）
  preparing, // 确认后的 3-2-1 预备倒数
  completed, // 训练完成
}

/// 训练状态管理 Provider
class TrainingProvider extends ChangeNotifier {
  // 状态
  TrainingState _state = TrainingState.idle;
  int _currentSet = 0; // 当前组数
  int _restDuration = 60; // 自由训练/未指定时的默认休息时长（秒）
  int _activeRestDuration = 0; // 本次休息的倒计时总秒数（可按动作单独指定）
  int _restRemaining = 0; // 休息剩余时间（秒）
  int _prepareRemaining = 0; // 确认休息结束后 3-2-1 预备倒数
  int _exerciseTime = 0; // 运动时长（秒）
  int _exerciseTimeBase = 0; // 暂停前已累积的当前动作时长（秒）
  int _totalExerciseTime = 0; // 总运动时长（秒）
  int _totalRestTime = 0; // 总休息时长（秒）
  bool _isPaused = false;

  // 依赖（通知服务，用于空闲提醒）
  final NotificationService? _notificationService;

  // 空闲提醒（方案 A：exercising 持续过久时发通知）
  Timer? _idleReminderTimer;
  bool _idleReminderEnabled = true;
  int _idleReminderMinutes = 10;
  bool _idleReminderFired = false; // 当前 exercising 段是否已提醒过

  // 计时器
  Timer? _timer;
  Timer? _sessionTimer; // Session timer for UI updates
  Stopwatch? _stopwatch;
  Stopwatch? _sessionStopwatch; // Runs continuously from start to end
  int _sessionDuration = 0; // Total session duration in seconds
  DateTime?
  _sessionStartTime; // When session started (for accurate time tracking)
  DateTime? _pauseStartTime; // When session was paused (to exclude paused time)
  DateTime? _restStartTime; // When rest period started (for accurate countdown)

  /// 构造注入 NotificationService（测试可传 null 或 mock）
  TrainingProvider({NotificationService? notificationService})
    : _notificationService =
          notificationService ??
          (ServiceLocator.isRegistered<NotificationService>()
              ? ServiceLocator.get<NotificationService>()
              : null);

  // Getters
  TrainingState get state => _state;
  int get currentSet => _currentSet;

  /// 休息倒计时总时长：休息中为本次休息的时长（可能是计划里某动作的自定义值），
  /// 其余状态为 [setRestDuration] 设置的全局默认值。
  int get restDuration =>
      (_state == TrainingState.resting || _state == TrainingState.restPaused)
      ? _activeRestDuration
      : _restDuration;
  int get restRemaining => _restRemaining;
  int get exerciseTime => _exerciseTime;
  int get totalExerciseTime => _totalExerciseTime;
  int get totalRestTime => _totalRestTime;
  bool get isPaused => _isPaused;

  bool get isIdle => _state == TrainingState.idle;
  bool get isExercising => _state == TrainingState.exercising;
  bool get isExercisePaused => _state == TrainingState.exercisePaused;
  bool get isResting => _state == TrainingState.resting;
  bool get isRestPaused => _state == TrainingState.restPaused;
  bool get isRestEnded => _state == TrainingState.restEnded;
  bool get isPreparing => _state == TrainingState.preparing;
  int get prepareRemaining => _prepareRemaining;
  bool get isCompleted => _state == TrainingState.completed;

  /// 总时长（秒）
  int get sessionDuration => _sessionDuration;

  /// 时长是否异常（方案 B 的触发条件）：
  /// 总时长 ≥ 45 分钟 且 组均 > 15 分钟。
  /// 正常训练（组 + 组间休息）组均约 3-5 分钟；忘记停止会让组均飙升。
  bool get hasAbnormalDuration {
    if (_sessionDuration < 45 * 60) return false;
    final sets = _currentSet > 0 ? _currentSet : 1;
    return _sessionDuration / sets > 15 * 60;
  }

  /// 估算的实际训练时长（秒）：组数 × 5 分钟，下限 5 分钟。
  /// 作为修正对话框的预填值，用户可调整。
  int get estimatedSessionDuration {
    final estimate = (_currentSet > 0 ? _currentSet : 1) * 5 * 60;
    return estimate.clamp(5 * 60, _sessionDuration);
  }

  /// 修正会话时长（方案 B：保存前用户确认修正值）。
  /// 仅 completed 状态可用；修正值不能超过原计时（修正只减不增）。
  void correctSessionDuration(int seconds) {
    if (_state != TrainingState.completed) return;
    if (seconds <= 0) return;
    _sessionDuration = seconds.clamp(0, _sessionDuration);
    notifyListeners();
  }

  /// 测试专用：注入会话时长（真实时长由墙钟计算，无法在测试中快进）。
  @visibleForTesting
  void debugSetSessionDuration(int seconds) {
    _sessionDuration = seconds;
  }

  /// 格式化的总时长 MM:SS
  String get sessionDurationFormatted {
    final minutes = _sessionDuration ~/ 60;
    final seconds = _sessionDuration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// 设置休息时长
  void setRestDuration(int seconds) {
    if (_state != TrainingState.idle) return;
    _restDuration = seconds;
    notifyListeners();
  }

  /// 申请通知权限（休息结束提醒、空闲提醒都依赖通知）。
  ///
  /// 只在用户点「开始运动」时调用：应用商店要求权限在用户触发对应功能时
  /// 申请，不得在启动阶段申请。用户拒绝或申请出错都不影响训练。
  Future<void> requestNotificationPermission() async {
    try {
      await _notificationService?.requestPermissions();
    } catch (e) {
      debugPrint('Failed to request notification permission: $e');
    }
  }

  /// 休息结束要由系统闹钟在锁屏/后台准时通知，开始训练时一并申请精确闹钟权限。
  Future<void> requestExactAlarmPermission() async {
    try {
      await _notificationService?.requestExactAlarmPermission();
    } catch (e) {
      debugPrint('Failed to request exact alarm permission: $e');
    }
  }

  /// 开始运动
  void startExercise() {
    if (_state != TrainingState.idle && _state != TrainingState.completed) {
      return;
    }

    _state = TrainingState.exercising;
    _currentSet = 1;
    _exerciseTime = 0;
    _exerciseTimeBase = 0;
    _totalExerciseTime = 0;
    _totalRestTime = 0;
    _sessionDuration = 0;
    _isPaused = false;

    // Start session stopwatch (runs continuously)
    _sessionStopwatch = Stopwatch()..start();
    _sessionStartTime =
        DateTime.now(); // Record actual start time for accurate tracking
    _pauseStartTime = null;
    _startSessionTimer();

    // Start exercise stopwatch
    _stopwatch = Stopwatch()..start();
    _startExerciseTimer();

    // 空闲提醒：刷新配置（设置页可能改过）并开始计时
    _refreshIdleReminderPrefsAndSchedule();

    if (_canUsePlatformServices) {
      TimerService.startService();
      _updateServiceNotification();
    }

    notifyListeners();
  }

  /// 继续运动（从完成状态恢复）
  void resumeExercise() {
    if (_state != TrainingState.completed) return;

    _state = TrainingState.exercising;
    _isPaused = false;

    // Resume session stopwatch
    _sessionStopwatch?.start();
    _startSessionTimer();

    // Start new exercise stopwatch
    _stopwatch = Stopwatch()..start();
    _startExerciseTimer();

    _scheduleIdleReminder();

    if (_canUsePlatformServices) {
      TimerService.startService();
      _updateServiceNotification();
    }

    notifyListeners();
  }

  /// 暂停运动
  void pauseExercise() {
    if (_state != TrainingState.exercising) return;

    _cancelIdleReminder();
    _state = TrainingState.exercisePaused;
    _isPaused = true;
    _stopwatch?.stop();
    _exerciseTime = _exerciseTimeBase + (_stopwatch?.elapsed.inSeconds ?? 0);
    _exerciseTimeBase = _exerciseTime;
    _timer?.cancel();
    _timer = null;
    // 暂停session timer
    _sessionTimer?.cancel();
    _sessionTimer = null;
    // Fix: Also stop session stopwatch to prevent time accumulation during pause
    _sessionStopwatch?.stop();
    _pauseStartTime =
        DateTime.now(); // Record pause time to exclude from duration

    if (_canUsePlatformServices) {
      TimerService.stopService();
    }

    notifyListeners();
  }

  /// 继续运动（从暂停恢复）
  void resumeFromPause() {
    if (_state != TrainingState.exercisePaused) return;

    _scheduleIdleReminder();
    _state = TrainingState.exercising;
    _isPaused = false;
    // Fix: Resume session stopwatch too, not just exercise stopwatch
    _absorbPauseIntoSessionStart(); // 暂停区间不计入会话时长
    _sessionStopwatch?.start();
    _exerciseTimeBase = _exerciseTime;
    _stopwatch = Stopwatch()..start();
    _startExerciseTimer();
    // 重新启动session timer
    _startSessionTimer();

    if (_canUsePlatformServices) {
      TimerService.startService();
      _updateServiceNotification();
    }

    notifyListeners();
  }

  /// 把当前暂停区间从会话时长中剔除：将 [_sessionStartTime] 前移暂停的
  /// 墙钟时长。所有 `_sessionDuration` 计算点都以
  /// `now - _sessionStartTime` 为准，前移起点即等价于排除暂停区间。
  /// 非暂停态调用是安全的 no-op（幂等）。
  void _absorbPauseIntoSessionStart() {
    final pauseStart = _pauseStartTime;
    final sessionStart = _sessionStartTime;
    if (pauseStart == null || sessionStart == null) return;
    _sessionStartTime = sessionStart.add(DateTime.now().difference(pauseStart));
    _pauseStartTime = null;
  }

  /// 开始休息
  ///
  /// [durationSeconds] 可指定本次休息时长（计划模式按刚完成动作的
  /// customRestSeconds ?? 计划默认值传入）；不传则用全局默认 [restDuration]。
  /// 单次覆盖不会改掉全局默认值，休息结束后下一次仍可重新指定。
  void startRest({int? durationSeconds}) {
    if (_state != TrainingState.exercising) return;

    _cancelIdleReminder();
    // 保存当前运动时间
    _totalExerciseTime += _exerciseTime;

    final requested = durationSeconds ?? _restDuration;
    _activeRestDuration = requested > 0 ? requested : _restDuration;
    _state = TrainingState.resting;
    _restRemaining = _activeRestDuration;
    _restStartTime = DateTime.now(); // 记录休息开始时间，用于后台恢复
    _stopwatch?.stop();
    _timer?.cancel();
    _timer = null;
    // Note: Session stopwatch continues running

    _startRestTimer();

    if (_canUsePlatformServices) {
      TimerService.startCountdown(duration: _activeRestDuration, mode: 'rest');
      // 同时注册系统精确闹钟：锁屏/后台/息屏由 AlarmManager 到点通知+响铃。
      TimerService.scheduleRestEndAlarm(seconds: _activeRestDuration);
    }

    notifyListeners();
  }

  /// 休息倒计时归零：不自动回到运动，停在「休息结束」等待长按确认，
  /// 同时开始持续响铃（闹钟音量 + 振动），直到确认或跳过。
  void _onRestCompleted() {
    if (_state != TrainingState.resting) return;
    _timer?.cancel();
    _timer = null;
    _restRemaining = 0;
    _totalRestTime += _activeRestDuration;
    _restStartTime = null;
    _state = TrainingState.restEnded;
    if (_canUsePlatformServices) {
      TimerService.startRestEndAlarm();
    }
    notifyListeners();
  }

  void _stopRestEndAlarm() {
    if (_canUsePlatformServices) {
      TimerService.stopRestEndAlarm();
    }
  }

  void _playPrepareBeep() {
    if (_canUsePlatformServices) {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.mediumImpact();
    }
  }

  /// 用户长按确认休息结束后：停铃，先 3-2-1 预备倒数，再进入下一组运动。
  void confirmRestEnded() {
    if (_state != TrainingState.restEnded) return;
    _stopRestEndAlarm();
    _timer?.cancel();
    _prepareRemaining = 3;
    _state = TrainingState.preparing;
    _playPrepareBeep();
    notifyListeners();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state != TrainingState.preparing) {
        timer.cancel();
        return;
      }
      if (_prepareRemaining > 1) {
        _prepareRemaining--;
        _playPrepareBeep();
        notifyListeners();
      } else {
        timer.cancel();
        _timer = null;
        _prepareRemaining = 0;
        _transitionToNextSet();
      }
    });
  }

  /// 跳过休息
  void skipRest() {
    if (_state == TrainingState.restEnded) {
      // 休息已结束但用户不想等长按确认：直接停铃进入下一组，不计时。
      _stopRestEndAlarm();
      _transitionToNextSet();
      return;
    }
    if (_state != TrainingState.resting) return;

    _timer?.cancel();
    _timer = null;

    if (_canUsePlatformServices) {
      TimerService.stopCountdown();
      TimerService.cancelRestEndAlarmSchedule();
    }

    // 保存已休息的时间
    final restedTime = _activeRestDuration - _restRemaining;
    _totalRestTime += restedTime;
    _stopRestEndAlarm();

    _transitionToNextSet();
  }

  /// 暂停休息
  void pauseRest() {
    if (_state != TrainingState.resting) return;

    _state = TrainingState.restPaused;
    _timer?.cancel();
    _timer = null;
    // _restRemaining is already set by startRest() / tick, just preserve it

    if (_canUsePlatformServices) {
      TimerService.stopCountdown();
      TimerService.cancelRestEndAlarmSchedule();
    }

    notifyListeners();
  }

  /// 恢复休息
  void resumeRest() {
    if (_state != TrainingState.restPaused) return;

    _state = TrainingState.resting;
    // Update _restStartTime so web fallback calculates correctly from now
    _restStartTime = DateTime.now().subtract(
      Duration(seconds: _activeRestDuration - _restRemaining),
    );
    _startRestTimer();

    if (_canUsePlatformServices) {
      TimerService.startCountdown(duration: _restRemaining, mode: 'rest');
      TimerService.scheduleRestEndAlarm(seconds: _restRemaining);
    }

    notifyListeners();
  }

  /// 结束训练
  void endWorkout() {
    if (_state != TrainingState.exercising &&
        _state != TrainingState.exercisePaused) {
      return;
    }

    _cancelIdleReminder();
    // 从暂停态直接结束时同样剔除暂停区间
    _absorbPauseIntoSessionStart();
    // 保存当前运动时间
    if (_state == TrainingState.exercising) {
      _totalExerciseTime += _exerciseTime;
    }

    _stopwatch?.stop();
    _stopwatch = null;
    _timer?.cancel();
    _timer = null;

    // Stop session stopwatch
    _sessionStopwatch?.stop();
    // Calculate final duration using DateTime for accuracy (works after background)
    final sessionStartTime = _sessionStartTime;
    if (sessionStartTime != null) {
      _sessionDuration = DateTime.now().difference(sessionStartTime).inSeconds;
    }
    _sessionTimer?.cancel();
    _sessionTimer = null;

    _state = TrainingState.completed;
    _isPaused = false;

    if (_canUsePlatformServices) {
      _stopRestEndAlarm();
      TimerService.stopService();
      TimerService.stopCountdown();
    }

    notifyListeners();
  }

  /// 重置训练
  void resetWorkout() {
    _cancelIdleReminder();
    _stopRestEndAlarm();
    _stopwatch?.stop();
    _stopwatch = null;
    _timer?.cancel();
    _timer = null;

    _sessionStopwatch?.stop();
    _sessionStopwatch = null;
    _sessionTimer?.cancel();
    _sessionTimer = null;

    _state = TrainingState.idle;
    _currentSet = 0;
    _exerciseTime = 0;
    _exerciseTimeBase = 0;
    _activeRestDuration = 0;
    _restRemaining = 0;
    _totalExerciseTime = 0;
    _totalRestTime = 0;
    _sessionDuration = 0;
    _isPaused = false;

    if (_canUsePlatformServices) {
      TimerService.stopService();
      TimerService.stopCountdown();
    }

    notifyListeners();
  }

  /// 有氧动作完成且有下一个动作时调用：不重置整场会话，只把当前动作的
  /// 计时归零并开始下一个动作（力量或有氧）。
  void continueAfterCardio() {
    if (_state != TrainingState.exercising &&
        _state != TrainingState.exercisePaused) {
      return;
    }
    _absorbPauseIntoSessionStart();
    _stopRestEndAlarm();
    _cancelIdleReminder();
    _totalExerciseTime += _exerciseTime;
    _exerciseTime = 0;
    _exerciseTimeBase = 0;
    _currentSet = 1;
    _isPaused = false;
    _stopwatch?.stop();
    _timer?.cancel();
    _timer = null;
    _state = TrainingState.exercising;
    _stopwatch = Stopwatch()..start();
    _startExerciseTimer();
    _sessionStopwatch?.start();
    _sessionTimer?.cancel();
    _sessionTimer = null;
    _startSessionTimer();
    _scheduleIdleReminder();
    if (_canUsePlatformServices) {
      TimerService.startService();
      _updateServiceNotification();
    }
    notifyListeners();
  }

  /// 获取训练数据
  Map<String, dynamic> getWorkoutData() {
    return {
      'totalSets': _currentSet,
      'totalExerciseTimeMs': _totalExerciseTime * 1000,
      'totalRestTimeMs': _totalRestTime * 1000,
      'sessionDurationMs': _sessionDuration * 1000,
    };
  }

  /// 刷新会话时长和休息倒计时（从后台恢复时调用）
  void refreshDuration() {
    final sessionStartTime = _sessionStartTime;
    if (sessionStartTime != null && _pauseStartTime == null) {
      _sessionDuration = DateTime.now().difference(sessionStartTime).inSeconds;
    }

    // 修复休息倒计时：同步轮询 Kotlin 获取权威时间
    if (_state == TrainingState.resting && _restStartTime != null) {
      // Poll native timer synchronously-style (fire-and-forget async)
      if (_canUsePlatformServices) {
        TimerService.getRemainingTime()
            .then((nativeState) {
              // State guard: only act if still resting (prevent double transition)
              if (_state != TrainingState.resting) return;

              if (nativeState['completed'] == true) {
                _onRestCompleted();
              } else {
                final nativeRemaining = nativeState['remaining'] as int? ?? 0;
                if (nativeRemaining > 0) {
                  _restRemaining = nativeRemaining;
                  notifyListeners();
                }
              }
            })
            .catchError((e) {
              debugPrint('Native timer poll error on resume: $e');
            });
      }

      // Rebuild timer (Flutter #94094: Timer.periodic may be unresponsive after background)
      _timer?.cancel();
      _timer = null;
      _startRestTimer();

      // Don't check _restRemaining <= 0 here — let the async poll or
      // the rebuilt _startRestTimer handle it to avoid double transition
    }

    notifyListeners();
  }

  // Private methods

  /// 读取空闲提醒配置（SharedPreferences）并调度提醒计时器。
  /// 每次 startExercise 时调用，保证设置页的修改在下次训练生效。
  Future<void> _refreshIdleReminderPrefsAndSchedule() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _idleReminderEnabled = prefs.getBool('idle_reminder_enabled') ?? true;
      _idleReminderMinutes = prefs.getInt('idle_reminder_minutes') ?? 10;
    } catch (_) {
      // 读不到就用默认值
    }
    _scheduleIdleReminder();
  }

  /// 调度空闲提醒：exercising 持续超过阈值（默认 10 分钟）发一次通知。
  /// 每个 exercising 段只提醒一次；暂停/休息/结束会取消，恢复时重新计时。
  void _scheduleIdleReminder() {
    _idleReminderTimer?.cancel();
    _idleReminderTimer = null;
    _idleReminderFired = false;
    if (!_idleReminderEnabled || _state != TrainingState.exercising) return;

    _idleReminderTimer = Timer(
      Duration(minutes: _idleReminderMinutes),
      _fireIdleReminder,
    );
  }

  void _cancelIdleReminder() {
    _idleReminderTimer?.cancel();
    _idleReminderTimer = null;
    _idleReminderFired = false;
  }

  void _fireIdleReminder() {
    if (_state != TrainingState.exercising || _idleReminderFired) return;
    _idleReminderFired = true;
    _notificationService?.showIdleReminder(minutes: _idleReminderMinutes);
  }

  /// Whether platform services (TimerService) are available.
  /// Returns false on web or when ServicesBinding is not initialized (e.g., unit tests).
  static bool get _canUsePlatformServices {
    if (kIsWeb) return false;
    try {
      // ignore: invalid_use_of_visible_for_testing_member
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  void _startExerciseTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final stopwatch = _stopwatch;
      if (stopwatch != null) {
        _exerciseTime = _exerciseTimeBase + stopwatch.elapsed.inSeconds;
        _updateServiceNotification();
        notifyListeners();
      }
    });
  }

  void _startSessionTimer() {
    _sessionTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      // Calculate duration from DateTime for accuracy (works in background)
      final sessionStartTime = _sessionStartTime;
      if (sessionStartTime != null && _pauseStartTime == null) {
        _sessionDuration = DateTime.now()
            .difference(sessionStartTime)
            .inSeconds;
        _updateServiceNotification();
        notifyListeners();
      }
    });
  }

  void _startRestTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      // Poll native timer — single source of truth for rest countdown
      if (_canUsePlatformServices) {
        try {
          final nativeState = await TimerService.getRemainingTime();
          _restRemaining = nativeState['remaining'] as int? ?? 0;

          // Native timer completed — transition with state guard
          if (nativeState['completed'] == true &&
              _state == TrainingState.resting) {
            _onRestCompleted();
            return;
          }
        } catch (e) {
          debugPrint('Native timer poll error: $e');
        }
      } else {
        // Web fallback: use DateTime
        final restStartTime = _restStartTime;
        if (restStartTime != null) {
          final elapsed = DateTime.now().difference(restStartTime).inSeconds;
          _restRemaining = (_activeRestDuration - elapsed).clamp(
            0,
            _activeRestDuration,
          );
        }
      }

      if (_restRemaining > 0) {
        // Only update UI — Kotlin handles notification during rest
        notifyListeners();
      } else if (_state == TrainingState.resting) {
        // Fallback: Dart-detected completion (shouldn't happen if Kotlin is running)
        _onRestCompleted();
      }
    });
  }

  void _transitionToNextSet() {
    _stopRestEndAlarm();
    _timer?.cancel();
    _timer = null;
    _prepareRemaining = 0;
    _currentSet++;
    _state = TrainingState.exercising;
    _exerciseTime = 0;
    _exerciseTimeBase = 0;
    _isPaused = false;
    _scheduleIdleReminder();
    // Note: Session stopwatch continues running

    _stopwatch = Stopwatch()..start();
    _startExerciseTimer();

    // Resume exercise notification (Dart manages during exercise, Kotlin during rest)
    if (_canUsePlatformServices) {
      _updateServiceNotification();
    }

    notifyListeners();
  }

  void _updateServiceNotification() {
    if (_canUsePlatformServices && _state != TrainingState.resting) {
      // Only update during exercise — Kotlin handles rest notifications.
      // Sends the raw mm:ss time; the localized "Exercising" prefix is
      // composed on the Kotlin side from Android string resources.
      TimerService.updateNotification(sessionDurationFormatted);
    }
  }

  @override
  void dispose() {
    _stopwatch?.stop();
    _sessionStopwatch?.stop();
    _timer?.cancel();
    _sessionTimer?.cancel();
    _idleReminderTimer?.cancel();
    _stopRestEndAlarm();
    super.dispose();
  }
}
