// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Veloce';

  @override
  String get navPlans => '训练计划';

  @override
  String get navHistory => '历史记录';

  @override
  String get navStats => '训练统计';

  @override
  String get navSettings => '设置';

  @override
  String get navTimer => '训练计时器';

  @override
  String timerSecondsRemaining(int seconds) {
    return '剩余 $seconds 秒';
  }

  @override
  String get timerInProgress => '进行中';

  @override
  String get timerReady => '准备就绪';

  @override
  String get timerCompletedSets => '完成组数';

  @override
  String get timerReset => '重置计时器';

  @override
  String get timerPause => '暂停';

  @override
  String get timerStart => '开始';

  @override
  String get timerSkipSet => '跳过当前组';

  @override
  String timerSecondsLabel(int seconds) {
    return '$seconds秒';
  }

  @override
  String trainingNextExercise(String name) {
    return '下一个：$name';
  }

  @override
  String get trainingNextDone => '下一个：训练完成';

  @override
  String get trainingRestCountdown => '休息倒计时';

  @override
  String get trainingExercising => '运动中';

  @override
  String get trainingRestDuration => '休息时长';

  @override
  String get trainingCheckIn => '签到';

  @override
  String get trainingCheckedIn => '已签到';

  @override
  String trainingCheckInSuccess(int days) {
    return '签到成功 · 已连续 $days 天';
  }

  @override
  String trainingCheckInAlready(int days) {
    return '今天已签到 · 已连续 $days 天';
  }

  @override
  String trainingExerciseProgress(String name, int set) {
    return '$name · 第$set组 · 运动';
  }

  @override
  String trainingSetExercising(int set) {
    return '第 $set 组 · 运动中';
  }

  @override
  String trainingExerciseRest(String name, int set) {
    return '$name · 已完成$set组 · 休息中';
  }

  @override
  String trainingSetRest(int set) {
    return '第 $set 组 · 休息中';
  }

  @override
  String get trainingCompleted => '训练完成';

  @override
  String trainingSetPaused(int set) {
    return '第 $set 组 · 已暂停';
  }

  @override
  String trainingPlanReady(String name) {
    return '$name · 准备开始';
  }

  @override
  String get trainingReady => '准备开始';

  @override
  String trainingSetCount(int set) {
    return '$set 组';
  }

  @override
  String get trainingStartExercise => '开始运动';

  @override
  String get trainingRest => '休息';

  @override
  String get trainingContinue => '继续';

  @override
  String get trainingSkipRest => '跳过休息';

  @override
  String get trainingSave => '保存';

  @override
  String get trainingNoPlan => '还没有计划，请先创建计划';

  @override
  String get trainingNoPlanAction => '去创建';

  @override
  String get trainingPlanAction => '选计划';

  @override
  String get trainingSelectPlan => '选择训练计划';

  @override
  String get trainingCancelPlan => '取消计划';

  @override
  String get trainingSwitchPlanTitle => '结束当前训练？';

  @override
  String get trainingSwitchPlanBody => '正在训练中，开始新计划会结束并丢弃当前进度。';

  @override
  String get trainingSwitchPlanConfirm => '结束并开始新计划';

  @override
  String trainingTodayPlan(String name) {
    return '今日计划：$name';
  }

  @override
  String get aiPrefsHint => '想让 AI 更懂你？先完善训练偏好';

  @override
  String get aiPrefsHintAction => '去设置';

  @override
  String get aiPrefsPrefilled => '已从你的训练偏好预填';

  @override
  String get onboardingPage1Title => '组间休息，交给倒计时';

  @override
  String get onboardingPage1Body => '30/60/90/120 秒预设，到点通知提醒，专心举铁';

  @override
  String get onboardingPage2Title => '按计划训练，不乱练';

  @override
  String get onboardingPage2Body => 'AI 一分钟生成计划，或手动创建，跟着动作与组数走';

  @override
  String get onboardingPage3Title => '每组都算数';

  @override
  String get onboardingPage3Body => '记录次数与重量，历史与统计看见你的进步';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingCta => '去创建第一个计划';

  @override
  String trainingPlanSummary(int exerciseCount, int totalSets) {
    return '$exerciseCount动作 · $totalSets组';
  }

  @override
  String trainingSavedDetail(int sets, String duration) {
    return '训练已保存：$sets组，总时长 $duration';
  }

  @override
  String trainingSavedCompleted(int sets, String duration) {
    return '训练已保存：完成$sets组，总时长 $duration';
  }

  @override
  String get notifNextSet => '准备开始下一组！';

  @override
  String get notifRestDone => '休息结束！';

  @override
  String get soundDefault => '默认';

  @override
  String get soundBeep => '哔声';

  @override
  String get soundRing => '铃声';

  @override
  String get soundChime => '钟声';

  @override
  String get soundWhistle => '哨声';

  @override
  String get recReps => '次数';

  @override
  String get recSkip => '跳过';

  @override
  String get recSave => '保存';

  @override
  String get recWeightKg => '重量 (kg)';

  @override
  String get recAddedWeightKg => '附加重量 (kg)';

  @override
  String get recBodyweightOnly => '0 = 纯自重';

  @override
  String get recInvalidInput => '请输入有效的重量和次数';

  @override
  String get recRecordData => '记录训练数据';

  @override
  String get recScrollHint => '滚动选择次数，输入重量';

  @override
  String get recAdded => '附加';

  @override
  String get calPrevMonth => '上个月';

  @override
  String get calNextMonth => '下个月';

  @override
  String get oemSectionTitle => '厂商后台管理';

  @override
  String oemCardTitle(String name) {
    return '$name手机省电管理';
  }

  @override
  String oemExplanation(String name) {
    return '您的$name手机有独立的省电管理，标准电池优化白名单可能不够。请点击下方按钮，在打开的设置页面中允许本应用自启动/后台运行。';
  }

  @override
  String get oemFlowHint =>
      '提示：请先完成上方「允许后台活动」（标准白名单），再进行下方的厂商专属设置，两者配合才能确保后台计时正常。';

  @override
  String oemGoButton(String name) {
    return '前往$name设置';
  }

  @override
  String get oemDefaultInstruction => '请在系统设置中允许本应用自启动和后台运行';

  @override
  String unitMinutes(int m) {
    return '$m分钟';
  }

  @override
  String unitMinutesSeconds(int m, int s) {
    return '$m分$s秒';
  }

  @override
  String unitSeconds(int s) {
    return '$s秒';
  }

  @override
  String unitRepsRange(int min, int max) {
    return '$min-$max次';
  }

  @override
  String get levelBeginner => '入门';

  @override
  String get levelIntermediate => '进阶';

  @override
  String get levelExpert => '高级';

  @override
  String get equipmentBarbell => '杠铃';

  @override
  String get equipmentDumbbell => '哑铃';

  @override
  String get equipmentBodyweight => '自重';

  @override
  String get equipmentCable => '绳索';

  @override
  String get equipmentMachine => '器械';

  @override
  String get equipmentKettlebells => '壶铃';

  @override
  String get equipmentBands => '弹力带';

  @override
  String get equipmentMedicineBall => '药球';

  @override
  String get equipmentEzBarbell => '曲杆杠铃';

  @override
  String get equipmentSmithMachine => '史密斯机';

  @override
  String get errorGeneric => '操作失败，请重试';

  @override
  String get dataTransferShareText => 'Veloce数据备份';

  @override
  String get dataTransferWebUnsupported => 'Web 平台暂不支持文件导入';

  @override
  String get dataTransferInvalidFormat => '无效的备份文件格式';

  @override
  String aiPromptOutputInstructions(
    int frequency,
    String goal,
    String experience,
    String equipment,
  ) {
    return '请按以下两部分输出你的回复：\n\n**第一部分：计划设计说明**\n\n详细说明你为什么这样设计这个训练计划，包括：\n- 分化方式的选择理由（如推/拉/腿、上下肢、全身等，结合我的训练频率 $frequency 天/周）\n- 每个训练日的动作选择逻辑（为什么选这些动作，复合/孤立的搭配原则）\n- 容量分配依据（每个肌群每周的训练组数，如何匹配我的目标 $goal）\n- 与我的经验水平 $experience 和器材条件 $equipment 的适配考虑\n\n**第二部分：训练计划 JSON**\n\n在分析之后，用 ```json 代码块提供结构化训练计划：';
  }

  @override
  String aiPromptClosing(int frequency) {
    return '请根据以上信息（训练频率 $frequency 天/周），先解释你的设计思路，然后生成训练计划。';
  }

  @override
  String dialogSetTitle(int set) {
    return '第$set组';
  }

  @override
  String dialogSetTitleWithName(int set, String name) {
    return '第$set组 - $name';
  }

  @override
  String repsWithValue(int reps) {
    return '$reps 次';
  }

  @override
  String bodyweightReference(String bw, String pct, String result) {
    return '体重 ${bw}kg × $pct% = ${result}kg';
  }

  @override
  String trainingSaveFailed(String error) {
    return '保存失败: $error';
  }

  @override
  String get trainingSaveFailedDb => '数据库错误，请重启应用后重试';

  @override
  String get trainingSaveFailedStorage => '存储空间不足，请清理后重试';

  @override
  String get trainingSaveFailedGeneric => '保存失败，请重试';

  @override
  String get calDayHasPlan => '有训练计划';

  @override
  String get calDayToday => '今天';

  @override
  String get calDaySelected => '已选中';

  @override
  String calDaySemantics(
    String date,
    String plan,
    String today,
    String selected,
  ) {
    return '$date，$plan$today$selected';
  }

  @override
  String get widgetSearchExercise => '搜索动作';

  @override
  String get widgetClearSearch => '清除搜索';

  @override
  String get widgetAll => '全部';

  @override
  String get widgetNoExerciseFound => '没有找到动作';

  @override
  String widgetSelectedCount(int count) {
    return '已选 $count 个动作';
  }

  @override
  String get widgetClearAll => '清空';

  @override
  String widgetSetsSuffix(int n) {
    return '$n组';
  }

  @override
  String widgetPlanExercisesCount(int n) {
    return '$n 个动作';
  }

  @override
  String widgetPlanSetsCount(int n) {
    return '$n 组';
  }

  @override
  String widgetPlanDuration(int n) {
    return '~$n 分钟';
  }

  @override
  String widgetPlanSummaryShort(int exerciseCount, int totalSets) {
    return '$exerciseCount动作 · $totalSets组';
  }

  @override
  String widgetCurrentExercise(String name, int set, int total) {
    return '当前：$name 第$set/$total组';
  }

  @override
  String widgetExerciseProgressHeader(String plan, String exercise, int set) {
    return '$plan · $exercise 第$set组';
  }

  @override
  String widgetNoDetail(String name) {
    return '$name (无详情)';
  }

  @override
  String get widgetSwitchNextExercise => '切换下一动作';

  @override
  String get widgetEmptyPlanTitle => '还没有计划';

  @override
  String get widgetEmptyPlanSubtitle => '点击创建你的第一个训练计划';

  @override
  String widgetProgressSummary(String name, int current, int total) {
    return '$name · $current/$total组';
  }

  @override
  String widgetProgressSummaryReps(
    String name,
    int current,
    int total,
    int reps,
  ) {
    return '$name · $current/$total组 · $reps次/组';
  }

  @override
  String get widgetSelectMuscleTitle => '选择训练部位';

  @override
  String get widgetNoDailyData => '暂无每日训练量数据';

  @override
  String get widgetTrainingComplete => '训练完成';

  @override
  String get widgetImageLoadFailed => '图片加载失败';

  @override
  String get widgetTapToClose => '点击任意位置关闭';

  @override
  String get widgetClose => '关闭';

  @override
  String get widgetSetRestDuration => '设置休息时长';

  @override
  String get widgetRestMinDuration => '休息时长至少需要10秒';

  @override
  String get widgetMinuteSuffix => '分';

  @override
  String get widgetSecondSuffix => '秒';

  @override
  String get widgetCancel => '取消';

  @override
  String get widgetConfirm => '确定';

  @override
  String widgetSelectedDuration(String duration) {
    return '已选择: $duration';
  }

  @override
  String get widgetConfirmButton => '确认';

  @override
  String get widgetSearchExerciseHint => '搜索动作...';

  @override
  String get widgetInvolvedMuscles => '涉及部位';

  @override
  String get widgetRemoveFromPlan => '从计划中移除';

  @override
  String get widgetAddToPlan => '添加到计划';

  @override
  String widgetImageStepIndicator(int current, int total) {
    return '第 $current 步 / 共 $total 步';
  }

  @override
  String get widgetExerciseInstructions => '动作指导';

  @override
  String get widgetRecommendedConfig => '推荐配置';

  @override
  String get widgetRecommendedSets => '推荐组数';

  @override
  String widgetRecommendedSetsValue(int n) {
    return '$n 组';
  }

  @override
  String get widgetRepsRangeLabel => '次数范围';

  @override
  String get widgetRestLabel => '组间休息';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsAppearanceSection => '外观';

  @override
  String get settingsDarkMode => '深色模式';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsSelectTheme => '选择主题';

  @override
  String get settingsNotificationSection => '提醒与通知';

  @override
  String get settingsEnableSound => '启用声音';

  @override
  String get settingsNotificationRingtone => '通知铃声';

  @override
  String get settingsEnableVibration => '启用振动';

  @override
  String get settingsDetailedRecording => '详细记录模式';

  @override
  String get settingsDetailedRecordingDesc => '保存计划训练时，弹窗批量核对每组的次数与重量';

  @override
  String get settingsSelectRingtone => '选择铃声';

  @override
  String get settingsClose => '关闭';

  @override
  String get settingsCancel => '取消';

  @override
  String get settingsClear => '清除';

  @override
  String get settingsCustomMessageDefault => '准备开始下一组！';

  @override
  String get settingsCustomMessageSection => '自定义提醒消息';

  @override
  String get settingsCustomMessageHint => '输入提醒消息';

  @override
  String get settingsBackgroundSection => '后台运行';

  @override
  String get settingsAllowBackground => '允许后台活动';

  @override
  String get settingsBackgroundAllowed => '已允许，计时器可在后台正常运行';

  @override
  String get settingsBackgroundNotAllowed => '未允许，后台计时器可能被系统暂停';

  @override
  String get settingsBackgroundHint =>
      '点击上方选项，在弹出的系统对话框中选择\"允许\"，以确保计时器在后台正常运行';

  @override
  String get settingsDataSection => '数据与后台';

  @override
  String get settingsExportData => '导出数据';

  @override
  String get settingsExportSubtitle => '导出全部训练记录、计划等数据为文件';

  @override
  String get settingsImportData => '导入数据';

  @override
  String get settingsImportSubtitle => '从备份文件恢复全部数据（会覆盖现有数据）';

  @override
  String get settingsClearHistory => '清除所有历史记录';

  @override
  String get settingsClearHistoryConfirmTitle => '确认清除';

  @override
  String get settingsClearHistoryConfirmBody => '确定要清除所有历史记录吗？此操作不可撤销。';

  @override
  String get settingsHistoryCleared => '历史记录已清除';

  @override
  String get settingsExport => '导出';

  @override
  String get settingsExportConfirmBody =>
      '将导出全部训练记录、计划、练习等数据。\n\n文件会保存到手机 Downloads 目录，同时弹出分享面板。';

  @override
  String settingsExportFailed(String error) {
    return '导出失败: $error';
  }

  @override
  String get settingsImportConfirmTitle => '确认导入';

  @override
  String settingsImportConfirmBody(String source) {
    return '⚠️ 导入将覆盖现有全部数据！\n\n将恢复来自：\n$source';
  }

  @override
  String get settingsConfirmImport => '确认导入';

  @override
  String settingsImportSuccess(int count) {
    return '导入成功，共恢复 $count 条记录';
  }

  @override
  String settingsImportFailed(String error) {
    return '导入失败: $error';
  }

  @override
  String get settingsFoundLocalBackups => '发现本地备份';

  @override
  String get settingsSelectManually => '手动选择文件';

  @override
  String get settingsSelectManuallySubtitle => '从其他位置选择 JSON 备份文件';

  @override
  String get settingsAiPreferencesSection => 'AI 训练偏好';

  @override
  String get settingsTrainingPreferences => '训练偏好';

  @override
  String get settingsTrainingPreferencesSubtitle => '设置训练目标、经验水平等，AI功能将自动读取';

  @override
  String get settingsAboutSection => '关于';

  @override
  String get settingsPrivacyPolicy => '隐私政策';

  @override
  String get settingsPrivacyPolicySubtitle => '查看本应用的隐私政策';

  @override
  String get settingsVersion => '版本';

  @override
  String get settingsBackupPrefix => '备份';

  @override
  String get settingsVersionLoading => '加载中…';

  @override
  String get settingsDeveloper => '开发者';

  @override
  String get settingsDeveloperName => 'Leo';

  @override
  String get settingsContactEmail => '联系邮箱';

  @override
  String get settingsEmailCopied => '邮箱已复制';

  @override
  String get settingsGitHub => 'GitHub';

  @override
  String get settingsGitHubName =>
      'yhe39658-sudo\nhttps://github.com/yhe39658-sudo/veloce';

  @override
  String get settingsGitHubCopied => 'GitHub 链接已复制';

  @override
  String get settingsBasedOn =>
      '基于 Kaiji-Z/workout-timer 二次开发（MIT 许可）\n原仓库：https://github.com/Kaiji-Z/workout-timer';

  @override
  String get settingsOpenSourceCredit => '开源致谢';

  @override
  String get settingsPrivacyHeadline =>
      'Veloce 不收集、不上传你的个人信息。你的健康资料、饮食记录、训练数据和 GPS 轨迹只保存在这台设备上。';

  @override
  String get settingsPrivacyDataStorage => '数据存储';

  @override
  String get settingsPrivacyDataStorageBody =>
      '你的训练记录、训练计划、日历安排、个人健康资料（年龄、身高、体重、伤病情况）、饮食记录、每日签到、跑步 GPS 轨迹以及应用设置都只保存在本机（SQLite 数据库与本地偏好存储），不上传到任何服务器，也不需要注册账号。清除应用数据或卸载应用将彻底删除这些本地数据。';

  @override
  String get settingsPrivacyPermissions => '设备权限';

  @override
  String get settingsPrivacyPermNotifications =>
      '• 通知（POST_NOTIFICATIONS）：用于休息结束提醒与空闲提醒；仅在点击「开始运动」时申请，拒绝不影响基础计时';

  @override
  String get settingsPrivacyPermExactAlarm =>
      '• 精确闹钟（SCHEDULE_EXACT_ALARM）：用于让健身提醒尽量准点触发；可在系统设置中授权，拒绝时提醒会以不精确时间送达';

  @override
  String get settingsPrivacyPermVibration => '• 振动（VIBRATE）：用于休息结束时的振动提醒';

  @override
  String get settingsPrivacyPermForegroundService =>
      '• 前台服务（FOREGROUND_SERVICE / FOREGROUND_SERVICE_SPECIAL_USE）：用于锁屏或后台运行时保持精确计时';

  @override
  String get settingsPrivacyPermNetwork =>
      '• 网络（INTERNET）：仅用于按需加载开源健身动作示例图（CC0）和 OpenStreetMap 开源地图瓦片，核心训练功能可离线使用';

  @override
  String get settingsPrivacyPermBoot =>
      '• 开机启动（RECEIVE_BOOT_COMPLETED）：用于设备重启后恢复计时通知渠道，不用于后台静默拉活';

  @override
  String get settingsPrivacyPermBatteryExempt =>
      '• 电池优化豁免（REQUEST_IGNORE_BATTERY_OPTIMIZATIONS）：由您在设置页主动开启，防止系统省电策略中断计时器';

  @override
  String get settingsPrivacyThirdParty => '第三方服务';

  @override
  String get settingsPrivacyThirdPartyBody =>
      '本应用不集成任何第三方数据分析、广告、推送或统计追踪 SDK。显示地图时会向 OpenStreetMap 瓦片服务器请求当前地图图块（不会发送你的健康资料、饮食记录或 GPS 轨迹）；加载动作示例图会请求托管于 Gitee 的开源图片。其余开源组件均在本地运行。';

  @override
  String get settingsPrivacyFullPolicy =>
      '完整隐私政策与开源仓库：\nhttps://github.com/yhe39658-sudo/veloce';

  @override
  String get settingsPrivacyLinkCopied => '隐私政策链接已复制';

  @override
  String get settingsCopyLink => '复制链接';

  @override
  String get privacyPolicyEffectiveDate => '生效日期：2026年12月20日 · 版本：v1.3';

  @override
  String get privacyPolicyDataCollection => '数据收集';

  @override
  String get privacyPolicyDataCollectionBody =>
      'Veloce 不收集、不上传你的个人信息，也无需注册账号。年龄、身高、体重、伤病备注等健康资料，以及饮食记录、训练记录、每日签到和跑步 GPS 轨迹，均由你在应用内填写或由设备生成，只保存在本机；我们不会把它们发送到任何服务器，也不用于广告或行为追踪。';

  @override
  String get privacyPolicyChildren => '儿童隐私';

  @override
  String get privacyPolicyChildrenBody =>
      'Veloce 适合所有年龄段使用。我们不收集、不上传任何用户（包括儿童与未成年人）的个人信息；健康资料、饮食记录与训练数据同样只保存在本机。';

  @override
  String get privacyPolicyExport => '数据导出';

  @override
  String get privacyPolicyExportBody =>
      '你可以随时通过「设置 → 导出数据」导出本机的训练、饮食、跑步等数据（JSON 格式），也可在历史记录页导出 Markdown 格式训练记录，对数据拥有完全控制权。';

  @override
  String get privacyPolicyRights => '您的权利';

  @override
  String get privacyPolicyRightsBody =>
      '您可随时在应用内查阅、编辑、导出或删除全部本地训练数据，卸载应用即可彻底清除（无账号系统，无需注销）。您也可随时在「设置 → 隐私政策」页面底部撤回同意，撤回不会删除已保存的本地数据。如通过联系邮箱提出咨询或投诉，我们将在 15 个工作日内核查回复。';

  @override
  String get privacyPolicyChanges => '隐私政策的变更';

  @override
  String get privacyPolicyChangesBody =>
      '如本政策发生变更，我们将在应用内和线上页面同步更新并标注更新日期；若涉及权限或数据处理规则的重大变更，将在启动时重新征得您的明确同意。';

  @override
  String get privacyPolicyDeveloper => '开发者与联系方式';

  @override
  String get privacyPolicyDeveloperBody =>
      '开发者：Leo\n联系邮箱：yhe39658@gmail.com\n开源仓库：https://github.com/yhe39658-sudo/veloce\n基于 Kaiji-Z/workout-timer 二次开发（MIT 许可），原仓库：https://github.com/Kaiji-Z/workout-timer';

  @override
  String get privacyConsentTitle => '隐私政策提示';

  @override
  String get privacyConsentIntro => '欢迎使用 Veloce。使用前请先阅读以下要点：';

  @override
  String get privacyConsentBulletOffline =>
      '• 训练记录、健康资料（年龄/身高/体重/伤病）、饮食记录和 GPS 跑步轨迹都只保存在你的设备本机，不上传，也不收集到任何服务器。';

  @override
  String get privacyConsentBulletNoSdk => '• 不集成任何第三方统计、广告或追踪 SDK。';

  @override
  String get privacyConsentBulletPermissions =>
      '• 通知、定位与后台保活权限仅在需要时由你触发申请（如开始跑步/设置提醒），拒绝不影响基础计时与本地数据。';

  @override
  String get privacyConsentReadSentence =>
      '请仔细阅读完整版《隐私政策》，点击「同意」即表示您已阅读并同意全部条款。';

  @override
  String get privacyConsentReadButton => '查看隐私政策全文';

  @override
  String get privacyConsentAgree => '同意';

  @override
  String get privacyConsentDecline => '不同意';

  @override
  String get privacyPolicyWithdraw => '撤回同意';

  @override
  String get privacyPolicyWithdrawTitle => '撤回隐私政策同意';

  @override
  String get privacyPolicyWithdrawBody =>
      '撤回后将重新弹出隐私政策确认窗口，再次同意前无法继续使用本应用。您已保存在本地的训练数据不会被删除。';

  @override
  String get privacyPolicyWithdrawConfirm => '确认撤回';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get brandHuawei => '华为';

  @override
  String get brandHonor => '荣耀';

  @override
  String get brandXiaomi => '小米';

  @override
  String get brandOppo => 'OPPO';

  @override
  String get brandVivo => 'vivo';

  @override
  String get brandMeizu => '魅族';

  @override
  String get brandSamsung => '三星';

  @override
  String get brandOneplus => '一加';

  @override
  String get oemInstructionHuawei => '在「应用启动管理」中找到Veloce，关闭「自动管理」，手动开启全部三个开关';

  @override
  String get oemInstructionHonor => '在「应用启动管理」中找到Veloce，关闭「自动管理」，手动开启全部三个开关';

  @override
  String get oemInstructionXiaomi =>
      '在「自启动管理」中找到Veloce，开启自启动开关。然后在「省电策略」中选择「无限制」';

  @override
  String get oemInstructionOppo => '在「自启动管理」中找到Veloce，允许自启动';

  @override
  String get oemInstructionVivo => '在「后台高耗电」或「自启动」中找到Veloce，允许后台运行';

  @override
  String get oemInstructionMeizu => '在「智能休眠」或「后台管理」中找到Veloce，允许后台运行';

  @override
  String get oemInstructionSamsung => '在「电池」设置中找到Veloce，选择「不受限制」';

  @override
  String get oemInstructionOneplus => '在「电池优化」高级设置中找到Veloce，选择「不优化」';

  @override
  String get prefTitle => '训练偏好';

  @override
  String get prefCloseTooltip => '关闭';

  @override
  String get prefSaveFailed => '偏好保存失败，请重试';

  @override
  String get prefBodyWeightSection => '体重';

  @override
  String get prefBodyWeightHint => '用于计算徒手动作的训练容量（如引体向上、俯卧撑等）';

  @override
  String get prefBodyWeightPlaceholder => '例如 70';

  @override
  String get prefGoalSection => '训练目标';

  @override
  String get prefGoalMuscleBuilding => '增肌';

  @override
  String get prefGoalFatLoss => '减脂';

  @override
  String get prefGoalStrength => '力量';

  @override
  String get prefGoalEndurance => '耐力';

  @override
  String get prefExperienceSection => '经验水平';

  @override
  String get prefExperienceBeginner => '初学者';

  @override
  String get prefExperienceIntermediate => '中级';

  @override
  String get prefExperienceAdvanced => '高级';

  @override
  String get prefEquipmentSection => '可用设备';

  @override
  String get prefEquipmentGym => '健身房';

  @override
  String get prefEquipmentHomeDumbbell => '家用哑铃';

  @override
  String get prefEquipmentBodyweight => '徒手';

  @override
  String get prefFrequencySection => '每周频率';

  @override
  String prefFrequencyDays(int count) {
    return '$count天';
  }

  @override
  String get prefFocusAreaSection => '重点部位';

  @override
  String get prefFocusAreaChest => '胸部';

  @override
  String get prefFocusAreaBack => '背部';

  @override
  String get prefFocusAreaShoulders => '肩部';

  @override
  String get prefFocusAreaArms => '手臂';

  @override
  String get prefFocusAreaLegs => '腿部';

  @override
  String get prefFocusAreaCore => '核心';

  @override
  String get historyTitle => '历史记录';

  @override
  String get historyLoadFailed => '加载失败';

  @override
  String get historyEmpty => '暂无记录';

  @override
  String get historyEmptyHint => '完成一次训练后查看结果';

  @override
  String get historyClearConfirmTitle => '清除历史';

  @override
  String get historyClearConfirmBody => '确定要清除所有历史记录吗？';

  @override
  String get historyPlanMode => '计划模式';

  @override
  String get historyFreeWorkout => '自由训练';

  @override
  String get historyCompletedSets => '已完成组数';

  @override
  String historySetsSuffix(int count) {
    return '$count组';
  }

  @override
  String historyExercisesSuffix(int count) {
    return '$count动作';
  }

  @override
  String get recDetailTitle => '训练详情';

  @override
  String get recDetailBackTooltip => '返回';

  @override
  String get recDetailExercisesSection => '动作详情';

  @override
  String get recDetailStatTotalSets => '总组数';

  @override
  String get recDetailStatExerciseCount => '动作数';

  @override
  String get recDetailStatMuscles => '训练部位';

  @override
  String get recDetailNone => '无';

  @override
  String get recDetailAddSet => '添加组';

  @override
  String get recDetailTotalVolume => '总容量';

  @override
  String get recDetailAddDataPrompt => '点击添加训练数据';

  @override
  String get recDetailSaved => '已保存';

  @override
  String recDetailSaveFailed(String error) {
    return '保存失败: $error';
  }

  @override
  String get recDetailUnsavedTitle => '保存更改？';

  @override
  String get recDetailUnsavedBody => '你有未保存的更改，是否保存？';

  @override
  String get recDetailDontSave => '不保存';

  @override
  String get recDetailUnknownExercise => '未知动作';

  @override
  String get recDetailUnspecifiedMuscle => '未指定';

  @override
  String get recDetailDeleteButton => '删除此记录';

  @override
  String get recDetailDeleteTitle => '删除记录';

  @override
  String get recDetailDeleteBody => '确定要删除这条训练记录吗？此操作无法撤销。';

  @override
  String get recDetailDeleted => '已删除';

  @override
  String recDetailDeleteFailed(String error) {
    return '删除失败: $error';
  }

  @override
  String get recDetailDeleteAction => '删除';

  @override
  String get planTitle => '训练计划';

  @override
  String get planAiButton => 'AI训练计划';

  @override
  String get planTodayPlans => '今日计划';

  @override
  String plansForDate(String date) {
    return '$date 的计划';
  }

  @override
  String get planAddButton => '+ 添加';

  @override
  String get planRemoveTitle => '移除计划';

  @override
  String planRemoveFromDateConfirm(int month, int day, String name) {
    return '确定要从 $month月$day日 移除「$name」吗？';
  }

  @override
  String get planRemoveAction => '移除';

  @override
  String planRemovedToast(int month, int day, String name) {
    return '已从$month月$day日移除「$name」';
  }

  @override
  String get planLibraryButton => '📚 我的计划库';

  @override
  String get planEmptyAddToday => '添加今日计划';

  @override
  String get planEmptyLibraryTitle => '还没有任何计划';

  @override
  String get planEmptyLibraryBody => '用 AI 一分钟生成，或自己动手创建';

  @override
  String planSelectToAddTitle(int month, int day) {
    return '选择计划添加到 $month月$day日';
  }

  @override
  String get planCreateNew => '创建新计划';

  @override
  String get planLibraryTitle => '我的计划库';

  @override
  String get planEdit => '编辑';

  @override
  String get planDelete => '删除';

  @override
  String planAddedToDateToast(int month, int day, String name) {
    return '已将「$name」添加到 $month月$day日';
  }

  @override
  String planAddFailed(String error) {
    return '添加失败: $error';
  }

  @override
  String get planDeleteTitle => '删除计划';

  @override
  String planDeleteConfirm(String name) {
    return '确定要删除「$name」吗？此操作无法撤销。';
  }

  @override
  String planDeletedToast(String name) {
    return '已删除「$name」';
  }

  @override
  String planDeleteFailed(String error) {
    return '删除失败: $error';
  }

  @override
  String planDetailTargetMuscles(String muscles) {
    return '目标部位：$muscles';
  }

  @override
  String get planDetailExerciseCountUnit => '个动作';

  @override
  String get planDetailSetsUnit => '组';

  @override
  String get planDetailMinutesUnit => '分钟';

  @override
  String get planDetailExerciseList => '动作列表';

  @override
  String get planDetailNoDetailsSuffix => '(无详情)';

  @override
  String planDetailEffectiveSets(int count) {
    return '$count组';
  }

  @override
  String planDetailSetsReps(int sets, int reps) {
    return '$sets组 × $reps次';
  }

  @override
  String planDetailWeeklyRepeat(String weekday) {
    return '每周$weekday循环';
  }

  @override
  String get planDetailAddToCalendar => '添加到日历';

  @override
  String get planDetailStartTraining => '开始训练';

  @override
  String get exSelectTitle => '选择训练动作';

  @override
  String get exFavoritesChip => '收藏';

  @override
  String get exSelectHint => '点击动作卡片选择';

  @override
  String get equipmentAll => '全部';

  @override
  String get aiCloseTooltip => '关闭';

  @override
  String get aiTitle => 'AI 计划生成器';

  @override
  String get aiPreviousStep => '上一步';

  @override
  String get aiStepImportAnalysis => '导入分析';

  @override
  String get aiStepPreviewImport => '预览导入';

  @override
  String get aiStepProfile => '个人资料';

  @override
  String get aiStepGeneratePrompt => '生成提示词';

  @override
  String get aiStepPasteJson => '粘贴计划';

  @override
  String get aiStepStartWeek => '起始周';

  @override
  String get aiTabNewPlan => '新建计划';

  @override
  String get aiTabImportAnalysis => '导入分析';

  @override
  String get aiNewPlanHeading => '个人训练资料';

  @override
  String get aiNewPlanSubheading => '请回答以下问题，帮助AI生成最适合您的训练计划';

  @override
  String get aiQuestionFrequency => '每周训练频率';

  @override
  String get aiQuestionDuration => '训练时长';

  @override
  String get aiQuestionEquipment => '设备可用性';

  @override
  String aiDurationMinutes(int count) {
    return '$count分钟';
  }

  @override
  String get aiImportHeading => '导入AI分析计划';

  @override
  String get aiImportSubheading => '把 AI 返回的计划文字或 JSON 粘贴到下方，预览后直接导入';

  @override
  String get aiJsonLabel => '训练计划内容（文字或 JSON）';

  @override
  String get aiJsonHelper => '可直接粘贴按天写的文字计划，也支持 JSON；本来就是 JSON 会直接识别';

  @override
  String get aiParsing => '解析中...';

  @override
  String get aiParseJson => '解析并预览';

  @override
  String get aiErrorEmptyJson => '请先粘贴训练计划文字或 JSON';

  @override
  String get aiErrorInvalidJson =>
      '未能识别训练计划。可以粘贴 JSON，或按天写清动作、组数和次数（如：周一：卧推 4组×10次）。';

  @override
  String aiErrorParseFailed(String error) {
    return '计划解析失败: $error';
  }

  @override
  String get aiGeneratePromptHeading => '生成AI提示词';

  @override
  String get aiGeneratePromptSubheading => '设置开始日期并生成提示词，复制到AI应用获取训练计划';

  @override
  String get aiStartDateLabel => '开始日期';

  @override
  String aiDateDisplay(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get aiGeneratePromptButton => '生成提示词';

  @override
  String get aiGeneratedPromptLabel => '生成的提示词';

  @override
  String get aiCopyToClipboard => '复制到剪贴板';

  @override
  String get aiCopyHint => '将此提示词复制到豆包/千问等AI应用，获取JSON后返回粘贴';

  @override
  String get aiCopiedToast => '已复制到剪贴板';

  @override
  String get aiPasteJsonHeading => '粘贴训练计划（文字或 JSON）';

  @override
  String get aiPasteJsonSubheading => '直接粘贴文字计划，或 AI 返回的 JSON';

  @override
  String get aiPreviewEmpty => '请先解析JSON以预览训练计划';

  @override
  String get aiStartWeekHeading => '选择起始周';

  @override
  String get aiStartWeekSubheading => '计划将从你选的这周的周一开始，按 dayOfWeek 排程。';

  @override
  String get aiStartWeekThisWeek => '本周';

  @override
  String get aiStartWeekThisWeekDesc => '从本周一开始（若今天不是周一，今天之前的动作会排到过去日期）';

  @override
  String get aiStartWeekNextWeek => '下周';

  @override
  String get aiStartWeekNextWeekDesc => '从下周一开始';

  @override
  String get aiPreviewHeading => '预览训练计划';

  @override
  String aiPlanNameLabel(String name) {
    return '计划名称: $name';
  }

  @override
  String get aiImporting => '导入中...';

  @override
  String get aiConfirmImport => '确认导入';

  @override
  String aiMatchSummary(int matched, int candidates, int unmatched) {
    return '匹配：$matched个 ✅ | 待选：$candidates个 ⚠️ | 未匹配：$unmatched个';
  }

  @override
  String get aiDayNameMon => '周一';

  @override
  String get aiDayNameTue => '周二';

  @override
  String get aiDayNameWed => '周三';

  @override
  String get aiDayNameThu => '周四';

  @override
  String get aiDayNameFri => '周五';

  @override
  String get aiDayNameSat => '周六';

  @override
  String get aiDayNameSun => '周日';

  @override
  String aiDayTitle(int n, String name) {
    return '第$n天 - $name';
  }

  @override
  String get aiRestDay => '休息日';

  @override
  String aiExerciseCountSuffix(int count) {
    return '$count个动作';
  }

  @override
  String aiTargetMusclesLabel(String muscles) {
    return '目标肌群: $muscles';
  }

  @override
  String aiCandidatesBadge(int count) {
    return '$count个候选';
  }

  @override
  String aiOriginalLabel(String name) {
    return '原: $name';
  }

  @override
  String get aiDecreaseSets => '减少';

  @override
  String get aiIncreaseSets => '增加';

  @override
  String get aiSetsUnit => '组';

  @override
  String get aiSelectMatchTitle => '选择匹配的动作';

  @override
  String aiSelectMatchSubtitle(String name, int count) {
    return 'AI生成的\"$name\"有$count个候选';
  }

  @override
  String get aiKeepUnmatched => '保持为\"无详情\"';

  @override
  String get aiImportConfirmTitle => '确认导入';

  @override
  String get aiImportConfirmBody => '确定要导入这个训练计划吗？计划将被添加到日历中。';

  @override
  String get aiImportSuccessToast => '训练计划导入成功！';

  @override
  String aiImportFailedToast(String error) {
    return '导入失败: $error';
  }

  @override
  String get aiNextPreviewImport => '下一步：预览导入';

  @override
  String get aiNextStartWeek => '下一步：起始周';

  @override
  String get aiComplete => '完成';

  @override
  String get aiNextGeneratePrompt => '下一步：生成提示词';

  @override
  String get aiNextPasteJson => '下一步：粘贴计划';

  @override
  String get pfCloseTooltip => '关闭';

  @override
  String get pfCreateTitle => '创建计划';

  @override
  String get pfEditTitle => '编辑计划';

  @override
  String get pfStepSelectMuscle => '选择部位';

  @override
  String get pfStepSelectExercise => '选择动作';

  @override
  String get pfStepConfirm => '确认计划';

  @override
  String get pfSelectMuscleHeading => '选择训练部位';

  @override
  String get pfSelectMuscleSubheading => '选择计划要覆盖的肌肉部位（可多选）';

  @override
  String get pfQuickSelect => '快速选择';

  @override
  String get pfQuickUpper => '上肢';

  @override
  String get pfQuickLower => '下肢';

  @override
  String get pfQuickFull => '全身';

  @override
  String pfQuickRemovedToast(String muscles) {
    return '已移除：$muscles';
  }

  @override
  String pfQuickAddedToast(String muscles) {
    return '已添加：$muscles';
  }

  @override
  String get pfSelectExerciseHeading => '选择训练动作';

  @override
  String pfSelectedMusclesLine(String muscles) {
    return '已选部位：$muscles';
  }

  @override
  String get pfNotSelected => '未选择';

  @override
  String get pfSelectedExercisesHeading => '已选动作';

  @override
  String get pfClearSelectedTitle => '清空已选动作？';

  @override
  String get pfClearSelectedBody => '确定要清空所有已选动作吗？此操作无法撤销。';

  @override
  String get pfNoDetailsSuffix => '(无详情)';

  @override
  String pfSetsSuffix(int count) {
    return '($count组)';
  }

  @override
  String get pfContinueAdding => '继续添加动作';

  @override
  String pfSelectedCountLine(int count) {
    return '已选 $count 个动作';
  }

  @override
  String get pfConfirmHeading => '确认计划';

  @override
  String get pfPlanNameLabel => '计划名称';

  @override
  String get pfPlanNameHint => '例如：上肢训练日';

  @override
  String get pfSummaryHeading => '计划摘要';

  @override
  String get pfSummaryMuscles => '训练部位';

  @override
  String get pfSummaryExerciseCount => '动作数量';

  @override
  String pfExerciseCountValue(int count) {
    return '$count 个';
  }

  @override
  String get pfSummaryTotalSets => '总组数';

  @override
  String pfTotalSetsValue(int count) {
    return '$count 组';
  }

  @override
  String get pfSummaryDuration => '预估时长';

  @override
  String pfDurationValue(int count) {
    return '~$count 分钟';
  }

  @override
  String get pfDurationFootnote => '※ 预估时长 = 总组数 × 2.5分钟（含休息）';

  @override
  String get pfDefaultRestLabel => '计划默认休息';

  @override
  String get pfDefaultRestHint => '未单独设置的动作沿用此值';

  @override
  String get pfDefaultRestPickerTitle => '计划默认休息时长';

  @override
  String get pfExerciseRestPickerTitle => '设置动作休息时长';

  @override
  String pfRestFollowDefaultValue(String duration) {
    return '默认休息 $duration';
  }

  @override
  String pfRestCustomValue(String duration) {
    return '自定义休息 $duration';
  }

  @override
  String get pfResetExerciseRest => '恢复默认休息';

  @override
  String get pfAdjustSetsHeading => '调整组数（可拖拽排序）';

  @override
  String get pfDecreaseSets => '减少组数';

  @override
  String get pfIncreaseSets => '增加组数';

  @override
  String get pfTargetRepsLabel => '每组次数';

  @override
  String get pfDecreaseReps => '减少次数';

  @override
  String get pfIncreaseReps => '增加次数';

  @override
  String get pfDeleteExercise => '删除动作';

  @override
  String get pfNextSelectExercise => '下一步：选择动作';

  @override
  String get pfNextConfirm => '下一步：确认计划';

  @override
  String get pfSaveChanges => '保存修改';

  @override
  String get pfPreviousStep => '上一步';

  @override
  String get pfDefaultPlanName => '训练计划';

  @override
  String pfSaveFailed(String error) {
    return '保存失败: $error';
  }

  @override
  String get pfDiscardTitle => '放弃编辑？';

  @override
  String get pfDiscardBody => '您有未保存的更改，确定要退出吗？';

  @override
  String get pfKeepEditing => '继续编辑';

  @override
  String get pfDiscard => '放弃';

  @override
  String get anTitle => 'AI 训练分析';

  @override
  String get anInstructionsHeading => '使用说明';

  @override
  String get anInstruction1 => '1. 查看下方的训练数据报告';

  @override
  String get anInstruction2 => '2. 复制生成的提示词';

  @override
  String get anInstruction3 => '3. 粘贴给 ChatGPT / 豆包 / 千问 等 AI';

  @override
  String get anInstruction4 => '4. AI 会返回分析建议和 JSON 计划';

  @override
  String get anInstruction5 => '5. 前往「计划」页面 →「导入分析」导入计划';

  @override
  String get anReportHeading => '训练数据报告';

  @override
  String get anPromptHeading => '生成的提示词';

  @override
  String get anGeneratingPrompt => '正在生成提示词...';

  @override
  String get anCopiedToast => '提示词已复制到剪贴板';

  @override
  String get anCopiedLabel => '已复制';

  @override
  String get anCopyPrompt => '复制提示词';

  @override
  String get anCloseTooltip => '关闭';

  @override
  String get anBasicInfo => '基本信息';

  @override
  String anSessionsAndDays(int sessions, int days) {
    return '$sessions 次 / $days 天';
  }

  @override
  String get anSessionCount => '训练次数';

  @override
  String get anTotalVolume => '总训练量';

  @override
  String get anDensity => '训练密度';

  @override
  String anDensityValue(String value) {
    return '$value 组/分钟';
  }

  @override
  String get anAvgPerSession => '平均每次';

  @override
  String anAvgPerSessionValue(String volume, int minutes) {
    return '$volume kg / $minutes 分钟';
  }

  @override
  String get anMuscleDistribution => '肌肉容量分布';

  @override
  String get anEstimated1rm => '估算1RM (Mayhew公式)';

  @override
  String get an1rmProgression => '估算1RM进步趋势';

  @override
  String get anRecovery => '恢复状态';

  @override
  String get anNoMuscleData => '- 暂无肌肉训练数据';

  @override
  String get anNoTrendData => '- 暂无趋势数据';

  @override
  String get anNoSetsData => '- 暂无组数数据';

  @override
  String get anNo1rmData => '- 暂无1RM数据（需要每组重量和次数记录）';

  @override
  String get anNo1rmTrendData => '- 暂无1RM趋势数据';

  @override
  String get anNoProgressData => '- 本周期内各动作仅训练1次，无法计算进步趋势';

  @override
  String get anNoRecoveryData => '- 暂无恢复数据';

  @override
  String get anNoMuscleRecoveryData => '- 暂无肌肉恢复数据';

  @override
  String get anStatusSufficient => '✅ 充足';

  @override
  String get anStatusLow => '⚠️ 偏低';

  @override
  String get anStatusInsufficient => '🔴 不足';

  @override
  String get anMayhewNote => '  (基于 Mayhew 公式估算，±5-8kg 误差)';

  @override
  String get anRecoveryTrainable => '✅ 可训练';

  @override
  String anRecoveryRestMore(int days) {
    return '⚠️ 建议再休息$days天';
  }

  @override
  String get anRecoveryJustTrained => '🔴 今日刚训练';

  @override
  String get anGoalMuscleBuilding => '增肌';

  @override
  String get anGoalFatLoss => '减脂';

  @override
  String get anGoalStrength => '力量提升';

  @override
  String get anGoalEndurance => '耐力增强';

  @override
  String anDateRange(int startMonth, int startDay, int endMonth, int endDay) {
    return '$startMonth月$startDay日 - $endMonth月$endDay日';
  }

  @override
  String get anPromptOpening => '你是一位专业的健身教练。请根据我的训练数据报告，分析我的训练状态。';

  @override
  String get anPromptReportHeader => '## 训练数据报告';

  @override
  String get anPromptBasicInfoHeader => '### 基本信息';

  @override
  String anPromptPeriod(String period, String range) {
    return '- 分析周期: $period ($range)';
  }

  @override
  String anPromptSessions(int sessions, int days) {
    return '- 训练次数: $sessions 次 / $days 天';
  }

  @override
  String anPromptTotalVolume(String volume) {
    return '- 总训练量: $volume kg (组×次×重量)';
  }

  @override
  String anPromptDensity(String value) {
    return '- 训练密度: $value 组/分钟';
  }

  @override
  String get anPromptTrendHeader => '### 趋势变化（vs 上一个同长窗口）';

  @override
  String get anPromptMuscleDistHeader => '### 肌肉容量分布';

  @override
  String get anPromptSetsPerMuscleHeader => '### 每肌群组数';

  @override
  String get anPrompt1rmHeader => '### 估算1RM（本周期最佳，TOP 10）';

  @override
  String get anPrompt1rmProgressionHeader => '### 估算1RM进步趋势';

  @override
  String get anPromptRecoveryHeader => '### 恢复状态（截至今天，全局数据）';

  @override
  String get anPromptProfileHeader => '## 用户画像';

  @override
  String anPromptGoal(String goal) {
    return '- 训练目标: $goal';
  }

  @override
  String anPromptExperience(String experience) {
    return '- 经验水平: $experience';
  }

  @override
  String anPromptFrequency(int frequency) {
    return '- 每周频率: $frequency 天';
  }

  @override
  String anPromptEquipment(String equipment) {
    return '- 可用设备: $equipment';
  }

  @override
  String anPromptFocusAreas(String areas) {
    return '- 重点加强: $areas';
  }

  @override
  String get anPromptOutputHeader => '## 输出格式';

  @override
  String get anPromptOutputIntro => '请按以下两部分输出你的回复：';

  @override
  String get anPromptOutputPart1 => '**第一部分：计划设计说明**';

  @override
  String get anPromptOutputPart1Detail =>
      '根据我的训练数据报告，详细说明你为什么这样设计下个周期的训练计划，包括：';

  @override
  String anPromptOutputSplit(int days) {
    return '- 分化方式的选择理由（结合我每周 $days 天的训练频率）';
  }

  @override
  String get anPromptOutputComparison =>
      '- 与本周期数据的对比分析（哪些肌群训练不足需要加强，哪些已经过度需要恢复）';

  @override
  String get anPromptOutputSelection => '- 每个训练日的动作选择逻辑和容量分配依据';

  @override
  String get anPromptOutputOverload => '- 渐进超负荷的具体建议（重量、组数、频率的调整方向）';

  @override
  String get anPromptOutputPart2 => '**第二部分：训练计划 JSON**';

  @override
  String get anPromptOutputJson => '在分析之后，用 ```json 代码块提供结构化训练计划：';

  @override
  String get anPromptNamingHeader => '## 动作命名规范';

  @override
  String get anPromptNamingIntro => '使用标准英文动作名：';

  @override
  String get anPromptNamingClosing => '如果不确定确切名称，使用标准术语即可。';

  @override
  String get anPromptClosing => '请先解释你的设计思路和分析，然后生成训练计划。';

  @override
  String anPromptVolumeTrendWithChange(
    String volume,
    String sign,
    int change,
    String arrow,
  ) {
    return '  - 总训练量: $volume ($sign$change% $arrow)';
  }

  @override
  String anPromptVolumeTrendNew(String volume) {
    return '  - 总训练量: $volume (新周期)';
  }

  @override
  String anPromptFreqTrend(int days, int diff, String arrow) {
    return '  - 训练频率: $days 天 ($diff$arrow)';
  }

  @override
  String anPromptMuscleTrend(
    String muscle,
    String sign,
    int change,
    String arrow,
  ) {
    return '  - $muscle: $sign$change% $arrow';
  }

  @override
  String anPromptMuscleDistLine(
    int index,
    String muscle,
    String volume,
    String pct,
  ) {
    return '  $index. $muscle: $volume kg ($pct%)';
  }

  @override
  String anPromptSetsLine(String muscle, int sets, String status) {
    return '  - $muscle: $sets 组 $status';
  }

  @override
  String anPrompt1rmLine(String name, String e1rm, String weight, int reps) {
    return '  - $name: ~$e1rm kg (基于 ${weight}kg×$reps)';
  }

  @override
  String anPrompt1rmProgressLine(
    String name,
    String from,
    String to,
    String sign,
    String change,
    String arrow,
    String weeks,
  ) {
    return '  - $name: $from → $to kg ($sign$change% $arrow$weeks)';
  }

  @override
  String anPrompt1rmWeeksSuffix(String weeks) {
    return ' / $weeks周';
  }

  @override
  String anPromptRecoveryLine(String muscle, int days, String status) {
    return '  - $muscle: 已休息$days天 $status';
  }

  @override
  String get statsAiAnalysis => 'AI 分析';

  @override
  String get statsWeekView => '周视图';

  @override
  String get statsMonthView => '月视图';

  @override
  String get statsOverview => '概览';

  @override
  String statsOverviewMonth(int month) {
    return '概览 ($month月)';
  }

  @override
  String get statsDailyDurationTitle => '每日训练时长';

  @override
  String get statsVolumeTrendTitle => '训练量趋势';

  @override
  String get statsProgressTracking => '进步追踪';

  @override
  String get statsBodyAnalysis => '身体分析';

  @override
  String get statsSessionCount => '训练次数';

  @override
  String get statsSessionCountUnit => '次';

  @override
  String get statsWorkoutDays => '训练天数';

  @override
  String get statsDaysUnit => '天';

  @override
  String get statsAvgPerWeek => '周均训练';

  @override
  String get statsTotalVolume => '总训练量';

  @override
  String get statsNoPrevComparison => '暂无上期数据对比';

  @override
  String statsVolumeChangeVsPrev(String sign, int percent) {
    return '$sign$percent% vs 上期';
  }

  @override
  String get statsTotalSets => '总组数';

  @override
  String get statsSetsUnit => '组';

  @override
  String get statsTotalDuration => '总时长';

  @override
  String get statsAvgSetsPerSession => '平均组数/次';

  @override
  String get statsAvgDurationPerSession => '平均时长/次';

  @override
  String get statsPrevWeek => '上一周';

  @override
  String get statsNextWeek => '下一周';

  @override
  String get statsPrevYear => '上一年';

  @override
  String get statsNextYear => '下一年';

  @override
  String get statsToday => '今天';

  @override
  String statsYearLabel(int year) {
    return '$year年';
  }

  @override
  String statsWeekRange(int sm, int sd, int em, int ed) {
    return '$sm月$sd日 - $em月$ed日';
  }

  @override
  String get statsNoData => '暂无训练数据';

  @override
  String get statsEmptyHint => '完成几次训练后这里会显示统计信息';

  @override
  String get statsDurationPerSetsLegend => '时长/组数';

  @override
  String get statsNoExerciseData => '暂无动作数据';

  @override
  String get statsTotalCapacity => '总容量';

  @override
  String statsOtherPercent(String value) {
    return '其他 $value%';
  }

  @override
  String get statsNoRecoveryData => '暂无恢复数据';

  @override
  String get statsRecoveryStatus => '恢复状态';

  @override
  String get statsDensity => '训练密度';

  @override
  String get statsDensityRange7d => '近7天';

  @override
  String get statsDensityRange30d => '近30天';

  @override
  String get statsDensityRangeAll => '全部';

  @override
  String get tooltipDensity => '口径内平均每次训练的组/分钟';

  @override
  String statsSetsPerMinute(String value) {
    return '$value 组/分钟';
  }

  @override
  String statsSetsOverMinutes(int sets, String minutes) {
    return '$sets组 / $minutes分钟';
  }

  @override
  String get statsNo1rmData => '暂无1RM数据';

  @override
  String get statsEstimated1rmTrend => '估算1RM趋势';

  @override
  String get statsNoMuscleSetsData => '暂无肌群组数数据';

  @override
  String get statsSetsPerMuscleTitle => '每肌群组数';

  @override
  String get statsMevReference => '参考线: MEV 10组/周 (Schoenfeld 2017)';

  @override
  String get statsWeekdayMon => '一';

  @override
  String get statsWeekdayTue => '二';

  @override
  String get statsWeekdayWed => '三';

  @override
  String get statsWeekdayThu => '四';

  @override
  String get statsWeekdayFri => '五';

  @override
  String get statsWeekdaySat => '六';

  @override
  String get statsWeekdaySun => '日';

  @override
  String statsMonthLabel(int n) {
    return '$n月';
  }

  @override
  String statsSetsCount(int count) {
    return '$count 组';
  }

  @override
  String statsExerciseCount(int count) {
    return '$count次';
  }

  @override
  String statsRecoveryDays(String muscle, int days) {
    return '$muscle $days天';
  }

  @override
  String statsRecordsCount(int count) {
    return '$count次记录';
  }

  @override
  String get historyExportAction => '导出档案';

  @override
  String get exportHistorySheetTitle => '导出训练历史';

  @override
  String get exportHistorySheetDescription => '选择时间范围，导出训练记录档案供 AI agent 分析。';

  @override
  String get exportHistoryRange4w => '近 4 周';

  @override
  String get exportHistoryRange3m => '近 3 月';

  @override
  String get exportHistoryRange6m => '近 6 月';

  @override
  String get exportHistoryRange12m => '近 12 月';

  @override
  String get exportHistoryRangeAll => '全部';

  @override
  String get exportHistoryRangeCustom => '自定义';

  @override
  String exportHistoryRangeFromTo(String from, String to) {
    return '$from 至 $to';
  }

  @override
  String exportHistoryButtonLabel(int count) {
    return '导出 $count 条训练记录';
  }

  @override
  String get exportHistoryNoRecords => '该范围内无训练记录';

  @override
  String get exportHistorySuccess => '已导出到 Downloads 并弹出分享面板';

  @override
  String exportHistoryFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String get exportHistoryCustomRangeTitle => '选择日期范围';

  @override
  String get exportHistoryLoading => '正在生成训练档案…';

  @override
  String get exportMarkdownH1 => '训练档案 / Training History Archive';

  @override
  String get exportMarkdownProfile => '用户档案 / Profile';

  @override
  String get exportMarkdownRecords => '训练记录 / Training Sessions';

  @override
  String get exportMarkdownSessionDuration => '时长';

  @override
  String get exportMarkdownSessionSets => '总组数';

  @override
  String get exportMarkdownSessionPlan => '计划';

  @override
  String get exportMarkdownSessionMuscles => '训练部位';

  @override
  String exportMarkdownSet(int n) {
    return '第 $n 组';
  }

  @override
  String get exportMarkdownVolumeNote => '训练量';

  @override
  String get exportMarkdownLegacyNote => '简化记录（无动作级数据）';

  @override
  String get exportMarkdownStructured =>
      '结构化数据 / Structured Data (for AI ingestion)';

  @override
  String get exportMarkdownGeneratedAt => '生成时间';

  @override
  String get exportMarkdownRange => '时间范围';

  @override
  String get exportMarkdownSessions => '训练次数';

  @override
  String get exportMarkdownGoal => '目标';

  @override
  String get exportMarkdownExperience => '经验等级';

  @override
  String get exportMarkdownFrequency => '每周频率';

  @override
  String get exportMarkdownEquipment => '器械';

  @override
  String get exportMarkdownFocusAreas => '重点肌群';

  @override
  String get notifIdleReminderTitle => '训练还在进行中';

  @override
  String notifIdleReminderBody(int minutes) {
    return '已经运动超过$minutes分钟没有休息了。如果训练已结束，请回到应用停止计时。';
  }

  @override
  String get trainingDurationCorrectionTitle => '训练时长可能过长';

  @override
  String trainingDurationCorrectionMessage(String duration, int sets) {
    return '本次训练计时 $duration（共 $sets 组）。如果计时包含了忘记停止的时间，请修正为实际时长（分钟）：';
  }

  @override
  String get trainingDurationCorrectionKeep => '保持原时长';

  @override
  String get trainingDurationCorrectionApply => '修正并保存';

  @override
  String get settingsIdleReminder => '空闲提醒';

  @override
  String get settingsIdleReminderDesc => '运动中长时间无操作时发送通知提醒';

  @override
  String get settingsIdleReminderAfter => '提醒阈值';

  @override
  String settingsMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get statsTodayTitle => '今日状态';

  @override
  String get statsLoadRatioLabel => '负荷比值';

  @override
  String get statsLoadRatioHint => '近7天容量 ÷ 28天基线';

  @override
  String get statsLoadRatioLow => '偏低 · 掉量或假期回归';

  @override
  String get statsLoadRatioNormal => '正常区间';

  @override
  String get statsLoadRatioHigh => '偏高 · 连续冲量';

  @override
  String get statsLoadRatioNoData => '基线不足，需要急性期之外的记录';

  @override
  String get statsLoadRatioDisclaimer => '护栏参考，非伤病预测';

  @override
  String get statsChipToday => '今天';

  @override
  String statsChipDaysAgo(int days) {
    return '$days天前';
  }

  @override
  String get statsChipNever => '无数据';

  @override
  String statsMuscleChip(String muscle, String when) {
    return '$muscle · $when';
  }

  @override
  String get statsDoseTitle => '剂量 · 滚动7天';

  @override
  String get statsDoseVolumeLabel => '近7天容量';

  @override
  String statsDoseMevLine(int mev) {
    return 'MEV $mev';
  }

  @override
  String statsDoseMrvLine(int mrv) {
    return 'MRV $mrv';
  }

  @override
  String get statsDoseBelow => '不足';

  @override
  String get statsDoseIn => '带内';

  @override
  String get statsDoseAbove => '过量';

  @override
  String get statsDoseDisclaimer => 'MEV/MRV 为实践参考线，非医学标准';

  @override
  String get statsProgressAll => '全部';

  @override
  String get statsProgress90d => '近90天';

  @override
  String get statsProgressTrendTitle => '近6周滚动容量';

  @override
  String get statsTrendRising => '递进中，注意安排减载';

  @override
  String get statsTrendFalling => '回落中';

  @override
  String get statsTrendFlat => '平稳';

  @override
  String get statsLatestPr => '最近PR';

  @override
  String statsPrLine(String name, String weight, int reps) {
    return '$name：${weight}kg × $reps';
  }

  @override
  String get statsProgressEmpty => '暂无带组数据的动作（需要每组重量×次数）';

  @override
  String get statsHabitTitle => '习惯';

  @override
  String statsHabitStreak(int weeks) {
    return '连续 $weeks 周达标';
  }

  @override
  String get statsHabitNoStreak => '还没有完整达标周';

  @override
  String statsHabitThisWeek(int count, int target) {
    return '本周 $count/$target 次';
  }

  @override
  String get statsHabitHeatmapTitle => '全年训练';

  @override
  String anRangeDays(int days) {
    return '最近 $days 天';
  }

  @override
  String anTrendRolling(int days) {
    return '趋势变化（近 $days 天）';
  }

  @override
  String anSetsPerMuscleRolling(int days) {
    return '每肌群组数（近 $days 天）';
  }

  @override
  String anMevRangeLabel(int mev) {
    return 'MEV 参考：本周期折合 $mev 组';
  }

  @override
  String get anPromptRollingNote => '本周期数据较充分，重点关注渐进超负荷趋势和肌群容量分配是否均衡。';

  @override
  String get anPromptRollingNoteSparse => '本周期数据量较少，重点关注恢复状态和肌群轮换安排。';

  @override
  String anPromptLoadRatio(String ratio) {
    return '- 急慢性负荷比(近7天÷28天基线): $ratio（护栏参考，非伤病预测）';
  }

  @override
  String get anPromptLoadRatioNoData => '- 急慢性负荷比: 基线不足（急性期之外无记录）';

  @override
  String get anOutputModeLabel => '输出内容';

  @override
  String get anOutputModeReview => '纯复盘';

  @override
  String get anOutputModeReviewPlan => '复盘 + 下周计划';

  @override
  String get anPromptOutputReviewPart1 => '**第一部分：数据解读与下阶段建议**';

  @override
  String get anPromptOutputReviewDetail =>
      '请包含：\n- 数据解读（容量 / 频率 / 肌群均衡 / 恢复状态）\n- 问题清单（失衡、恢复不足、平台期信号）\n- 下阶段 2-3 条可执行调整（含减载时机建议）';

  @override
  String get anPromptClosingReview => '请先解读数据，再给出下阶段调整建议。';

  @override
  String get anPromptJsonHardRules =>
      'JSON 硬性约束：`days` 数组最多 7 项；`dayOfWeek` 只能是 1-7 的整数；禁止输出多周/多月结构。';

  @override
  String get anRangeCustom => '自定义';

  @override
  String get statsAiReviewSubtitle => '选择滚动复盘范围（锚定今天），生成提示词交给 AI';

  @override
  String aiImportWarnOutOfRange(int count) {
    return 'AI 返回 $count 个越界日期（如 dayOfWeek > 7），已丢弃——AI 可能输出了多周结构，请核对';
  }

  @override
  String aiImportWarnDuplicate(String days) {
    return '存在重复的训练日（$days）——同一天会导入多个计划';
  }

  @override
  String get historySearchTooltip => '搜索动作';

  @override
  String get historySearchHint => '搜索动作名（卧推 / bench）';

  @override
  String get historySearchNoResults => '没有找到练过该动作的训练';

  @override
  String historySearchBestSet(String weight, int reps) {
    return '最佳 ${weight}kg × $reps';
  }

  @override
  String historySearch1rm(String value) {
    return '1RM $value';
  }

  @override
  String get historySearchNoSetData => '无每组数据';

  @override
  String get historyYearAll => '全部';

  @override
  String historyMonthHeader(int year, int month) {
    return '$year年$month月';
  }

  @override
  String historyMonthCount(int count) {
    return '$count 次训练';
  }

  @override
  String get statsHeatmapWdMon => '一';

  @override
  String get statsHeatmapWdWed => '三';

  @override
  String get statsHeatmapWdFri => '五';

  @override
  String get historyDeleteConfirmTitle => '删除这条记录？';

  @override
  String get historyDeletedSnack => '已删除';

  @override
  String get historyUndo => '撤销';

  @override
  String get exportHistoryFailedGeneric => '导出失败，请重试';

  @override
  String get trainingDiscardTitle => '放弃这次训练？';

  @override
  String get trainingDiscardBody => '未保存的组数与时长将全部丢失。';

  @override
  String get semanticPause => '暂停';

  @override
  String get semanticEndWorkout => '结束训练';

  @override
  String get semanticDeleteWorkout => '删除本次训练';

  @override
  String semanticRestSecondsLeft(Object seconds) {
    return '剩余$seconds秒';
  }

  @override
  String get tooltipAcwr => '近7天与28天平均训练量之比。0.8–1.3 表示负荷平稳，明显偏高提示应减量。';

  @override
  String get tooltipMayhew => '估算单次极限重量（Mayhew 公式）';

  @override
  String get heatmapLegendLess => '少';

  @override
  String get heatmapLegendMore => '多';

  @override
  String get statsHabitFuture => '还没到';

  @override
  String get histDateToday => '今天';

  @override
  String get histDateYesterday => '昨天';

  @override
  String histDateShort(int m, int d) {
    return '$m月$d日';
  }

  @override
  String histDateFull(int y, int m, int d, String weekday) {
    return '$y年$m月$d日 $weekday';
  }

  @override
  String get histWeekdayMon => '周一';

  @override
  String get histWeekdayTue => '周二';

  @override
  String get histWeekdayWed => '周三';

  @override
  String get histWeekdayThu => '周四';

  @override
  String get histWeekdayFri => '周五';

  @override
  String get histWeekdaySat => '周六';

  @override
  String get histWeekdaySun => '周日';

  @override
  String get profileTitle => '个人资料';

  @override
  String get profileFirstRunHeading => '先认识一下你';

  @override
  String get profileEditHeading => '完善个人资料';

  @override
  String get profileSubheading => '这些资料用于计算消耗和个性化训练建议，可随时在设置里修改。';

  @override
  String get profileAgeLabel => '年龄';

  @override
  String get profileAgeHint => '例如 28';

  @override
  String get profileAgeUnit => '岁';

  @override
  String get profileHeightLabel => '身高';

  @override
  String get profileHeightHint => '例如 175';

  @override
  String get profileHeightUnit => 'cm';

  @override
  String get profileWeightLabel => '体重';

  @override
  String get profileWeightHint => '例如 70.5';

  @override
  String get profileWeightUnit => 'kg';

  @override
  String get profileInjuryQuestion => '有没有受伤或不适？';

  @override
  String get profileNoInjury => '没有';

  @override
  String get profileHasInjury => '有';

  @override
  String get profileInjuryNotesHint => '简单说说哪里不舒服（选填）';

  @override
  String get profileSave => '保存';

  @override
  String get profileSkip => '跳过';

  @override
  String get profileSkipForNow => '暂时跳过，以后在设置里补填';

  @override
  String get profileInvalidAge => '年龄请填 10–120 之间的整数（也可以留空）';

  @override
  String get profileInvalidHeight => '身高请填 100–250 cm 之间（也可以留空）';

  @override
  String get profileInvalidWeight => '体重请填 20–300 kg 之间（也可以留空）';

  @override
  String get settingsProfileSection => '我的资料';

  @override
  String get settingsProfileTitle => '个人资料';

  @override
  String get settingsProfileSubtitle => '年龄、身高、体重、伤病情况';

  @override
  String get reminderTitle => '健身提醒';

  @override
  String get reminderAdd => '添加提醒';

  @override
  String get reminderEmptyTitle => '还没有健身提醒';

  @override
  String get reminderEmptyBody => '设个时间，到点用本地通知提醒你训练。';

  @override
  String get reminderDaily => '每天';

  @override
  String get reminderOnce => '仅一次';

  @override
  String reminderOnceOn(String date) {
    return '指定日期：$date';
  }

  @override
  String get reminderDeleteTooltip => '删除提醒';

  @override
  String get reminderNewTitle => '新建提醒';

  @override
  String get reminderEditTitle => '编辑提醒';

  @override
  String get reminderTimeLabel => '提醒时间';

  @override
  String get reminderRepeatLabel => '重复';

  @override
  String get reminderDateLabel => '日期';

  @override
  String get reminderSave => '保存';

  @override
  String get reminderCancel => '取消';

  @override
  String reminderSaved(String summary) {
    return '已设置提醒：$summary';
  }

  @override
  String get reminderDeleted => '已删除提醒';

  @override
  String get reminderTimePast => '这个时间已经过了，请选择将来的时间';

  @override
  String get reminderSaveFailed => '保存提醒失败，请重试';

  @override
  String get settingsReminderTitle => '健身提醒';

  @override
  String get settingsReminderSubtitle => '设时间，到点本地通知你训练';

  @override
  String get notifWorkoutReminderTitle => '该训练啦';

  @override
  String get notifWorkoutReminderBody => '到点啦，打开 Veloce 开始今天的训练吧。';

  @override
  String get dietTitle => '饮食计划';

  @override
  String get dietAddFood => '手动添加';

  @override
  String get dietAiImport => 'AI 导入';

  @override
  String get dietEmptyBody => '手动添加食物，或者用 AI 导入一份饮食计划。';

  @override
  String get dietTotalCalories => '总热量';

  @override
  String dietCaloriesUnit(int value) {
    return '$value 千卡';
  }

  @override
  String get dietProtein => '蛋白质';

  @override
  String get dietCarbs => '碳水';

  @override
  String get dietFat => '脂肪';

  @override
  String get dietMealBreakfast => '早餐';

  @override
  String get dietMealLunch => '午餐';

  @override
  String get dietMealDinner => '晚餐';

  @override
  String get dietMealSnack => '加餐';

  @override
  String get dietDeleteFood => '删除食物';

  @override
  String get dietAddFoodTitle => '添加食物';

  @override
  String get dietEditFoodTitle => '编辑食物';

  @override
  String get dietMealLabel => '哪一餐';

  @override
  String get dietFoodName => '食物名称';

  @override
  String get dietFoodNameHint => '例如：燕麦粥';

  @override
  String get dietCaloriesLabel => '热量（千卡）';

  @override
  String get dietCaloriesInvalid => '请填写食物名称和大于 0 的热量';

  @override
  String get dietProteinLabel => '蛋白质（克，选填）';

  @override
  String get dietCarbsLabel => '碳水（克，选填）';

  @override
  String get dietFatLabel => '脂肪（克，选填）';

  @override
  String get dietSave => '保存';

  @override
  String get dietCancel => '取消';

  @override
  String get dietNoFoodsInMeal => '还没有添加食物';

  @override
  String get dietAiTitle => 'AI 导入饮食计划';

  @override
  String get dietAiPromptHeading => '第 1 步：复制提示词给 AI';

  @override
  String get dietAiCopyPrompt => '复制提示词';

  @override
  String get dietAiPromptCopied => '提示词已复制';

  @override
  String get dietAiPasteHeading => '第 2 步：粘贴 AI 回复';

  @override
  String get dietAiPasteHint => '粘贴 JSON 或文字，例如：早餐：燕麦粥 300千卡 蛋白质12g';

  @override
  String get dietAiParse => '解析预览';

  @override
  String get dietAiParseError => '没能识别出饮食内容，请确认回复里写有每样食物的热量（千卡）';

  @override
  String get dietAiEmptyInput => '请先粘贴 AI 回复内容';

  @override
  String dietAiPreviewHeading(int count) {
    return '将导入 $count 条食物';
  }

  @override
  String get dietAiImportConfirm => '确认导入';

  @override
  String dietAiImportSuccess(int count) {
    return '已导入 $count 条食物';
  }

  @override
  String get dietImportFailed => '导入失败，请重试';

  @override
  String get prefFocusAreaCardio => '有氧';

  @override
  String get prefFocusAreaOther => '其他';

  @override
  String get movementPatternPush => '推';

  @override
  String get movementPatternPull => '拉';

  @override
  String get movementPatternSquat => '蹲';

  @override
  String get movementPatternHinge => '髋铰链';

  @override
  String get movementPatternCore => '核心';

  @override
  String get exerciseTagStrength => '力量';

  @override
  String get exerciseTagStretch => '拉伸';

  @override
  String get exerciseTagPlyometrics => '跳跃';

  @override
  String get exerciseTagWeightlifting => '举重';

  @override
  String get exerciseTagStrongman => '大力士';

  @override
  String get exerciseTagCardio => '有氧';

  @override
  String get exFilterDifficulty => '难度';

  @override
  String get exFilterPattern => '动作模式';

  @override
  String get exFilterEquipment => '器械';

  @override
  String get equipmentBodyweightFilter => '徒手';

  @override
  String get exBeginnerRecommendations => '新手推荐';

  @override
  String get exAllExercises => '全部动作';

  @override
  String get runningTitle => '跑步';

  @override
  String get runningEntryTitle => '跑步模式';

  @override
  String get runningEntrySubtitle => 'GPS 记录轨迹、距离和配速';

  @override
  String get runningStart => '开始跑步';

  @override
  String get runningPause => '暂停';

  @override
  String get runningResume => '继续';

  @override
  String get runningFinish => '结束并保存';

  @override
  String get runningDone => '完成';

  @override
  String get runningDiscard => '放弃';

  @override
  String get runningCancel => '取消';

  @override
  String get runningDiscardConfirmTitle => '放弃本次跑步？';

  @override
  String get runningDiscardConfirmBody => '本次计时和轨迹不会保存。';

  @override
  String get runningFinishConfirmTitle => '结束并保存跑步？';

  @override
  String get runningFinishConfirmBody => '确认后将保存本次计时、距离和 GPS 轨迹。';

  @override
  String get runningDistance => '距离';

  @override
  String get runningDuration => '时长';

  @override
  String get runningPace => '平均配速';

  @override
  String runningPaceUnit(String pace) {
    return '$pace /公里';
  }

  @override
  String get runningGpsWaiting => '正在等待 GPS 信号…';

  @override
  String get runningMapAttribution => '地图数据 © OpenStreetMap 贡献者 · © CARTO';

  @override
  String get runningSetupTitle => '开跑前设置';

  @override
  String get runningSetupHint =>
      '建议允许定位「始终允许」，并把 Veloce 加入电池优化白名单，锁屏或切到后台也能持续记录轨迹。';

  @override
  String get runningRequestPermission => '开启定位权限';

  @override
  String get runningRequestBackgroundPermission => '允许始终定位';

  @override
  String get runningBatteryWhitelist => '电池优化白名单';

  @override
  String get runningOpenSettings => '打开系统设置';

  @override
  String get runningOpenLocationSettings => '打开定位开关';

  @override
  String get runningPermissionWhileInUse => '定位权限：使用期间允许（切后台可能停止记录）';

  @override
  String get runningPermissionAlways => '定位权限：始终允许';

  @override
  String get runningPermissionDenied => '定位权限：未允许';

  @override
  String get runningPermissionChecking => '定位权限检查中…';

  @override
  String get runningStartErrorLocationDisabled => '请先打开手机定位（GPS）。';

  @override
  String get runningStartErrorPermissionDenied => '没有定位权限，无法记录轨迹。请点上方「开启定位权限」。';

  @override
  String get runningStartErrorPermissionDeniedForever =>
      '定位权限被永久拒绝，请点「打开系统设置」手动允许定位。';

  @override
  String get runningSaveError => '保存失败，记录还在；请再点一次「结束并保存」重试。';

  @override
  String get runningSaved => '已保存';

  @override
  String get runningSavedSummary => '本次跑步已计入历史';

  @override
  String get runningHistoryTitle => '最近跑步';

  @override
  String get runningHistoryEmpty => '还没有跑步记录';

  @override
  String get runningNoMapPoints => '还没有 GPS 轨迹点';

  @override
  String get runningNotificationTitle => 'Veloce 正在记录跑步';

  @override
  String get runningNotificationText => '正在记录 GPS 轨迹';

  @override
  String get settingsPrivacyPermLocation =>
      '• 定位与跑步轨迹（ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION / ACCESS_BACKGROUND_LOCATION / FOREGROUND_SERVICE_LOCATION / WAKE_LOCK）：仅在您主动开始跑步时使用，用于记录 GPS 轨迹、距离和配速；选择「始终允许」后可在锁屏或后台继续记录，轨迹只保存在本机，不用于广告或跟踪';

  @override
  String get pfCardioDurationLabel => '目标时长';

  @override
  String get pfCardioDistanceLabel => '目标距离';

  @override
  String get pfDecreaseCardioDuration => '减少一分钟';

  @override
  String get pfIncreaseCardioDuration => '增加一分钟';

  @override
  String get pfDecreaseCardioDistance => '减少 100 米';

  @override
  String get pfIncreaseCardioDistance => '增加 100 米';

  @override
  String get cardioMinutesShort => '分钟';

  @override
  String get cardioKilometersShort => '公里';

  @override
  String get cardioMetersShort => '米';

  @override
  String cardioTargetDuration(int minutes) {
    return '目标 $minutes 分钟';
  }

  @override
  String cardioTargetDistanceKm(String km) {
    return '目标 $km 公里';
  }

  @override
  String cardioDistanceKmValue(String km) {
    return '$km 公里';
  }

  @override
  String cardioDistanceMetersValue(int meters) {
    return '$meters 米';
  }

  @override
  String get trainingCardioTarget => '有氧目标';

  @override
  String get trainingCardioInProgress => '有氧 · 进行中';

  @override
  String get trainingCardioPaused => '有氧 · 已暂停';

  @override
  String get trainingFinishCardio => '结束有氧';

  @override
  String get trainingCardioDistanceTitle => '记录本次距离';

  @override
  String get trainingCardioDurationLabel => '本次时长';

  @override
  String get trainingCardioDistanceFieldLabel => '完成距离';

  @override
  String get trainingCardioUnitLabel => '单位';

  @override
  String get trainingCardioDistanceInvalid => '请输入大于 0 的距离';

  @override
  String get trainingCardioDistanceSave => '保存';

  @override
  String trainingSavedCardio(String summary) {
    return '有氧已保存 · $summary';
  }

  @override
  String widgetProgressSummaryCardio(String name, String target) {
    return '$name · $target';
  }

  @override
  String planDetailCardioDuration(int minutes) {
    return '目标时长 $minutes 分钟';
  }

  @override
  String planDetailCardioDistance(String distance) {
    return '目标距离 $distance';
  }

  @override
  String get recDetailStatCardioTime => '有氧时长';

  @override
  String get recDetailStatCardioDistance => '有氧距离';

  @override
  String get recDetailStatCardioPace => '平均配速';

  @override
  String get statsCardioSection => '有氧统计';

  @override
  String get statsCardioTotalDuration => '总有氧时长';

  @override
  String get statsCardioTotalDistance => '总距离';

  @override
  String get statsCardioAvgPace => '平均配速';

  @override
  String get runningGo => 'GO';

  @override
  String get runningPrepTitle => '准备好，去跑一段';

  @override
  String get runningPrepSubtitle => '定位就绪后，Veloce 会记录你的路线、距离和配速。';

  @override
  String get cardioModeRunning => '跑步模式';

  @override
  String get cardioModeWalking => '快走模式';

  @override
  String get cardioModeSwimming => '游泳模式';

  @override
  String get runningStartWalking => '开始快走';

  @override
  String get runningStartSwimming => '开始游泳';

  @override
  String get walkingPrepTitle => '准备好，出去快走';

  @override
  String get swimmingPrepTitle => '准备好，下水游一趟';

  @override
  String get swimmingPrepSubtitle => '点击开始计时，结束时录入本次游泳距离。';

  @override
  String get swimmingPrepHint => '室内泳池同样可以计时；结束时输入距离，帮你记下这一趟。';

  @override
  String get swimmingActiveHint => '保持节奏，结束时录入本次距离。';

  @override
  String get runningHistoryTitleWalking => '最近快走';

  @override
  String get runningHistoryTitleSwimming => '最近游泳';

  @override
  String get runningHistoryEmptyWalking => '还没有快走记录';

  @override
  String get runningHistoryEmptySwimming => '还没有游泳记录';

  @override
  String get runningGpsSearching => '正在搜索 GPS…';

  @override
  String get runningGpsLocked => 'GPS 已定位';

  @override
  String runningGpsAccuracy(int accuracy) {
    return '当前精度 ±$accuracy 米';
  }

  @override
  String get runningGpsLocating => '定位中…';

  @override
  String get runningGpsUnavailable => 'GPS 暂不可用，请检查定位开关/权限';

  @override
  String get runningGuidePrecise => '精确位置：定位权限里打开「精确位置」';

  @override
  String get runningGuideBackground => '始终允许：锁屏或切到后台也能继续记录';

  @override
  String get runningGuideBattery => '电池优化白名单：点下方按钮，把 Veloce 加进白名单';

  @override
  String get settingsMyProfileTitle => '我的资料';

  @override
  String get settingsMyProfileSubtitle => '个人资料与 AI 训练偏好，一页管理';

  @override
  String get settingsTrainingSection => '训练';

  @override
  String get settingsRestReminderGroup => '休息提醒';

  @override
  String get settingsAboutVeloce => '关于 Veloce';

  @override
  String get settingsAboutVeloceSubtitle => '版本、更新、隐私政策、开源许可与致谢';

  @override
  String get profileGenderLabel => '性别';

  @override
  String get profileGenderMale => '男';

  @override
  String get profileGenderFemale => '女';

  @override
  String get aboutCheckUpdate => '检查更新';

  @override
  String get aboutCheckingUpdate => '正在检查更新…';

  @override
  String get aboutUpToDate => '已是最新版本';

  @override
  String aboutUpdateAvailableTitle(String version) {
    return '发现新版本 v$version';
  }

  @override
  String aboutUpdateAvailableBody(String current, String latest) {
    return '当前版本 $current，最新版本 $latest。前往 GitHub 查看并下载更新？';
  }

  @override
  String get aboutDownloadUpdate => '前往下载';

  @override
  String get aboutUpdateCheckFailed => '检查更新失败，请检查网络后重试';

  @override
  String get aboutOpenSourceLicenses => '开源许可';

  @override
  String get aboutAcknowledgements => '致谢';

  @override
  String get aboutLinkOpenFailed => '无法打开链接，已复制到剪贴板';

  @override
  String get aboutOpenGitHub => '打开 GitHub 仓库';

  @override
  String get pfScheduleHeading => '排期方式';

  @override
  String get pfScheduleToday => '只今天';

  @override
  String get pfScheduleTodayHint => '只安排今天，不自动重复';

  @override
  String get pfScheduleWeekly => '每周同步';

  @override
  String get pfScheduleWeeklyHint => '以后每周的今天都按这个计划练';

  @override
  String get pfTransitionRestHeading => '动作之间的休息';

  @override
  String get pfTransitionRestHint => '每个动作衔接可单独设置，没设的沿用计划默认休息';

  @override
  String get pfTransitionRestPickTitle => '设置过渡休息时长';

  @override
  String get aiCardioTargetMissing => '未填有氧目标（时长或距离）';

  @override
  String get caloriesTitle => '今日热量';

  @override
  String get caloriesIntake => '摄入';

  @override
  String get caloriesExpenditure => '消耗';

  @override
  String get caloriesDeficit => '缺口';

  @override
  String caloriesSurplus(int kcal) {
    return '盈余 $kcal 千卡';
  }

  @override
  String get caloriesEstimateDisclaimer => '估算，仅供参考';

  @override
  String caloriesExerciseEstimate(int kcal) {
    return '约 $kcal 千卡 · 估算，仅供参考';
  }

  @override
  String get caloriesProfileIncomplete => '完善性别、年龄、身高、体重后估算';

  @override
  String get caloriesBmr => '基础代谢';

  @override
  String get caloriesDailyActivity => '日常活动';

  @override
  String get caloriesWorkout => '训练消耗';

  @override
  String get caloriesDailyTotal => '每日总消耗';

  @override
  String historyCaloriesEstimate(int kcal) {
    return '约 $kcal 千卡';
  }

  @override
  String get caloriesNeedWeight => '完善体重后估算';

  @override
  String planDetailSetsSeconds(int sets, int seconds) {
    return '$sets 组 × $seconds 秒/组';
  }

  @override
  String widgetProgressSummaryHold(
    String name,
    int current,
    int total,
    int seconds,
  ) {
    return '$name $current/$total组 · $seconds秒/组';
  }

  @override
  String get pfTargetSecondsLabel => '每组秒数';

  @override
  String aiHoldTarget(int seconds) {
    return '$seconds 秒/组';
  }

  @override
  String get pfScheduleWeeklyDaysLabel => '选择每周重复的星期（可多选）';

  @override
  String get pfScheduleSelectWeekdayRequired => '至少选一天';

  @override
  String get aiEditWeekdays => '调整星期';

  @override
  String get trainingRestEnded => '休息结束';

  @override
  String get trainingRestEndedHint => '长按 1 秒确认开始下一组';

  @override
  String get trainingPrepareCountdown => '准备';

  @override
  String get settingsFeedback => '意见反馈';

  @override
  String get settingsFeedbackSubtitle => '发邮件或去 GitHub 提 Issue';

  @override
  String get feedbackMailSubject => '意见反馈';

  @override
  String get feedbackIntro => '遇到问题或有建议，欢迎告诉 Leo。';

  @override
  String get feedbackEmailTitle => '发邮件反馈';

  @override
  String get feedbackEmailSubtitle => '主题会自动带上 App 版本';

  @override
  String get feedbackIssueTitle => '去 GitHub 提交 Issue';

  @override
  String get feedbackIssueSubtitle => '适合反馈 Bug、功能建议';

  @override
  String get feedbackCopyEmail => '复制邮箱';

  @override
  String get statsBodyData => '身体数据';

  @override
  String get statsBodyDataSubtitle => '记录体重、体脂、腰围，查看趋势';

  @override
  String get bodyDataWeight => '体重（kg）';

  @override
  String get bodyDataBodyFat => '体脂率（%）';

  @override
  String get bodyDataWaist => '腰围（cm）';

  @override
  String get bodyDataAdd => '添加记录';

  @override
  String get bodyDataEmpty => '还没有身体数据，记下第一条吧';

  @override
  String get bodyDataAtLeastOne => '至少填一项';

  @override
  String get bodyDataInvalid => '请输入有效的数值';

  @override
  String get bodyDataDelete => '删除记录';

  @override
  String get bodyDataNoTrend => '至少两条记录后显示趋势图';

  @override
  String trainingLastBest(String weight, int reps) {
    return '上次：${weight}kg × $reps次';
  }

  @override
  String trainingLastBodyweight(int reps) {
    return '上次：自重 × $reps次';
  }

  @override
  String get trainingIncreaseHint => '上次完成目标，这次可以试试加重';

  @override
  String get trainingExerciseMenu => '动作选项';

  @override
  String get trainingReplaceExercise => '替换动作';

  @override
  String get trainingSkipExercise => '跳过这个动作';

  @override
  String get trainingSkipExerciseConfirmTitle => '跳过这个动作？';

  @override
  String get trainingSkipExerciseConfirmBody => '本动作会跳过，不记录完成组，不影响其他动作。';

  @override
  String get trainingNoAlternativeExercise => '没有可替换的动作';

  @override
  String get trainingAddRpeNote => '记录 RPE / 备注';

  @override
  String trainingRpeSummary(int rpe, String note) {
    return 'RPE $rpe · $note';
  }

  @override
  String get trainingRpeTitle => '这次训练感觉如何？';

  @override
  String get trainingRpeHint => 'RPE 1–10：1 很轻松，10 极限';

  @override
  String get trainingNoteLabel => '训练备注';

  @override
  String get trainingNoteHint => '写点什么，比如状态、失误或下次注意';

  @override
  String get completedShareSummary => '分享总结';

  @override
  String get completedShareSubject => 'Veloce 训练总结';

  @override
  String trainingSavedDuration(String duration) {
    return '训练时长 $duration';
  }

  @override
  String get exerciseDemoBadge => '动作示范 · 自动播放';

  @override
  String get toolsTitle => '工具';

  @override
  String get hiitTitle => 'HIIT / Tabata';

  @override
  String get hiitTabata => 'Tabata';

  @override
  String get hiitCustom => '自定义 HIIT';

  @override
  String get hiitWork => '运动（秒）';

  @override
  String get hiitRest => '休息（秒）';

  @override
  String get hiitRounds => '轮数';

  @override
  String get hiitReady => '准备开始';

  @override
  String get hiitWorkPhase => '运动';

  @override
  String get hiitRestPhase => '休息';

  @override
  String get hiitDone => '完成';

  @override
  String get hiitStart => '开始';

  @override
  String get hiitPause => '暂停';

  @override
  String get hiitReset => '重置';

  @override
  String hiitRoundProgress(int current, int total) {
    return '第 $current / $total 轮';
  }

  @override
  String get reportsTitle => '训练报告';

  @override
  String get reportsWeekly => '周报';

  @override
  String get reportsMonthly => '月报';

  @override
  String get reportsYearly => '年报';

  @override
  String reportsStreakDays(int days) {
    return '连续打卡 $days 天';
  }

  @override
  String get reportsSessions => '训练次数';

  @override
  String get reportsDuration => '训练时长';

  @override
  String get reportsTotalSets => '完成组数';

  @override
  String get reportsVolume => '训练容量';

  @override
  String get settingsPrivacyPermInstallPackages =>
      '• 安装应用（REQUEST_INSTALL_PACKAGES）：仅用于在 App 内下载更新后调起系统安装界面；是否允许安装未知应用由你在系统设置中决定';

  @override
  String get aboutUpdateNotesTitle => '更新说明';

  @override
  String get aboutUpdateNow => '立即更新';

  @override
  String get aboutUpdateLater => '稍后';

  @override
  String get aboutDownloadStarting => '正在准备下载…';

  @override
  String get aboutDownloadProgress => '正在下载更新…';

  @override
  String get aboutDownloadBackground => '后台下载';

  @override
  String get aboutDownloadCancel => '取消下载';

  @override
  String get aboutDownloadRetry => '重试';

  @override
  String aboutDownloadFailedDetail(String error) {
    return '下载失败：$error';
  }

  @override
  String get aboutDownloadSuccess => '下载完成，正在打开系统安装界面…';

  @override
  String get aboutDownloadPermission => '请在系统设置中允许 Veloce 安装未知应用，返回后继续安装';

  @override
  String get aboutDownloadInstallFailed => '无法打开系统安装界面，请重试';

  @override
  String get aboutDownloadChecksum => '安装包校验失败，请重试';

  @override
  String get aboutDownloadMirror => '直连较慢，已自动切换镜像下载';

  @override
  String get aboutInstallUpdate => '安装';

  @override
  String get runningGpsLocatingMap => '正在定位…';

  @override
  String get runningGpsWeak => '信号弱，去开阔处';

  @override
  String get runningGpsReady => 'GPS 信号良好，可以开跑';

  @override
  String get runningRecenter => '回到当前位置';

  @override
  String aiImportConfirmUnmatched(int count) {
    return '有 $count 个动作未匹配，将保留为「无详情」，导入后可在计划详情里点「重新匹配动作」。';
  }

  @override
  String get planRematchAction => '重新匹配动作';

  @override
  String get planRematching => '正在重新匹配…';

  @override
  String planRematchSuccess(int count) {
    return '已补全 $count 个动作的详情和部位';
  }

  @override
  String get planRematchNone => '当前库仍匹配不到这些动作';

  @override
  String get planRematchFailed => '重新匹配失败，请重试';
}
