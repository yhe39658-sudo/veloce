import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// 应用名称
  ///
  /// In zh, this message translates to:
  /// **'Veloce'**
  String get appTitle;

  /// No description provided for @navPlans.
  ///
  /// In zh, this message translates to:
  /// **'训练计划'**
  String get navPlans;

  /// No description provided for @navHistory.
  ///
  /// In zh, this message translates to:
  /// **'历史记录'**
  String get navHistory;

  /// No description provided for @navStats.
  ///
  /// In zh, this message translates to:
  /// **'训练统计'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get navSettings;

  /// No description provided for @navTimer.
  ///
  /// In zh, this message translates to:
  /// **'训练计时器'**
  String get navTimer;

  /// No description provided for @timerSecondsRemaining.
  ///
  /// In zh, this message translates to:
  /// **'剩余 {seconds} 秒'**
  String timerSecondsRemaining(int seconds);

  /// No description provided for @timerInProgress.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get timerInProgress;

  /// No description provided for @timerReady.
  ///
  /// In zh, this message translates to:
  /// **'准备就绪'**
  String get timerReady;

  /// No description provided for @timerCompletedSets.
  ///
  /// In zh, this message translates to:
  /// **'完成组数'**
  String get timerCompletedSets;

  /// No description provided for @timerReset.
  ///
  /// In zh, this message translates to:
  /// **'重置计时器'**
  String get timerReset;

  /// No description provided for @timerPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get timerPause;

  /// No description provided for @timerStart.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get timerStart;

  /// No description provided for @timerSkipSet.
  ///
  /// In zh, this message translates to:
  /// **'跳过当前组'**
  String get timerSkipSet;

  /// No description provided for @timerSecondsLabel.
  ///
  /// In zh, this message translates to:
  /// **'{seconds}秒'**
  String timerSecondsLabel(int seconds);

  /// No description provided for @trainingNextExercise.
  ///
  /// In zh, this message translates to:
  /// **'下一个：{name}'**
  String trainingNextExercise(String name);

  /// No description provided for @trainingNextDone.
  ///
  /// In zh, this message translates to:
  /// **'下一个：训练完成'**
  String get trainingNextDone;

  /// No description provided for @trainingRestCountdown.
  ///
  /// In zh, this message translates to:
  /// **'休息倒计时'**
  String get trainingRestCountdown;

  /// No description provided for @trainingExercising.
  ///
  /// In zh, this message translates to:
  /// **'运动中'**
  String get trainingExercising;

  /// No description provided for @trainingRestDuration.
  ///
  /// In zh, this message translates to:
  /// **'休息时长'**
  String get trainingRestDuration;

  /// No description provided for @trainingCheckIn.
  ///
  /// In zh, this message translates to:
  /// **'签到'**
  String get trainingCheckIn;

  /// No description provided for @trainingCheckedIn.
  ///
  /// In zh, this message translates to:
  /// **'已签到'**
  String get trainingCheckedIn;

  /// No description provided for @trainingCheckInSuccess.
  ///
  /// In zh, this message translates to:
  /// **'签到成功 · 已连续 {days} 天'**
  String trainingCheckInSuccess(int days);

  /// No description provided for @trainingCheckInAlready.
  ///
  /// In zh, this message translates to:
  /// **'今天已签到 · 已连续 {days} 天'**
  String trainingCheckInAlready(int days);

  /// No description provided for @trainingExerciseProgress.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 第{set}组 · 运动'**
  String trainingExerciseProgress(String name, int set);

  /// No description provided for @trainingSetExercising.
  ///
  /// In zh, this message translates to:
  /// **'第 {set} 组 · 运动中'**
  String trainingSetExercising(int set);

  /// No description provided for @trainingExerciseRest.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 已完成{set}组 · 休息中'**
  String trainingExerciseRest(String name, int set);

  /// No description provided for @trainingSetRest.
  ///
  /// In zh, this message translates to:
  /// **'第 {set} 组 · 休息中'**
  String trainingSetRest(int set);

  /// No description provided for @trainingCompleted.
  ///
  /// In zh, this message translates to:
  /// **'训练完成'**
  String get trainingCompleted;

  /// No description provided for @trainingSetPaused.
  ///
  /// In zh, this message translates to:
  /// **'第 {set} 组 · 已暂停'**
  String trainingSetPaused(int set);

  /// No description provided for @trainingPlanReady.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 准备开始'**
  String trainingPlanReady(String name);

  /// No description provided for @trainingReady.
  ///
  /// In zh, this message translates to:
  /// **'准备开始'**
  String get trainingReady;

  /// No description provided for @trainingSetCount.
  ///
  /// In zh, this message translates to:
  /// **'{set} 组'**
  String trainingSetCount(int set);

  /// No description provided for @trainingStartExercise.
  ///
  /// In zh, this message translates to:
  /// **'开始运动'**
  String get trainingStartExercise;

  /// No description provided for @trainingRest.
  ///
  /// In zh, this message translates to:
  /// **'休息'**
  String get trainingRest;

  /// No description provided for @trainingContinue.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get trainingContinue;

  /// No description provided for @trainingSkipRest.
  ///
  /// In zh, this message translates to:
  /// **'跳过休息'**
  String get trainingSkipRest;

  /// No description provided for @trainingSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get trainingSave;

  /// No description provided for @trainingNoPlan.
  ///
  /// In zh, this message translates to:
  /// **'还没有计划，请先创建计划'**
  String get trainingNoPlan;

  /// No description provided for @trainingNoPlanAction.
  ///
  /// In zh, this message translates to:
  /// **'去创建'**
  String get trainingNoPlanAction;

  /// No description provided for @trainingPlanAction.
  ///
  /// In zh, this message translates to:
  /// **'选计划'**
  String get trainingPlanAction;

  /// No description provided for @trainingSelectPlan.
  ///
  /// In zh, this message translates to:
  /// **'选择训练计划'**
  String get trainingSelectPlan;

  /// No description provided for @trainingCancelPlan.
  ///
  /// In zh, this message translates to:
  /// **'取消计划'**
  String get trainingCancelPlan;

  /// No description provided for @trainingSwitchPlanTitle.
  ///
  /// In zh, this message translates to:
  /// **'结束当前训练？'**
  String get trainingSwitchPlanTitle;

  /// No description provided for @trainingSwitchPlanBody.
  ///
  /// In zh, this message translates to:
  /// **'正在训练中，开始新计划会结束并丢弃当前进度。'**
  String get trainingSwitchPlanBody;

  /// No description provided for @trainingSwitchPlanConfirm.
  ///
  /// In zh, this message translates to:
  /// **'结束并开始新计划'**
  String get trainingSwitchPlanConfirm;

  /// No description provided for @trainingTodayPlan.
  ///
  /// In zh, this message translates to:
  /// **'今日计划：{name}'**
  String trainingTodayPlan(String name);

  /// No description provided for @aiPrefsHint.
  ///
  /// In zh, this message translates to:
  /// **'想让 AI 更懂你？先完善训练偏好'**
  String get aiPrefsHint;

  /// No description provided for @aiPrefsHintAction.
  ///
  /// In zh, this message translates to:
  /// **'去设置'**
  String get aiPrefsHintAction;

  /// No description provided for @aiPrefsPrefilled.
  ///
  /// In zh, this message translates to:
  /// **'已从你的训练偏好预填'**
  String get aiPrefsPrefilled;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In zh, this message translates to:
  /// **'组间休息，交给倒计时'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Body.
  ///
  /// In zh, this message translates to:
  /// **'30/60/90/120 秒预设，到点通知提醒，专心举铁'**
  String get onboardingPage1Body;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In zh, this message translates to:
  /// **'按计划训练，不乱练'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Body.
  ///
  /// In zh, this message translates to:
  /// **'AI 一分钟生成计划，或手动创建，跟着动作与组数走'**
  String get onboardingPage2Body;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In zh, this message translates to:
  /// **'每组都算数'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Body.
  ///
  /// In zh, this message translates to:
  /// **'记录次数与重量，历史与统计看见你的进步'**
  String get onboardingPage3Body;

  /// No description provided for @onboardingSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get onboardingNext;

  /// No description provided for @onboardingCta.
  ///
  /// In zh, this message translates to:
  /// **'去创建第一个计划'**
  String get onboardingCta;

  /// No description provided for @trainingPlanSummary.
  ///
  /// In zh, this message translates to:
  /// **'{exerciseCount}动作 · {totalSets}组'**
  String trainingPlanSummary(int exerciseCount, int totalSets);

  /// No description provided for @trainingSavedDetail.
  ///
  /// In zh, this message translates to:
  /// **'训练已保存：{sets}组，总时长 {duration}'**
  String trainingSavedDetail(int sets, String duration);

  /// No description provided for @trainingSavedCompleted.
  ///
  /// In zh, this message translates to:
  /// **'训练已保存：完成{sets}组，总时长 {duration}'**
  String trainingSavedCompleted(int sets, String duration);

  /// No description provided for @notifNextSet.
  ///
  /// In zh, this message translates to:
  /// **'准备开始下一组！'**
  String get notifNextSet;

  /// No description provided for @notifRestDone.
  ///
  /// In zh, this message translates to:
  /// **'休息结束！'**
  String get notifRestDone;

  /// No description provided for @soundDefault.
  ///
  /// In zh, this message translates to:
  /// **'默认'**
  String get soundDefault;

  /// No description provided for @soundBeep.
  ///
  /// In zh, this message translates to:
  /// **'哔声'**
  String get soundBeep;

  /// No description provided for @soundRing.
  ///
  /// In zh, this message translates to:
  /// **'铃声'**
  String get soundRing;

  /// No description provided for @soundChime.
  ///
  /// In zh, this message translates to:
  /// **'钟声'**
  String get soundChime;

  /// No description provided for @soundWhistle.
  ///
  /// In zh, this message translates to:
  /// **'哨声'**
  String get soundWhistle;

  /// No description provided for @recReps.
  ///
  /// In zh, this message translates to:
  /// **'次数'**
  String get recReps;

  /// No description provided for @recSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get recSkip;

  /// No description provided for @recSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get recSave;

  /// No description provided for @recWeightKg.
  ///
  /// In zh, this message translates to:
  /// **'重量 (kg)'**
  String get recWeightKg;

  /// No description provided for @recAddedWeightKg.
  ///
  /// In zh, this message translates to:
  /// **'附加重量 (kg)'**
  String get recAddedWeightKg;

  /// No description provided for @recBodyweightOnly.
  ///
  /// In zh, this message translates to:
  /// **'0 = 纯自重'**
  String get recBodyweightOnly;

  /// No description provided for @recInvalidInput.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的重量和次数'**
  String get recInvalidInput;

  /// No description provided for @recRecordData.
  ///
  /// In zh, this message translates to:
  /// **'记录训练数据'**
  String get recRecordData;

  /// No description provided for @recScrollHint.
  ///
  /// In zh, this message translates to:
  /// **'滚动选择次数，输入重量'**
  String get recScrollHint;

  /// No description provided for @recAdded.
  ///
  /// In zh, this message translates to:
  /// **'附加'**
  String get recAdded;

  /// No description provided for @calPrevMonth.
  ///
  /// In zh, this message translates to:
  /// **'上个月'**
  String get calPrevMonth;

  /// No description provided for @calNextMonth.
  ///
  /// In zh, this message translates to:
  /// **'下个月'**
  String get calNextMonth;

  /// No description provided for @oemSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'厂商后台管理'**
  String get oemSectionTitle;

  /// No description provided for @oemCardTitle.
  ///
  /// In zh, this message translates to:
  /// **'{name}手机省电管理'**
  String oemCardTitle(String name);

  /// No description provided for @oemExplanation.
  ///
  /// In zh, this message translates to:
  /// **'您的{name}手机有独立的省电管理，标准电池优化白名单可能不够。请点击下方按钮，在打开的设置页面中允许本应用自启动/后台运行。'**
  String oemExplanation(String name);

  /// No description provided for @oemFlowHint.
  ///
  /// In zh, this message translates to:
  /// **'提示：请先完成上方「允许后台活动」（标准白名单），再进行下方的厂商专属设置，两者配合才能确保后台计时正常。'**
  String get oemFlowHint;

  /// No description provided for @oemGoButton.
  ///
  /// In zh, this message translates to:
  /// **'前往{name}设置'**
  String oemGoButton(String name);

  /// No description provided for @oemDefaultInstruction.
  ///
  /// In zh, this message translates to:
  /// **'请在系统设置中允许本应用自启动和后台运行'**
  String get oemDefaultInstruction;

  /// No description provided for @unitMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{m}分钟'**
  String unitMinutes(int m);

  /// No description provided for @unitMinutesSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{m}分{s}秒'**
  String unitMinutesSeconds(int m, int s);

  /// No description provided for @unitSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{s}秒'**
  String unitSeconds(int s);

  /// No description provided for @unitRepsRange.
  ///
  /// In zh, this message translates to:
  /// **'{min}-{max}次'**
  String unitRepsRange(int min, int max);

  /// No description provided for @levelBeginner.
  ///
  /// In zh, this message translates to:
  /// **'入门'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In zh, this message translates to:
  /// **'进阶'**
  String get levelIntermediate;

  /// No description provided for @levelExpert.
  ///
  /// In zh, this message translates to:
  /// **'高级'**
  String get levelExpert;

  /// No description provided for @equipmentBarbell.
  ///
  /// In zh, this message translates to:
  /// **'杠铃'**
  String get equipmentBarbell;

  /// No description provided for @equipmentDumbbell.
  ///
  /// In zh, this message translates to:
  /// **'哑铃'**
  String get equipmentDumbbell;

  /// No description provided for @equipmentBodyweight.
  ///
  /// In zh, this message translates to:
  /// **'自重'**
  String get equipmentBodyweight;

  /// No description provided for @equipmentCable.
  ///
  /// In zh, this message translates to:
  /// **'绳索'**
  String get equipmentCable;

  /// No description provided for @equipmentMachine.
  ///
  /// In zh, this message translates to:
  /// **'器械'**
  String get equipmentMachine;

  /// No description provided for @equipmentKettlebells.
  ///
  /// In zh, this message translates to:
  /// **'壶铃'**
  String get equipmentKettlebells;

  /// No description provided for @equipmentBands.
  ///
  /// In zh, this message translates to:
  /// **'弹力带'**
  String get equipmentBands;

  /// No description provided for @equipmentMedicineBall.
  ///
  /// In zh, this message translates to:
  /// **'药球'**
  String get equipmentMedicineBall;

  /// No description provided for @equipmentEzBarbell.
  ///
  /// In zh, this message translates to:
  /// **'曲杆杠铃'**
  String get equipmentEzBarbell;

  /// No description provided for @equipmentSmithMachine.
  ///
  /// In zh, this message translates to:
  /// **'史密斯机'**
  String get equipmentSmithMachine;

  /// No description provided for @errorGeneric.
  ///
  /// In zh, this message translates to:
  /// **'操作失败，请重试'**
  String get errorGeneric;

  /// 分享备份文件时的文本
  ///
  /// In zh, this message translates to:
  /// **'Veloce数据备份'**
  String get dataTransferShareText;

  /// Web 平台不支持导入时抛出的错误
  ///
  /// In zh, this message translates to:
  /// **'Web 平台暂不支持文件导入'**
  String get dataTransferWebUnsupported;

  /// 备份文件格式无效时抛出的错误
  ///
  /// In zh, this message translates to:
  /// **'无效的备份文件格式'**
  String get dataTransferInvalidFormat;

  /// AI 提示词中的输出格式说明（第一部分设计思路 + 第二部分 JSON）
  ///
  /// In zh, this message translates to:
  /// **'请按以下两部分输出你的回复：\n\n**第一部分：计划设计说明**\n\n详细说明你为什么这样设计这个训练计划，包括：\n- 分化方式的选择理由（如推/拉/腿、上下肢、全身等，结合我的训练频率 {frequency} 天/周）\n- 每个训练日的动作选择逻辑（为什么选这些动作，复合/孤立的搭配原则）\n- 容量分配依据（每个肌群每周的训练组数，如何匹配我的目标 {goal}）\n- 与我的经验水平 {experience} 和器材条件 {equipment} 的适配考虑\n\n**第二部分：训练计划 JSON**\n\n在分析之后，用 ```json 代码块提供结构化训练计划：'**
  String aiPromptOutputInstructions(
    int frequency,
    String goal,
    String experience,
    String equipment,
  );

  /// AI 提示词的结尾指令
  ///
  /// In zh, this message translates to:
  /// **'请根据以上信息（训练频率 {frequency} 天/周），先解释你的设计思路，然后生成训练计划。'**
  String aiPromptClosing(int frequency);

  /// No description provided for @dialogSetTitle.
  ///
  /// In zh, this message translates to:
  /// **'第{set}组'**
  String dialogSetTitle(int set);

  /// No description provided for @dialogSetTitleWithName.
  ///
  /// In zh, this message translates to:
  /// **'第{set}组 - {name}'**
  String dialogSetTitleWithName(int set, String name);

  /// No description provided for @repsWithValue.
  ///
  /// In zh, this message translates to:
  /// **'{reps} 次'**
  String repsWithValue(int reps);

  /// No description provided for @bodyweightReference.
  ///
  /// In zh, this message translates to:
  /// **'体重 {bw}kg × {pct}% = {result}kg'**
  String bodyweightReference(String bw, String pct, String result);

  /// No description provided for @trainingSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败: {error}'**
  String trainingSaveFailed(String error);

  /// No description provided for @trainingSaveFailedDb.
  ///
  /// In zh, this message translates to:
  /// **'数据库错误，请重启应用后重试'**
  String get trainingSaveFailedDb;

  /// No description provided for @trainingSaveFailedStorage.
  ///
  /// In zh, this message translates to:
  /// **'存储空间不足，请清理后重试'**
  String get trainingSaveFailedStorage;

  /// No description provided for @trainingSaveFailedGeneric.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请重试'**
  String get trainingSaveFailedGeneric;

  /// No description provided for @calDayHasPlan.
  ///
  /// In zh, this message translates to:
  /// **'有训练计划'**
  String get calDayHasPlan;

  /// No description provided for @calDayToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get calDayToday;

  /// No description provided for @calDaySelected.
  ///
  /// In zh, this message translates to:
  /// **'已选中'**
  String get calDaySelected;

  /// No description provided for @calDaySemantics.
  ///
  /// In zh, this message translates to:
  /// **'{date}，{plan}{today}{selected}'**
  String calDaySemantics(
    String date,
    String plan,
    String today,
    String selected,
  );

  /// No description provided for @widgetSearchExercise.
  ///
  /// In zh, this message translates to:
  /// **'搜索动作'**
  String get widgetSearchExercise;

  /// No description provided for @widgetClearSearch.
  ///
  /// In zh, this message translates to:
  /// **'清除搜索'**
  String get widgetClearSearch;

  /// No description provided for @widgetAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get widgetAll;

  /// No description provided for @widgetNoExerciseFound.
  ///
  /// In zh, this message translates to:
  /// **'没有找到动作'**
  String get widgetNoExerciseFound;

  /// No description provided for @widgetSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 个动作'**
  String widgetSelectedCount(int count);

  /// No description provided for @widgetClearAll.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get widgetClearAll;

  /// No description provided for @widgetSetsSuffix.
  ///
  /// In zh, this message translates to:
  /// **'{n}组'**
  String widgetSetsSuffix(int n);

  /// No description provided for @widgetPlanExercisesCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个动作'**
  String widgetPlanExercisesCount(int n);

  /// No description provided for @widgetPlanSetsCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 组'**
  String widgetPlanSetsCount(int n);

  /// No description provided for @widgetPlanDuration.
  ///
  /// In zh, this message translates to:
  /// **'~{n} 分钟'**
  String widgetPlanDuration(int n);

  /// No description provided for @widgetPlanSummaryShort.
  ///
  /// In zh, this message translates to:
  /// **'{exerciseCount}动作 · {totalSets}组'**
  String widgetPlanSummaryShort(int exerciseCount, int totalSets);

  /// No description provided for @widgetCurrentExercise.
  ///
  /// In zh, this message translates to:
  /// **'当前：{name} 第{set}/{total}组'**
  String widgetCurrentExercise(String name, int set, int total);

  /// No description provided for @widgetExerciseProgressHeader.
  ///
  /// In zh, this message translates to:
  /// **'{plan} · {exercise} 第{set}组'**
  String widgetExerciseProgressHeader(String plan, String exercise, int set);

  /// No description provided for @widgetNoDetail.
  ///
  /// In zh, this message translates to:
  /// **'{name} (无详情)'**
  String widgetNoDetail(String name);

  /// No description provided for @widgetSwitchNextExercise.
  ///
  /// In zh, this message translates to:
  /// **'切换下一动作'**
  String get widgetSwitchNextExercise;

  /// No description provided for @widgetEmptyPlanTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有计划'**
  String get widgetEmptyPlanTitle;

  /// No description provided for @widgetEmptyPlanSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'点击创建你的第一个训练计划'**
  String get widgetEmptyPlanSubtitle;

  /// No description provided for @widgetProgressSummary.
  ///
  /// In zh, this message translates to:
  /// **'{name} · {current}/{total}组'**
  String widgetProgressSummary(String name, int current, int total);

  /// No description provided for @widgetProgressSummaryReps.
  ///
  /// In zh, this message translates to:
  /// **'{name} · {current}/{total}组 · {reps}次/组'**
  String widgetProgressSummaryReps(
    String name,
    int current,
    int total,
    int reps,
  );

  /// No description provided for @widgetSelectMuscleTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择训练部位'**
  String get widgetSelectMuscleTitle;

  /// No description provided for @widgetNoDailyData.
  ///
  /// In zh, this message translates to:
  /// **'暂无每日训练量数据'**
  String get widgetNoDailyData;

  /// No description provided for @widgetTrainingComplete.
  ///
  /// In zh, this message translates to:
  /// **'训练完成'**
  String get widgetTrainingComplete;

  /// No description provided for @widgetImageLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片加载失败'**
  String get widgetImageLoadFailed;

  /// No description provided for @widgetTapToClose.
  ///
  /// In zh, this message translates to:
  /// **'点击任意位置关闭'**
  String get widgetTapToClose;

  /// No description provided for @widgetClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get widgetClose;

  /// No description provided for @widgetSetRestDuration.
  ///
  /// In zh, this message translates to:
  /// **'设置休息时长'**
  String get widgetSetRestDuration;

  /// No description provided for @widgetRestMinDuration.
  ///
  /// In zh, this message translates to:
  /// **'休息时长至少需要10秒'**
  String get widgetRestMinDuration;

  /// No description provided for @widgetMinuteSuffix.
  ///
  /// In zh, this message translates to:
  /// **'分'**
  String get widgetMinuteSuffix;

  /// No description provided for @widgetSecondSuffix.
  ///
  /// In zh, this message translates to:
  /// **'秒'**
  String get widgetSecondSuffix;

  /// No description provided for @widgetCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get widgetCancel;

  /// No description provided for @widgetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get widgetConfirm;

  /// No description provided for @widgetSelectedDuration.
  ///
  /// In zh, this message translates to:
  /// **'已选择: {duration}'**
  String widgetSelectedDuration(String duration);

  /// No description provided for @widgetConfirmButton.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get widgetConfirmButton;

  /// No description provided for @widgetSearchExerciseHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索动作...'**
  String get widgetSearchExerciseHint;

  /// No description provided for @widgetInvolvedMuscles.
  ///
  /// In zh, this message translates to:
  /// **'涉及部位'**
  String get widgetInvolvedMuscles;

  /// No description provided for @widgetRemoveFromPlan.
  ///
  /// In zh, this message translates to:
  /// **'从计划中移除'**
  String get widgetRemoveFromPlan;

  /// No description provided for @widgetAddToPlan.
  ///
  /// In zh, this message translates to:
  /// **'添加到计划'**
  String get widgetAddToPlan;

  /// No description provided for @widgetImageStepIndicator.
  ///
  /// In zh, this message translates to:
  /// **'第 {current} 步 / 共 {total} 步'**
  String widgetImageStepIndicator(int current, int total);

  /// No description provided for @widgetExerciseInstructions.
  ///
  /// In zh, this message translates to:
  /// **'动作指导'**
  String get widgetExerciseInstructions;

  /// No description provided for @widgetRecommendedConfig.
  ///
  /// In zh, this message translates to:
  /// **'推荐配置'**
  String get widgetRecommendedConfig;

  /// No description provided for @widgetRecommendedSets.
  ///
  /// In zh, this message translates to:
  /// **'推荐组数'**
  String get widgetRecommendedSets;

  /// No description provided for @widgetRecommendedSetsValue.
  ///
  /// In zh, this message translates to:
  /// **'{n} 组'**
  String widgetRecommendedSetsValue(int n);

  /// No description provided for @widgetRepsRangeLabel.
  ///
  /// In zh, this message translates to:
  /// **'次数范围'**
  String get widgetRepsRangeLabel;

  /// No description provided for @widgetRestLabel.
  ///
  /// In zh, this message translates to:
  /// **'组间休息'**
  String get widgetRestLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsDarkMode.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get settingsDarkMode;

  /// No description provided for @settingsTheme.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get settingsTheme;

  /// No description provided for @settingsSelectTheme.
  ///
  /// In zh, this message translates to:
  /// **'选择主题'**
  String get settingsSelectTheme;

  /// No description provided for @settingsNotificationSection.
  ///
  /// In zh, this message translates to:
  /// **'提醒与通知'**
  String get settingsNotificationSection;

  /// No description provided for @settingsEnableSound.
  ///
  /// In zh, this message translates to:
  /// **'启用声音'**
  String get settingsEnableSound;

  /// No description provided for @settingsNotificationRingtone.
  ///
  /// In zh, this message translates to:
  /// **'通知铃声'**
  String get settingsNotificationRingtone;

  /// No description provided for @settingsEnableVibration.
  ///
  /// In zh, this message translates to:
  /// **'启用振动'**
  String get settingsEnableVibration;

  /// No description provided for @settingsDetailedRecording.
  ///
  /// In zh, this message translates to:
  /// **'详细记录模式'**
  String get settingsDetailedRecording;

  /// No description provided for @settingsDetailedRecordingDesc.
  ///
  /// In zh, this message translates to:
  /// **'保存计划训练时，弹窗批量核对每组的次数与重量'**
  String get settingsDetailedRecordingDesc;

  /// No description provided for @settingsSelectRingtone.
  ///
  /// In zh, this message translates to:
  /// **'选择铃声'**
  String get settingsSelectRingtone;

  /// No description provided for @settingsClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get settingsClose;

  /// No description provided for @settingsCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get settingsCancel;

  /// No description provided for @settingsClear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get settingsClear;

  /// No description provided for @settingsCustomMessageDefault.
  ///
  /// In zh, this message translates to:
  /// **'准备开始下一组！'**
  String get settingsCustomMessageDefault;

  /// No description provided for @settingsCustomMessageSection.
  ///
  /// In zh, this message translates to:
  /// **'自定义提醒消息'**
  String get settingsCustomMessageSection;

  /// No description provided for @settingsCustomMessageHint.
  ///
  /// In zh, this message translates to:
  /// **'输入提醒消息'**
  String get settingsCustomMessageHint;

  /// No description provided for @settingsBackgroundSection.
  ///
  /// In zh, this message translates to:
  /// **'后台运行'**
  String get settingsBackgroundSection;

  /// No description provided for @settingsAllowBackground.
  ///
  /// In zh, this message translates to:
  /// **'允许后台活动'**
  String get settingsAllowBackground;

  /// No description provided for @settingsBackgroundAllowed.
  ///
  /// In zh, this message translates to:
  /// **'已允许，计时器可在后台正常运行'**
  String get settingsBackgroundAllowed;

  /// No description provided for @settingsBackgroundNotAllowed.
  ///
  /// In zh, this message translates to:
  /// **'未允许，后台计时器可能被系统暂停'**
  String get settingsBackgroundNotAllowed;

  /// No description provided for @settingsBackgroundHint.
  ///
  /// In zh, this message translates to:
  /// **'点击上方选项，在弹出的系统对话框中选择\"允许\"，以确保计时器在后台正常运行'**
  String get settingsBackgroundHint;

  /// No description provided for @settingsDataSection.
  ///
  /// In zh, this message translates to:
  /// **'数据与后台'**
  String get settingsDataSection;

  /// No description provided for @settingsExportData.
  ///
  /// In zh, this message translates to:
  /// **'导出数据'**
  String get settingsExportData;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'导出全部训练记录、计划等数据为文件'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsImportData.
  ///
  /// In zh, this message translates to:
  /// **'导入数据'**
  String get settingsImportData;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'从备份文件恢复全部数据（会覆盖现有数据）'**
  String get settingsImportSubtitle;

  /// No description provided for @settingsClearHistory.
  ///
  /// In zh, this message translates to:
  /// **'清除所有历史记录'**
  String get settingsClearHistory;

  /// No description provided for @settingsClearHistoryConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认清除'**
  String get settingsClearHistoryConfirmTitle;

  /// No description provided for @settingsClearHistoryConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'确定要清除所有历史记录吗？此操作不可撤销。'**
  String get settingsClearHistoryConfirmBody;

  /// No description provided for @settingsHistoryCleared.
  ///
  /// In zh, this message translates to:
  /// **'历史记录已清除'**
  String get settingsHistoryCleared;

  /// No description provided for @settingsExport.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get settingsExport;

  /// No description provided for @settingsExportConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'将导出全部训练记录、计划、练习等数据。\n\n文件会保存到手机 Downloads 目录，同时弹出分享面板。'**
  String get settingsExportConfirmBody;

  /// No description provided for @settingsExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败: {error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsImportConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get settingsImportConfirmTitle;

  /// No description provided for @settingsImportConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 导入将覆盖现有全部数据！\n\n将恢复来自：\n{source}'**
  String settingsImportConfirmBody(String source);

  /// No description provided for @settingsConfirmImport.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get settingsConfirmImport;

  /// No description provided for @settingsImportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'导入成功，共恢复 {count} 条记录'**
  String settingsImportSuccess(int count);

  /// No description provided for @settingsImportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败: {error}'**
  String settingsImportFailed(String error);

  /// No description provided for @settingsFoundLocalBackups.
  ///
  /// In zh, this message translates to:
  /// **'发现本地备份'**
  String get settingsFoundLocalBackups;

  /// No description provided for @settingsSelectManually.
  ///
  /// In zh, this message translates to:
  /// **'手动选择文件'**
  String get settingsSelectManually;

  /// No description provided for @settingsSelectManuallySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'从其他位置选择 JSON 备份文件'**
  String get settingsSelectManuallySubtitle;

  /// No description provided for @settingsAiPreferencesSection.
  ///
  /// In zh, this message translates to:
  /// **'AI 训练偏好'**
  String get settingsAiPreferencesSection;

  /// No description provided for @settingsTrainingPreferences.
  ///
  /// In zh, this message translates to:
  /// **'训练偏好'**
  String get settingsTrainingPreferences;

  /// No description provided for @settingsTrainingPreferencesSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'设置训练目标、经验水平等，AI功能将自动读取'**
  String get settingsTrainingPreferencesSubtitle;

  /// No description provided for @settingsAboutSection.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get settingsAboutSection;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'查看本应用的隐私政策'**
  String get settingsPrivacyPolicySubtitle;

  /// No description provided for @settingsVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get settingsVersion;

  /// No description provided for @settingsBackupPrefix.
  ///
  /// In zh, this message translates to:
  /// **'备份'**
  String get settingsBackupPrefix;

  /// No description provided for @settingsVersionLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中…'**
  String get settingsVersionLoading;

  /// No description provided for @settingsDeveloper.
  ///
  /// In zh, this message translates to:
  /// **'开发者'**
  String get settingsDeveloper;

  /// No description provided for @settingsDeveloperName.
  ///
  /// In zh, this message translates to:
  /// **'Leo'**
  String get settingsDeveloperName;

  /// No description provided for @settingsContactEmail.
  ///
  /// In zh, this message translates to:
  /// **'联系邮箱'**
  String get settingsContactEmail;

  /// No description provided for @settingsEmailCopied.
  ///
  /// In zh, this message translates to:
  /// **'邮箱已复制'**
  String get settingsEmailCopied;

  /// No description provided for @settingsGitHub.
  ///
  /// In zh, this message translates to:
  /// **'GitHub'**
  String get settingsGitHub;

  /// No description provided for @settingsGitHubName.
  ///
  /// In zh, this message translates to:
  /// **'yhe39658-sudo\nhttps://github.com/yhe39658-sudo/veloce'**
  String get settingsGitHubName;

  /// No description provided for @settingsGitHubCopied.
  ///
  /// In zh, this message translates to:
  /// **'GitHub 链接已复制'**
  String get settingsGitHubCopied;

  /// No description provided for @settingsBasedOn.
  ///
  /// In zh, this message translates to:
  /// **'基于 Kaiji-Z/workout-timer 二次开发（MIT 许可）\n原仓库：https://github.com/Kaiji-Z/workout-timer'**
  String get settingsBasedOn;

  /// No description provided for @settingsOpenSourceCredit.
  ///
  /// In zh, this message translates to:
  /// **'开源致谢'**
  String get settingsOpenSourceCredit;

  /// No description provided for @settingsPrivacyHeadline.
  ///
  /// In zh, this message translates to:
  /// **'Veloce 不收集、不上传你的个人信息。你的健康资料、饮食记录、训练数据和 GPS 轨迹只保存在这台设备上。'**
  String get settingsPrivacyHeadline;

  /// No description provided for @settingsPrivacyDataStorage.
  ///
  /// In zh, this message translates to:
  /// **'数据存储'**
  String get settingsPrivacyDataStorage;

  /// No description provided for @settingsPrivacyDataStorageBody.
  ///
  /// In zh, this message translates to:
  /// **'你的训练记录、训练计划、日历安排、个人健康资料（年龄、身高、体重、伤病情况）、饮食记录、每日签到、跑步 GPS 轨迹以及应用设置都只保存在本机（SQLite 数据库与本地偏好存储），不上传到任何服务器，也不需要注册账号。清除应用数据或卸载应用将彻底删除这些本地数据。'**
  String get settingsPrivacyDataStorageBody;

  /// No description provided for @settingsPrivacyPermissions.
  ///
  /// In zh, this message translates to:
  /// **'设备权限'**
  String get settingsPrivacyPermissions;

  /// No description provided for @settingsPrivacyPermNotifications.
  ///
  /// In zh, this message translates to:
  /// **'• 通知（POST_NOTIFICATIONS）：用于休息结束提醒与空闲提醒；仅在点击「开始运动」时申请，拒绝不影响基础计时'**
  String get settingsPrivacyPermNotifications;

  /// No description provided for @settingsPrivacyPermExactAlarm.
  ///
  /// In zh, this message translates to:
  /// **'• 精确闹钟（SCHEDULE_EXACT_ALARM）：用于让健身提醒尽量准点触发；可在系统设置中授权，拒绝时提醒会以不精确时间送达'**
  String get settingsPrivacyPermExactAlarm;

  /// No description provided for @settingsPrivacyPermVibration.
  ///
  /// In zh, this message translates to:
  /// **'• 振动（VIBRATE）：用于休息结束时的振动提醒'**
  String get settingsPrivacyPermVibration;

  /// No description provided for @settingsPrivacyPermForegroundService.
  ///
  /// In zh, this message translates to:
  /// **'• 前台服务（FOREGROUND_SERVICE / FOREGROUND_SERVICE_SPECIAL_USE）：用于锁屏或后台运行时保持精确计时'**
  String get settingsPrivacyPermForegroundService;

  /// No description provided for @settingsPrivacyPermNetwork.
  ///
  /// In zh, this message translates to:
  /// **'• 网络（INTERNET）：仅用于按需加载开源健身动作示例图（CC0）和 OpenStreetMap 开源地图瓦片，核心训练功能可离线使用'**
  String get settingsPrivacyPermNetwork;

  /// No description provided for @settingsPrivacyPermBoot.
  ///
  /// In zh, this message translates to:
  /// **'• 开机启动（RECEIVE_BOOT_COMPLETED）：用于设备重启后恢复计时通知渠道，不用于后台静默拉活'**
  String get settingsPrivacyPermBoot;

  /// No description provided for @settingsPrivacyPermBatteryExempt.
  ///
  /// In zh, this message translates to:
  /// **'• 电池优化豁免（REQUEST_IGNORE_BATTERY_OPTIMIZATIONS）：由您在设置页主动开启，防止系统省电策略中断计时器'**
  String get settingsPrivacyPermBatteryExempt;

  /// No description provided for @settingsPrivacyThirdParty.
  ///
  /// In zh, this message translates to:
  /// **'第三方服务'**
  String get settingsPrivacyThirdParty;

  /// No description provided for @settingsPrivacyThirdPartyBody.
  ///
  /// In zh, this message translates to:
  /// **'本应用不集成任何第三方数据分析、广告、推送或统计追踪 SDK。显示地图时会向 OpenStreetMap 瓦片服务器请求当前地图图块（不会发送你的健康资料、饮食记录或 GPS 轨迹）；加载动作示例图会请求托管于 Gitee 的开源图片。其余开源组件均在本地运行。'**
  String get settingsPrivacyThirdPartyBody;

  /// No description provided for @settingsPrivacyFullPolicy.
  ///
  /// In zh, this message translates to:
  /// **'完整隐私政策与开源仓库：\nhttps://github.com/yhe39658-sudo/veloce'**
  String get settingsPrivacyFullPolicy;

  /// No description provided for @settingsPrivacyLinkCopied.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策链接已复制'**
  String get settingsPrivacyLinkCopied;

  /// No description provided for @settingsCopyLink.
  ///
  /// In zh, this message translates to:
  /// **'复制链接'**
  String get settingsCopyLink;

  /// No description provided for @privacyPolicyEffectiveDate.
  ///
  /// In zh, this message translates to:
  /// **'生效日期：2026年12月20日 · 版本：v1.3'**
  String get privacyPolicyEffectiveDate;

  /// No description provided for @privacyPolicyDataCollection.
  ///
  /// In zh, this message translates to:
  /// **'数据收集'**
  String get privacyPolicyDataCollection;

  /// No description provided for @privacyPolicyDataCollectionBody.
  ///
  /// In zh, this message translates to:
  /// **'Veloce 不收集、不上传你的个人信息，也无需注册账号。年龄、身高、体重、伤病备注等健康资料，以及饮食记录、训练记录、每日签到和跑步 GPS 轨迹，均由你在应用内填写或由设备生成，只保存在本机；我们不会把它们发送到任何服务器，也不用于广告或行为追踪。'**
  String get privacyPolicyDataCollectionBody;

  /// No description provided for @privacyPolicyChildren.
  ///
  /// In zh, this message translates to:
  /// **'儿童隐私'**
  String get privacyPolicyChildren;

  /// No description provided for @privacyPolicyChildrenBody.
  ///
  /// In zh, this message translates to:
  /// **'Veloce 适合所有年龄段使用。我们不收集、不上传任何用户（包括儿童与未成年人）的个人信息；健康资料、饮食记录与训练数据同样只保存在本机。'**
  String get privacyPolicyChildrenBody;

  /// No description provided for @privacyPolicyExport.
  ///
  /// In zh, this message translates to:
  /// **'数据导出'**
  String get privacyPolicyExport;

  /// No description provided for @privacyPolicyExportBody.
  ///
  /// In zh, this message translates to:
  /// **'你可以随时通过「设置 → 导出数据」导出本机的训练、饮食、跑步等数据（JSON 格式），也可在历史记录页导出 Markdown 格式训练记录，对数据拥有完全控制权。'**
  String get privacyPolicyExportBody;

  /// No description provided for @privacyPolicyRights.
  ///
  /// In zh, this message translates to:
  /// **'您的权利'**
  String get privacyPolicyRights;

  /// No description provided for @privacyPolicyRightsBody.
  ///
  /// In zh, this message translates to:
  /// **'您可随时在应用内查阅、编辑、导出或删除全部本地训练数据，卸载应用即可彻底清除（无账号系统，无需注销）。您也可随时在「设置 → 隐私政策」页面底部撤回同意，撤回不会删除已保存的本地数据。如通过联系邮箱提出咨询或投诉，我们将在 15 个工作日内核查回复。'**
  String get privacyPolicyRightsBody;

  /// No description provided for @privacyPolicyChanges.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策的变更'**
  String get privacyPolicyChanges;

  /// No description provided for @privacyPolicyChangesBody.
  ///
  /// In zh, this message translates to:
  /// **'如本政策发生变更，我们将在应用内和线上页面同步更新并标注更新日期；若涉及权限或数据处理规则的重大变更，将在启动时重新征得您的明确同意。'**
  String get privacyPolicyChangesBody;

  /// No description provided for @privacyPolicyDeveloper.
  ///
  /// In zh, this message translates to:
  /// **'开发者与联系方式'**
  String get privacyPolicyDeveloper;

  /// No description provided for @privacyPolicyDeveloperBody.
  ///
  /// In zh, this message translates to:
  /// **'开发者：Leo\n联系邮箱：yhe39658@gmail.com\n开源仓库：https://github.com/yhe39658-sudo/veloce\n基于 Kaiji-Z/workout-timer 二次开发（MIT 许可），原仓库：https://github.com/Kaiji-Z/workout-timer'**
  String get privacyPolicyDeveloperBody;

  /// No description provided for @privacyConsentTitle.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策提示'**
  String get privacyConsentTitle;

  /// No description provided for @privacyConsentIntro.
  ///
  /// In zh, this message translates to:
  /// **'欢迎使用 Veloce。使用前请先阅读以下要点：'**
  String get privacyConsentIntro;

  /// No description provided for @privacyConsentBulletOffline.
  ///
  /// In zh, this message translates to:
  /// **'• 训练记录、健康资料（年龄/身高/体重/伤病）、饮食记录和 GPS 跑步轨迹都只保存在你的设备本机，不上传，也不收集到任何服务器。'**
  String get privacyConsentBulletOffline;

  /// No description provided for @privacyConsentBulletNoSdk.
  ///
  /// In zh, this message translates to:
  /// **'• 不集成任何第三方统计、广告或追踪 SDK。'**
  String get privacyConsentBulletNoSdk;

  /// No description provided for @privacyConsentBulletPermissions.
  ///
  /// In zh, this message translates to:
  /// **'• 通知、定位与后台保活权限仅在需要时由你触发申请（如开始跑步/设置提醒），拒绝不影响基础计时与本地数据。'**
  String get privacyConsentBulletPermissions;

  /// No description provided for @privacyConsentReadSentence.
  ///
  /// In zh, this message translates to:
  /// **'请仔细阅读完整版《隐私政策》，点击「同意」即表示您已阅读并同意全部条款。'**
  String get privacyConsentReadSentence;

  /// No description provided for @privacyConsentReadButton.
  ///
  /// In zh, this message translates to:
  /// **'查看隐私政策全文'**
  String get privacyConsentReadButton;

  /// No description provided for @privacyConsentAgree.
  ///
  /// In zh, this message translates to:
  /// **'同意'**
  String get privacyConsentAgree;

  /// No description provided for @privacyConsentDecline.
  ///
  /// In zh, this message translates to:
  /// **'不同意'**
  String get privacyConsentDecline;

  /// No description provided for @privacyPolicyWithdraw.
  ///
  /// In zh, this message translates to:
  /// **'撤回同意'**
  String get privacyPolicyWithdraw;

  /// No description provided for @privacyPolicyWithdrawTitle.
  ///
  /// In zh, this message translates to:
  /// **'撤回隐私政策同意'**
  String get privacyPolicyWithdrawTitle;

  /// No description provided for @privacyPolicyWithdrawBody.
  ///
  /// In zh, this message translates to:
  /// **'撤回后将重新弹出隐私政策确认窗口，再次同意前无法继续使用本应用。您已保存在本地的训练数据不会被删除。'**
  String get privacyPolicyWithdrawBody;

  /// No description provided for @privacyPolicyWithdrawConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认撤回'**
  String get privacyPolicyWithdrawConfirm;

  /// No description provided for @settingsLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get settingsLanguageZh;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @brandHuawei.
  ///
  /// In zh, this message translates to:
  /// **'华为'**
  String get brandHuawei;

  /// No description provided for @brandHonor.
  ///
  /// In zh, this message translates to:
  /// **'荣耀'**
  String get brandHonor;

  /// No description provided for @brandXiaomi.
  ///
  /// In zh, this message translates to:
  /// **'小米'**
  String get brandXiaomi;

  /// No description provided for @brandOppo.
  ///
  /// In zh, this message translates to:
  /// **'OPPO'**
  String get brandOppo;

  /// No description provided for @brandVivo.
  ///
  /// In zh, this message translates to:
  /// **'vivo'**
  String get brandVivo;

  /// No description provided for @brandMeizu.
  ///
  /// In zh, this message translates to:
  /// **'魅族'**
  String get brandMeizu;

  /// No description provided for @brandSamsung.
  ///
  /// In zh, this message translates to:
  /// **'三星'**
  String get brandSamsung;

  /// No description provided for @brandOneplus.
  ///
  /// In zh, this message translates to:
  /// **'一加'**
  String get brandOneplus;

  /// No description provided for @oemInstructionHuawei.
  ///
  /// In zh, this message translates to:
  /// **'在「应用启动管理」中找到Veloce，关闭「自动管理」，手动开启全部三个开关'**
  String get oemInstructionHuawei;

  /// No description provided for @oemInstructionHonor.
  ///
  /// In zh, this message translates to:
  /// **'在「应用启动管理」中找到Veloce，关闭「自动管理」，手动开启全部三个开关'**
  String get oemInstructionHonor;

  /// No description provided for @oemInstructionXiaomi.
  ///
  /// In zh, this message translates to:
  /// **'在「自启动管理」中找到Veloce，开启自启动开关。然后在「省电策略」中选择「无限制」'**
  String get oemInstructionXiaomi;

  /// No description provided for @oemInstructionOppo.
  ///
  /// In zh, this message translates to:
  /// **'在「自启动管理」中找到Veloce，允许自启动'**
  String get oemInstructionOppo;

  /// No description provided for @oemInstructionVivo.
  ///
  /// In zh, this message translates to:
  /// **'在「后台高耗电」或「自启动」中找到Veloce，允许后台运行'**
  String get oemInstructionVivo;

  /// No description provided for @oemInstructionMeizu.
  ///
  /// In zh, this message translates to:
  /// **'在「智能休眠」或「后台管理」中找到Veloce，允许后台运行'**
  String get oemInstructionMeizu;

  /// No description provided for @oemInstructionSamsung.
  ///
  /// In zh, this message translates to:
  /// **'在「电池」设置中找到Veloce，选择「不受限制」'**
  String get oemInstructionSamsung;

  /// No description provided for @oemInstructionOneplus.
  ///
  /// In zh, this message translates to:
  /// **'在「电池优化」高级设置中找到Veloce，选择「不优化」'**
  String get oemInstructionOneplus;

  /// No description provided for @prefTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练偏好'**
  String get prefTitle;

  /// No description provided for @prefCloseTooltip.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get prefCloseTooltip;

  /// No description provided for @prefSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'偏好保存失败，请重试'**
  String get prefSaveFailed;

  /// No description provided for @prefBodyWeightSection.
  ///
  /// In zh, this message translates to:
  /// **'体重'**
  String get prefBodyWeightSection;

  /// No description provided for @prefBodyWeightHint.
  ///
  /// In zh, this message translates to:
  /// **'用于计算徒手动作的训练容量（如引体向上、俯卧撑等）'**
  String get prefBodyWeightHint;

  /// No description provided for @prefBodyWeightPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'例如 70'**
  String get prefBodyWeightPlaceholder;

  /// No description provided for @prefGoalSection.
  ///
  /// In zh, this message translates to:
  /// **'训练目标'**
  String get prefGoalSection;

  /// No description provided for @prefGoalMuscleBuilding.
  ///
  /// In zh, this message translates to:
  /// **'增肌'**
  String get prefGoalMuscleBuilding;

  /// No description provided for @prefGoalFatLoss.
  ///
  /// In zh, this message translates to:
  /// **'减脂'**
  String get prefGoalFatLoss;

  /// No description provided for @prefGoalStrength.
  ///
  /// In zh, this message translates to:
  /// **'力量'**
  String get prefGoalStrength;

  /// No description provided for @prefGoalEndurance.
  ///
  /// In zh, this message translates to:
  /// **'耐力'**
  String get prefGoalEndurance;

  /// No description provided for @prefExperienceSection.
  ///
  /// In zh, this message translates to:
  /// **'经验水平'**
  String get prefExperienceSection;

  /// No description provided for @prefExperienceBeginner.
  ///
  /// In zh, this message translates to:
  /// **'初学者'**
  String get prefExperienceBeginner;

  /// No description provided for @prefExperienceIntermediate.
  ///
  /// In zh, this message translates to:
  /// **'中级'**
  String get prefExperienceIntermediate;

  /// No description provided for @prefExperienceAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'高级'**
  String get prefExperienceAdvanced;

  /// No description provided for @prefEquipmentSection.
  ///
  /// In zh, this message translates to:
  /// **'可用设备'**
  String get prefEquipmentSection;

  /// No description provided for @prefEquipmentGym.
  ///
  /// In zh, this message translates to:
  /// **'健身房'**
  String get prefEquipmentGym;

  /// No description provided for @prefEquipmentHomeDumbbell.
  ///
  /// In zh, this message translates to:
  /// **'家用哑铃'**
  String get prefEquipmentHomeDumbbell;

  /// No description provided for @prefEquipmentBodyweight.
  ///
  /// In zh, this message translates to:
  /// **'徒手'**
  String get prefEquipmentBodyweight;

  /// No description provided for @prefFrequencySection.
  ///
  /// In zh, this message translates to:
  /// **'每周频率'**
  String get prefFrequencySection;

  /// No description provided for @prefFrequencyDays.
  ///
  /// In zh, this message translates to:
  /// **'{count}天'**
  String prefFrequencyDays(int count);

  /// No description provided for @prefFocusAreaSection.
  ///
  /// In zh, this message translates to:
  /// **'重点部位'**
  String get prefFocusAreaSection;

  /// No description provided for @prefFocusAreaChest.
  ///
  /// In zh, this message translates to:
  /// **'胸部'**
  String get prefFocusAreaChest;

  /// No description provided for @prefFocusAreaBack.
  ///
  /// In zh, this message translates to:
  /// **'背部'**
  String get prefFocusAreaBack;

  /// No description provided for @prefFocusAreaShoulders.
  ///
  /// In zh, this message translates to:
  /// **'肩部'**
  String get prefFocusAreaShoulders;

  /// No description provided for @prefFocusAreaArms.
  ///
  /// In zh, this message translates to:
  /// **'手臂'**
  String get prefFocusAreaArms;

  /// No description provided for @prefFocusAreaLegs.
  ///
  /// In zh, this message translates to:
  /// **'腿部'**
  String get prefFocusAreaLegs;

  /// No description provided for @prefFocusAreaCore.
  ///
  /// In zh, this message translates to:
  /// **'核心'**
  String get prefFocusAreaCore;

  /// No description provided for @historyTitle.
  ///
  /// In zh, this message translates to:
  /// **'历史记录'**
  String get historyTitle;

  /// No description provided for @historyLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'加载失败'**
  String get historyLoadFailed;

  /// No description provided for @historyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无记录'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'完成一次训练后查看结果'**
  String get historyEmptyHint;

  /// No description provided for @historyClearConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'清除历史'**
  String get historyClearConfirmTitle;

  /// No description provided for @historyClearConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'确定要清除所有历史记录吗？'**
  String get historyClearConfirmBody;

  /// No description provided for @historyPlanMode.
  ///
  /// In zh, this message translates to:
  /// **'计划模式'**
  String get historyPlanMode;

  /// No description provided for @historyFreeWorkout.
  ///
  /// In zh, this message translates to:
  /// **'自由训练'**
  String get historyFreeWorkout;

  /// No description provided for @historyCompletedSets.
  ///
  /// In zh, this message translates to:
  /// **'已完成组数'**
  String get historyCompletedSets;

  /// No description provided for @historySetsSuffix.
  ///
  /// In zh, this message translates to:
  /// **'{count}组'**
  String historySetsSuffix(int count);

  /// No description provided for @historyExercisesSuffix.
  ///
  /// In zh, this message translates to:
  /// **'{count}动作'**
  String historyExercisesSuffix(int count);

  /// No description provided for @recDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练详情'**
  String get recDetailTitle;

  /// No description provided for @recDetailBackTooltip.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get recDetailBackTooltip;

  /// No description provided for @recDetailExercisesSection.
  ///
  /// In zh, this message translates to:
  /// **'动作详情'**
  String get recDetailExercisesSection;

  /// No description provided for @recDetailStatTotalSets.
  ///
  /// In zh, this message translates to:
  /// **'总组数'**
  String get recDetailStatTotalSets;

  /// No description provided for @recDetailStatExerciseCount.
  ///
  /// In zh, this message translates to:
  /// **'动作数'**
  String get recDetailStatExerciseCount;

  /// No description provided for @recDetailStatMuscles.
  ///
  /// In zh, this message translates to:
  /// **'训练部位'**
  String get recDetailStatMuscles;

  /// No description provided for @recDetailNone.
  ///
  /// In zh, this message translates to:
  /// **'无'**
  String get recDetailNone;

  /// No description provided for @recDetailAddSet.
  ///
  /// In zh, this message translates to:
  /// **'添加组'**
  String get recDetailAddSet;

  /// No description provided for @recDetailTotalVolume.
  ///
  /// In zh, this message translates to:
  /// **'总容量'**
  String get recDetailTotalVolume;

  /// No description provided for @recDetailAddDataPrompt.
  ///
  /// In zh, this message translates to:
  /// **'点击添加训练数据'**
  String get recDetailAddDataPrompt;

  /// No description provided for @recDetailSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get recDetailSaved;

  /// No description provided for @recDetailSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败: {error}'**
  String recDetailSaveFailed(String error);

  /// No description provided for @recDetailUnsavedTitle.
  ///
  /// In zh, this message translates to:
  /// **'保存更改？'**
  String get recDetailUnsavedTitle;

  /// No description provided for @recDetailUnsavedBody.
  ///
  /// In zh, this message translates to:
  /// **'你有未保存的更改，是否保存？'**
  String get recDetailUnsavedBody;

  /// No description provided for @recDetailDontSave.
  ///
  /// In zh, this message translates to:
  /// **'不保存'**
  String get recDetailDontSave;

  /// No description provided for @recDetailUnknownExercise.
  ///
  /// In zh, this message translates to:
  /// **'未知动作'**
  String get recDetailUnknownExercise;

  /// No description provided for @recDetailUnspecifiedMuscle.
  ///
  /// In zh, this message translates to:
  /// **'未指定'**
  String get recDetailUnspecifiedMuscle;

  /// No description provided for @recDetailDeleteButton.
  ///
  /// In zh, this message translates to:
  /// **'删除此记录'**
  String get recDetailDeleteButton;

  /// No description provided for @recDetailDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除记录'**
  String get recDetailDeleteTitle;

  /// No description provided for @recDetailDeleteBody.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除这条训练记录吗？此操作无法撤销。'**
  String get recDetailDeleteBody;

  /// No description provided for @recDetailDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get recDetailDeleted;

  /// No description provided for @recDetailDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败: {error}'**
  String recDetailDeleteFailed(String error);

  /// No description provided for @recDetailDeleteAction.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get recDetailDeleteAction;

  /// No description provided for @planTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练计划'**
  String get planTitle;

  /// No description provided for @planAiButton.
  ///
  /// In zh, this message translates to:
  /// **'AI训练计划'**
  String get planAiButton;

  /// No description provided for @planTodayPlans.
  ///
  /// In zh, this message translates to:
  /// **'今日计划'**
  String get planTodayPlans;

  /// No description provided for @plansForDate.
  ///
  /// In zh, this message translates to:
  /// **'{date} 的计划'**
  String plansForDate(String date);

  /// No description provided for @planAddButton.
  ///
  /// In zh, this message translates to:
  /// **'+ 添加'**
  String get planAddButton;

  /// No description provided for @planRemoveTitle.
  ///
  /// In zh, this message translates to:
  /// **'移除计划'**
  String get planRemoveTitle;

  /// No description provided for @planRemoveFromDateConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要从 {month}月{day}日 移除「{name}」吗？'**
  String planRemoveFromDateConfirm(int month, int day, String name);

  /// No description provided for @planRemoveAction.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get planRemoveAction;

  /// No description provided for @planRemovedToast.
  ///
  /// In zh, this message translates to:
  /// **'已从{month}月{day}日移除「{name}」'**
  String planRemovedToast(int month, int day, String name);

  /// No description provided for @planLibraryButton.
  ///
  /// In zh, this message translates to:
  /// **'📚 我的计划库'**
  String get planLibraryButton;

  /// No description provided for @planEmptyAddToday.
  ///
  /// In zh, this message translates to:
  /// **'添加今日计划'**
  String get planEmptyAddToday;

  /// No description provided for @planEmptyLibraryTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有任何计划'**
  String get planEmptyLibraryTitle;

  /// No description provided for @planEmptyLibraryBody.
  ///
  /// In zh, this message translates to:
  /// **'用 AI 一分钟生成，或自己动手创建'**
  String get planEmptyLibraryBody;

  /// No description provided for @planSelectToAddTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择计划添加到 {month}月{day}日'**
  String planSelectToAddTitle(int month, int day);

  /// No description provided for @planCreateNew.
  ///
  /// In zh, this message translates to:
  /// **'创建新计划'**
  String get planCreateNew;

  /// No description provided for @planLibraryTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的计划库'**
  String get planLibraryTitle;

  /// No description provided for @planEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get planEdit;

  /// No description provided for @planDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get planDelete;

  /// No description provided for @planAddedToDateToast.
  ///
  /// In zh, this message translates to:
  /// **'已将「{name}」添加到 {month}月{day}日'**
  String planAddedToDateToast(int month, int day, String name);

  /// No description provided for @planAddFailed.
  ///
  /// In zh, this message translates to:
  /// **'添加失败: {error}'**
  String planAddFailed(String error);

  /// No description provided for @planDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除计划'**
  String get planDeleteTitle;

  /// No description provided for @planDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除「{name}」吗？此操作无法撤销。'**
  String planDeleteConfirm(String name);

  /// No description provided for @planDeletedToast.
  ///
  /// In zh, this message translates to:
  /// **'已删除「{name}」'**
  String planDeletedToast(String name);

  /// No description provided for @planDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败: {error}'**
  String planDeleteFailed(String error);

  /// No description provided for @planDetailTargetMuscles.
  ///
  /// In zh, this message translates to:
  /// **'目标部位：{muscles}'**
  String planDetailTargetMuscles(String muscles);

  /// No description provided for @planDetailExerciseCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'个动作'**
  String get planDetailExerciseCountUnit;

  /// No description provided for @planDetailSetsUnit.
  ///
  /// In zh, this message translates to:
  /// **'组'**
  String get planDetailSetsUnit;

  /// No description provided for @planDetailMinutesUnit.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get planDetailMinutesUnit;

  /// No description provided for @planDetailExerciseList.
  ///
  /// In zh, this message translates to:
  /// **'动作列表'**
  String get planDetailExerciseList;

  /// No description provided for @planDetailNoDetailsSuffix.
  ///
  /// In zh, this message translates to:
  /// **'(无详情)'**
  String get planDetailNoDetailsSuffix;

  /// No description provided for @planDetailEffectiveSets.
  ///
  /// In zh, this message translates to:
  /// **'{count}组'**
  String planDetailEffectiveSets(int count);

  /// No description provided for @planDetailSetsReps.
  ///
  /// In zh, this message translates to:
  /// **'{sets}组 × {reps}次'**
  String planDetailSetsReps(int sets, int reps);

  /// No description provided for @planDetailWeeklyRepeat.
  ///
  /// In zh, this message translates to:
  /// **'每周{weekday}循环'**
  String planDetailWeeklyRepeat(String weekday);

  /// No description provided for @planDetailAddToCalendar.
  ///
  /// In zh, this message translates to:
  /// **'添加到日历'**
  String get planDetailAddToCalendar;

  /// No description provided for @planDetailStartTraining.
  ///
  /// In zh, this message translates to:
  /// **'开始训练'**
  String get planDetailStartTraining;

  /// No description provided for @exSelectTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择训练动作'**
  String get exSelectTitle;

  /// No description provided for @exFavoritesChip.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get exFavoritesChip;

  /// No description provided for @exSelectHint.
  ///
  /// In zh, this message translates to:
  /// **'点击动作卡片选择'**
  String get exSelectHint;

  /// No description provided for @equipmentAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get equipmentAll;

  /// No description provided for @aiCloseTooltip.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get aiCloseTooltip;

  /// No description provided for @aiTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 计划生成器'**
  String get aiTitle;

  /// No description provided for @aiPreviousStep.
  ///
  /// In zh, this message translates to:
  /// **'上一步'**
  String get aiPreviousStep;

  /// No description provided for @aiStepImportAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'导入分析'**
  String get aiStepImportAnalysis;

  /// No description provided for @aiStepPreviewImport.
  ///
  /// In zh, this message translates to:
  /// **'预览导入'**
  String get aiStepPreviewImport;

  /// No description provided for @aiStepProfile.
  ///
  /// In zh, this message translates to:
  /// **'个人资料'**
  String get aiStepProfile;

  /// No description provided for @aiStepGeneratePrompt.
  ///
  /// In zh, this message translates to:
  /// **'生成提示词'**
  String get aiStepGeneratePrompt;

  /// No description provided for @aiStepPasteJson.
  ///
  /// In zh, this message translates to:
  /// **'粘贴计划'**
  String get aiStepPasteJson;

  /// No description provided for @aiStepStartWeek.
  ///
  /// In zh, this message translates to:
  /// **'起始周'**
  String get aiStepStartWeek;

  /// No description provided for @aiTabNewPlan.
  ///
  /// In zh, this message translates to:
  /// **'新建计划'**
  String get aiTabNewPlan;

  /// No description provided for @aiTabImportAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'导入分析'**
  String get aiTabImportAnalysis;

  /// No description provided for @aiNewPlanHeading.
  ///
  /// In zh, this message translates to:
  /// **'个人训练资料'**
  String get aiNewPlanHeading;

  /// No description provided for @aiNewPlanSubheading.
  ///
  /// In zh, this message translates to:
  /// **'请回答以下问题，帮助AI生成最适合您的训练计划'**
  String get aiNewPlanSubheading;

  /// No description provided for @aiQuestionFrequency.
  ///
  /// In zh, this message translates to:
  /// **'每周训练频率'**
  String get aiQuestionFrequency;

  /// No description provided for @aiQuestionDuration.
  ///
  /// In zh, this message translates to:
  /// **'训练时长'**
  String get aiQuestionDuration;

  /// No description provided for @aiQuestionEquipment.
  ///
  /// In zh, this message translates to:
  /// **'设备可用性'**
  String get aiQuestionEquipment;

  /// No description provided for @aiDurationMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{count}分钟'**
  String aiDurationMinutes(int count);

  /// No description provided for @aiImportHeading.
  ///
  /// In zh, this message translates to:
  /// **'导入AI分析计划'**
  String get aiImportHeading;

  /// No description provided for @aiImportSubheading.
  ///
  /// In zh, this message translates to:
  /// **'把 AI 返回的计划文字或 JSON 粘贴到下方，预览后直接导入'**
  String get aiImportSubheading;

  /// No description provided for @aiJsonLabel.
  ///
  /// In zh, this message translates to:
  /// **'训练计划内容（文字或 JSON）'**
  String get aiJsonLabel;

  /// No description provided for @aiJsonHelper.
  ///
  /// In zh, this message translates to:
  /// **'可直接粘贴按天写的文字计划，也支持 JSON；本来就是 JSON 会直接识别'**
  String get aiJsonHelper;

  /// No description provided for @aiParsing.
  ///
  /// In zh, this message translates to:
  /// **'解析中...'**
  String get aiParsing;

  /// No description provided for @aiParseJson.
  ///
  /// In zh, this message translates to:
  /// **'解析并预览'**
  String get aiParseJson;

  /// No description provided for @aiErrorEmptyJson.
  ///
  /// In zh, this message translates to:
  /// **'请先粘贴训练计划文字或 JSON'**
  String get aiErrorEmptyJson;

  /// No description provided for @aiErrorInvalidJson.
  ///
  /// In zh, this message translates to:
  /// **'未能识别训练计划。可以粘贴 JSON，或按天写清动作、组数和次数（如：周一：卧推 4组×10次）。'**
  String get aiErrorInvalidJson;

  /// No description provided for @aiErrorParseFailed.
  ///
  /// In zh, this message translates to:
  /// **'计划解析失败: {error}'**
  String aiErrorParseFailed(String error);

  /// No description provided for @aiGeneratePromptHeading.
  ///
  /// In zh, this message translates to:
  /// **'生成AI提示词'**
  String get aiGeneratePromptHeading;

  /// No description provided for @aiGeneratePromptSubheading.
  ///
  /// In zh, this message translates to:
  /// **'设置开始日期并生成提示词，复制到AI应用获取训练计划'**
  String get aiGeneratePromptSubheading;

  /// No description provided for @aiStartDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'开始日期'**
  String get aiStartDateLabel;

  /// No description provided for @aiDateDisplay.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月{day}日'**
  String aiDateDisplay(int year, int month, int day);

  /// No description provided for @aiGeneratePromptButton.
  ///
  /// In zh, this message translates to:
  /// **'生成提示词'**
  String get aiGeneratePromptButton;

  /// No description provided for @aiGeneratedPromptLabel.
  ///
  /// In zh, this message translates to:
  /// **'生成的提示词'**
  String get aiGeneratedPromptLabel;

  /// No description provided for @aiCopyToClipboard.
  ///
  /// In zh, this message translates to:
  /// **'复制到剪贴板'**
  String get aiCopyToClipboard;

  /// No description provided for @aiCopyHint.
  ///
  /// In zh, this message translates to:
  /// **'将此提示词复制到豆包/千问等AI应用，获取JSON后返回粘贴'**
  String get aiCopyHint;

  /// No description provided for @aiCopiedToast.
  ///
  /// In zh, this message translates to:
  /// **'已复制到剪贴板'**
  String get aiCopiedToast;

  /// No description provided for @aiPasteJsonHeading.
  ///
  /// In zh, this message translates to:
  /// **'粘贴训练计划（文字或 JSON）'**
  String get aiPasteJsonHeading;

  /// No description provided for @aiPasteJsonSubheading.
  ///
  /// In zh, this message translates to:
  /// **'直接粘贴文字计划，或 AI 返回的 JSON'**
  String get aiPasteJsonSubheading;

  /// No description provided for @aiPreviewEmpty.
  ///
  /// In zh, this message translates to:
  /// **'请先解析JSON以预览训练计划'**
  String get aiPreviewEmpty;

  /// No description provided for @aiStartWeekHeading.
  ///
  /// In zh, this message translates to:
  /// **'选择起始周'**
  String get aiStartWeekHeading;

  /// No description provided for @aiStartWeekSubheading.
  ///
  /// In zh, this message translates to:
  /// **'计划将从你选的这周的周一开始，按 dayOfWeek 排程。'**
  String get aiStartWeekSubheading;

  /// No description provided for @aiStartWeekThisWeek.
  ///
  /// In zh, this message translates to:
  /// **'本周'**
  String get aiStartWeekThisWeek;

  /// No description provided for @aiStartWeekThisWeekDesc.
  ///
  /// In zh, this message translates to:
  /// **'从本周一开始（若今天不是周一，今天之前的动作会排到过去日期）'**
  String get aiStartWeekThisWeekDesc;

  /// No description provided for @aiStartWeekNextWeek.
  ///
  /// In zh, this message translates to:
  /// **'下周'**
  String get aiStartWeekNextWeek;

  /// No description provided for @aiStartWeekNextWeekDesc.
  ///
  /// In zh, this message translates to:
  /// **'从下周一开始'**
  String get aiStartWeekNextWeekDesc;

  /// No description provided for @aiPreviewHeading.
  ///
  /// In zh, this message translates to:
  /// **'预览训练计划'**
  String get aiPreviewHeading;

  /// No description provided for @aiPlanNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'计划名称: {name}'**
  String aiPlanNameLabel(String name);

  /// No description provided for @aiImporting.
  ///
  /// In zh, this message translates to:
  /// **'导入中...'**
  String get aiImporting;

  /// No description provided for @aiConfirmImport.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get aiConfirmImport;

  /// No description provided for @aiMatchSummary.
  ///
  /// In zh, this message translates to:
  /// **'匹配：{matched}个 ✅ | 待选：{candidates}个 ⚠️ | 未匹配：{unmatched}个'**
  String aiMatchSummary(int matched, int candidates, int unmatched);

  /// No description provided for @aiDayNameMon.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get aiDayNameMon;

  /// No description provided for @aiDayNameTue.
  ///
  /// In zh, this message translates to:
  /// **'周二'**
  String get aiDayNameTue;

  /// No description provided for @aiDayNameWed.
  ///
  /// In zh, this message translates to:
  /// **'周三'**
  String get aiDayNameWed;

  /// No description provided for @aiDayNameThu.
  ///
  /// In zh, this message translates to:
  /// **'周四'**
  String get aiDayNameThu;

  /// No description provided for @aiDayNameFri.
  ///
  /// In zh, this message translates to:
  /// **'周五'**
  String get aiDayNameFri;

  /// No description provided for @aiDayNameSat.
  ///
  /// In zh, this message translates to:
  /// **'周六'**
  String get aiDayNameSat;

  /// No description provided for @aiDayNameSun.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get aiDayNameSun;

  /// No description provided for @aiDayTitle.
  ///
  /// In zh, this message translates to:
  /// **'第{n}天 - {name}'**
  String aiDayTitle(int n, String name);

  /// No description provided for @aiRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日'**
  String get aiRestDay;

  /// No description provided for @aiExerciseCountSuffix.
  ///
  /// In zh, this message translates to:
  /// **'{count}个动作'**
  String aiExerciseCountSuffix(int count);

  /// No description provided for @aiTargetMusclesLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标肌群: {muscles}'**
  String aiTargetMusclesLabel(String muscles);

  /// No description provided for @aiCandidatesBadge.
  ///
  /// In zh, this message translates to:
  /// **'{count}个候选'**
  String aiCandidatesBadge(int count);

  /// No description provided for @aiOriginalLabel.
  ///
  /// In zh, this message translates to:
  /// **'原: {name}'**
  String aiOriginalLabel(String name);

  /// No description provided for @aiDecreaseSets.
  ///
  /// In zh, this message translates to:
  /// **'减少'**
  String get aiDecreaseSets;

  /// No description provided for @aiIncreaseSets.
  ///
  /// In zh, this message translates to:
  /// **'增加'**
  String get aiIncreaseSets;

  /// No description provided for @aiSetsUnit.
  ///
  /// In zh, this message translates to:
  /// **'组'**
  String get aiSetsUnit;

  /// No description provided for @aiSelectMatchTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择匹配的动作'**
  String get aiSelectMatchTitle;

  /// No description provided for @aiSelectMatchSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'AI生成的\"{name}\"有{count}个候选'**
  String aiSelectMatchSubtitle(String name, int count);

  /// No description provided for @aiKeepUnmatched.
  ///
  /// In zh, this message translates to:
  /// **'保持为\"无详情\"'**
  String get aiKeepUnmatched;

  /// No description provided for @aiImportConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get aiImportConfirmTitle;

  /// No description provided for @aiImportConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'确定要导入这个训练计划吗？计划将被添加到日历中。'**
  String get aiImportConfirmBody;

  /// No description provided for @aiImportSuccessToast.
  ///
  /// In zh, this message translates to:
  /// **'训练计划导入成功！'**
  String get aiImportSuccessToast;

  /// No description provided for @aiImportFailedToast.
  ///
  /// In zh, this message translates to:
  /// **'导入失败: {error}'**
  String aiImportFailedToast(String error);

  /// No description provided for @aiNextPreviewImport.
  ///
  /// In zh, this message translates to:
  /// **'下一步：预览导入'**
  String get aiNextPreviewImport;

  /// No description provided for @aiNextStartWeek.
  ///
  /// In zh, this message translates to:
  /// **'下一步：起始周'**
  String get aiNextStartWeek;

  /// No description provided for @aiComplete.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get aiComplete;

  /// No description provided for @aiNextGeneratePrompt.
  ///
  /// In zh, this message translates to:
  /// **'下一步：生成提示词'**
  String get aiNextGeneratePrompt;

  /// No description provided for @aiNextPasteJson.
  ///
  /// In zh, this message translates to:
  /// **'下一步：粘贴计划'**
  String get aiNextPasteJson;

  /// No description provided for @pfCloseTooltip.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get pfCloseTooltip;

  /// No description provided for @pfCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'创建计划'**
  String get pfCreateTitle;

  /// No description provided for @pfEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑计划'**
  String get pfEditTitle;

  /// No description provided for @pfStepSelectMuscle.
  ///
  /// In zh, this message translates to:
  /// **'选择部位'**
  String get pfStepSelectMuscle;

  /// No description provided for @pfStepSelectExercise.
  ///
  /// In zh, this message translates to:
  /// **'选择动作'**
  String get pfStepSelectExercise;

  /// No description provided for @pfStepConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认计划'**
  String get pfStepConfirm;

  /// No description provided for @pfSelectMuscleHeading.
  ///
  /// In zh, this message translates to:
  /// **'选择训练部位'**
  String get pfSelectMuscleHeading;

  /// No description provided for @pfSelectMuscleSubheading.
  ///
  /// In zh, this message translates to:
  /// **'选择计划要覆盖的肌肉部位（可多选）'**
  String get pfSelectMuscleSubheading;

  /// No description provided for @pfQuickSelect.
  ///
  /// In zh, this message translates to:
  /// **'快速选择'**
  String get pfQuickSelect;

  /// No description provided for @pfQuickUpper.
  ///
  /// In zh, this message translates to:
  /// **'上肢'**
  String get pfQuickUpper;

  /// No description provided for @pfQuickLower.
  ///
  /// In zh, this message translates to:
  /// **'下肢'**
  String get pfQuickLower;

  /// No description provided for @pfQuickFull.
  ///
  /// In zh, this message translates to:
  /// **'全身'**
  String get pfQuickFull;

  /// No description provided for @pfQuickRemovedToast.
  ///
  /// In zh, this message translates to:
  /// **'已移除：{muscles}'**
  String pfQuickRemovedToast(String muscles);

  /// No description provided for @pfQuickAddedToast.
  ///
  /// In zh, this message translates to:
  /// **'已添加：{muscles}'**
  String pfQuickAddedToast(String muscles);

  /// No description provided for @pfSelectExerciseHeading.
  ///
  /// In zh, this message translates to:
  /// **'选择训练动作'**
  String get pfSelectExerciseHeading;

  /// No description provided for @pfSelectedMusclesLine.
  ///
  /// In zh, this message translates to:
  /// **'已选部位：{muscles}'**
  String pfSelectedMusclesLine(String muscles);

  /// No description provided for @pfNotSelected.
  ///
  /// In zh, this message translates to:
  /// **'未选择'**
  String get pfNotSelected;

  /// No description provided for @pfSelectedExercisesHeading.
  ///
  /// In zh, this message translates to:
  /// **'已选动作'**
  String get pfSelectedExercisesHeading;

  /// No description provided for @pfClearSelectedTitle.
  ///
  /// In zh, this message translates to:
  /// **'清空已选动作？'**
  String get pfClearSelectedTitle;

  /// No description provided for @pfClearSelectedBody.
  ///
  /// In zh, this message translates to:
  /// **'确定要清空所有已选动作吗？此操作无法撤销。'**
  String get pfClearSelectedBody;

  /// No description provided for @pfNoDetailsSuffix.
  ///
  /// In zh, this message translates to:
  /// **'(无详情)'**
  String get pfNoDetailsSuffix;

  /// No description provided for @pfSetsSuffix.
  ///
  /// In zh, this message translates to:
  /// **'({count}组)'**
  String pfSetsSuffix(int count);

  /// No description provided for @pfContinueAdding.
  ///
  /// In zh, this message translates to:
  /// **'继续添加动作'**
  String get pfContinueAdding;

  /// No description provided for @pfSelectedCountLine.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 个动作'**
  String pfSelectedCountLine(int count);

  /// No description provided for @pfConfirmHeading.
  ///
  /// In zh, this message translates to:
  /// **'确认计划'**
  String get pfConfirmHeading;

  /// No description provided for @pfPlanNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'计划名称'**
  String get pfPlanNameLabel;

  /// No description provided for @pfPlanNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：上肢训练日'**
  String get pfPlanNameHint;

  /// No description provided for @pfSummaryHeading.
  ///
  /// In zh, this message translates to:
  /// **'计划摘要'**
  String get pfSummaryHeading;

  /// No description provided for @pfSummaryMuscles.
  ///
  /// In zh, this message translates to:
  /// **'训练部位'**
  String get pfSummaryMuscles;

  /// No description provided for @pfSummaryExerciseCount.
  ///
  /// In zh, this message translates to:
  /// **'动作数量'**
  String get pfSummaryExerciseCount;

  /// No description provided for @pfExerciseCountValue.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String pfExerciseCountValue(int count);

  /// No description provided for @pfSummaryTotalSets.
  ///
  /// In zh, this message translates to:
  /// **'总组数'**
  String get pfSummaryTotalSets;

  /// No description provided for @pfTotalSetsValue.
  ///
  /// In zh, this message translates to:
  /// **'{count} 组'**
  String pfTotalSetsValue(int count);

  /// No description provided for @pfSummaryDuration.
  ///
  /// In zh, this message translates to:
  /// **'预估时长'**
  String get pfSummaryDuration;

  /// No description provided for @pfDurationValue.
  ///
  /// In zh, this message translates to:
  /// **'~{count} 分钟'**
  String pfDurationValue(int count);

  /// No description provided for @pfDurationFootnote.
  ///
  /// In zh, this message translates to:
  /// **'※ 预估时长 = 总组数 × 2.5分钟（含休息）'**
  String get pfDurationFootnote;

  /// No description provided for @pfDefaultRestLabel.
  ///
  /// In zh, this message translates to:
  /// **'计划默认休息'**
  String get pfDefaultRestLabel;

  /// No description provided for @pfDefaultRestHint.
  ///
  /// In zh, this message translates to:
  /// **'未单独设置的动作沿用此值'**
  String get pfDefaultRestHint;

  /// No description provided for @pfDefaultRestPickerTitle.
  ///
  /// In zh, this message translates to:
  /// **'计划默认休息时长'**
  String get pfDefaultRestPickerTitle;

  /// No description provided for @pfExerciseRestPickerTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置动作休息时长'**
  String get pfExerciseRestPickerTitle;

  /// No description provided for @pfRestFollowDefaultValue.
  ///
  /// In zh, this message translates to:
  /// **'默认休息 {duration}'**
  String pfRestFollowDefaultValue(String duration);

  /// No description provided for @pfRestCustomValue.
  ///
  /// In zh, this message translates to:
  /// **'自定义休息 {duration}'**
  String pfRestCustomValue(String duration);

  /// No description provided for @pfResetExerciseRest.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认休息'**
  String get pfResetExerciseRest;

  /// No description provided for @pfAdjustSetsHeading.
  ///
  /// In zh, this message translates to:
  /// **'调整组数（可拖拽排序）'**
  String get pfAdjustSetsHeading;

  /// No description provided for @pfDecreaseSets.
  ///
  /// In zh, this message translates to:
  /// **'减少组数'**
  String get pfDecreaseSets;

  /// No description provided for @pfIncreaseSets.
  ///
  /// In zh, this message translates to:
  /// **'增加组数'**
  String get pfIncreaseSets;

  /// No description provided for @pfTargetRepsLabel.
  ///
  /// In zh, this message translates to:
  /// **'每组次数'**
  String get pfTargetRepsLabel;

  /// No description provided for @pfDecreaseReps.
  ///
  /// In zh, this message translates to:
  /// **'减少次数'**
  String get pfDecreaseReps;

  /// No description provided for @pfIncreaseReps.
  ///
  /// In zh, this message translates to:
  /// **'增加次数'**
  String get pfIncreaseReps;

  /// No description provided for @pfDeleteExercise.
  ///
  /// In zh, this message translates to:
  /// **'删除动作'**
  String get pfDeleteExercise;

  /// No description provided for @pfNextSelectExercise.
  ///
  /// In zh, this message translates to:
  /// **'下一步：选择动作'**
  String get pfNextSelectExercise;

  /// No description provided for @pfNextConfirm.
  ///
  /// In zh, this message translates to:
  /// **'下一步：确认计划'**
  String get pfNextConfirm;

  /// No description provided for @pfSaveChanges.
  ///
  /// In zh, this message translates to:
  /// **'保存修改'**
  String get pfSaveChanges;

  /// No description provided for @pfPreviousStep.
  ///
  /// In zh, this message translates to:
  /// **'上一步'**
  String get pfPreviousStep;

  /// No description provided for @pfDefaultPlanName.
  ///
  /// In zh, this message translates to:
  /// **'训练计划'**
  String get pfDefaultPlanName;

  /// No description provided for @pfSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败: {error}'**
  String pfSaveFailed(String error);

  /// No description provided for @pfDiscardTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃编辑？'**
  String get pfDiscardTitle;

  /// No description provided for @pfDiscardBody.
  ///
  /// In zh, this message translates to:
  /// **'您有未保存的更改，确定要退出吗？'**
  String get pfDiscardBody;

  /// No description provided for @pfKeepEditing.
  ///
  /// In zh, this message translates to:
  /// **'继续编辑'**
  String get pfKeepEditing;

  /// No description provided for @pfDiscard.
  ///
  /// In zh, this message translates to:
  /// **'放弃'**
  String get pfDiscard;

  /// No description provided for @anTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 训练分析'**
  String get anTitle;

  /// No description provided for @anInstructionsHeading.
  ///
  /// In zh, this message translates to:
  /// **'使用说明'**
  String get anInstructionsHeading;

  /// No description provided for @anInstruction1.
  ///
  /// In zh, this message translates to:
  /// **'1. 查看下方的训练数据报告'**
  String get anInstruction1;

  /// No description provided for @anInstruction2.
  ///
  /// In zh, this message translates to:
  /// **'2. 复制生成的提示词'**
  String get anInstruction2;

  /// No description provided for @anInstruction3.
  ///
  /// In zh, this message translates to:
  /// **'3. 粘贴给 ChatGPT / 豆包 / 千问 等 AI'**
  String get anInstruction3;

  /// No description provided for @anInstruction4.
  ///
  /// In zh, this message translates to:
  /// **'4. AI 会返回分析建议和 JSON 计划'**
  String get anInstruction4;

  /// No description provided for @anInstruction5.
  ///
  /// In zh, this message translates to:
  /// **'5. 前往「计划」页面 →「导入分析」导入计划'**
  String get anInstruction5;

  /// No description provided for @anReportHeading.
  ///
  /// In zh, this message translates to:
  /// **'训练数据报告'**
  String get anReportHeading;

  /// No description provided for @anPromptHeading.
  ///
  /// In zh, this message translates to:
  /// **'生成的提示词'**
  String get anPromptHeading;

  /// No description provided for @anGeneratingPrompt.
  ///
  /// In zh, this message translates to:
  /// **'正在生成提示词...'**
  String get anGeneratingPrompt;

  /// No description provided for @anCopiedToast.
  ///
  /// In zh, this message translates to:
  /// **'提示词已复制到剪贴板'**
  String get anCopiedToast;

  /// No description provided for @anCopiedLabel.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get anCopiedLabel;

  /// No description provided for @anCopyPrompt.
  ///
  /// In zh, this message translates to:
  /// **'复制提示词'**
  String get anCopyPrompt;

  /// No description provided for @anCloseTooltip.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get anCloseTooltip;

  /// No description provided for @anBasicInfo.
  ///
  /// In zh, this message translates to:
  /// **'基本信息'**
  String get anBasicInfo;

  /// No description provided for @anSessionsAndDays.
  ///
  /// In zh, this message translates to:
  /// **'{sessions} 次 / {days} 天'**
  String anSessionsAndDays(int sessions, int days);

  /// No description provided for @anSessionCount.
  ///
  /// In zh, this message translates to:
  /// **'训练次数'**
  String get anSessionCount;

  /// No description provided for @anTotalVolume.
  ///
  /// In zh, this message translates to:
  /// **'总训练量'**
  String get anTotalVolume;

  /// No description provided for @anDensity.
  ///
  /// In zh, this message translates to:
  /// **'训练密度'**
  String get anDensity;

  /// No description provided for @anDensityValue.
  ///
  /// In zh, this message translates to:
  /// **'{value} 组/分钟'**
  String anDensityValue(String value);

  /// No description provided for @anAvgPerSession.
  ///
  /// In zh, this message translates to:
  /// **'平均每次'**
  String get anAvgPerSession;

  /// No description provided for @anAvgPerSessionValue.
  ///
  /// In zh, this message translates to:
  /// **'{volume} kg / {minutes} 分钟'**
  String anAvgPerSessionValue(String volume, int minutes);

  /// No description provided for @anMuscleDistribution.
  ///
  /// In zh, this message translates to:
  /// **'肌肉容量分布'**
  String get anMuscleDistribution;

  /// No description provided for @anEstimated1rm.
  ///
  /// In zh, this message translates to:
  /// **'估算1RM (Mayhew公式)'**
  String get anEstimated1rm;

  /// No description provided for @an1rmProgression.
  ///
  /// In zh, this message translates to:
  /// **'估算1RM进步趋势'**
  String get an1rmProgression;

  /// No description provided for @anRecovery.
  ///
  /// In zh, this message translates to:
  /// **'恢复状态'**
  String get anRecovery;

  /// No description provided for @anNoMuscleData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无肌肉训练数据'**
  String get anNoMuscleData;

  /// No description provided for @anNoTrendData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无趋势数据'**
  String get anNoTrendData;

  /// No description provided for @anNoSetsData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无组数数据'**
  String get anNoSetsData;

  /// No description provided for @anNo1rmData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无1RM数据（需要每组重量和次数记录）'**
  String get anNo1rmData;

  /// No description provided for @anNo1rmTrendData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无1RM趋势数据'**
  String get anNo1rmTrendData;

  /// No description provided for @anNoProgressData.
  ///
  /// In zh, this message translates to:
  /// **'- 本周期内各动作仅训练1次，无法计算进步趋势'**
  String get anNoProgressData;

  /// No description provided for @anNoRecoveryData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无恢复数据'**
  String get anNoRecoveryData;

  /// No description provided for @anNoMuscleRecoveryData.
  ///
  /// In zh, this message translates to:
  /// **'- 暂无肌肉恢复数据'**
  String get anNoMuscleRecoveryData;

  /// No description provided for @anStatusSufficient.
  ///
  /// In zh, this message translates to:
  /// **'✅ 充足'**
  String get anStatusSufficient;

  /// No description provided for @anStatusLow.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 偏低'**
  String get anStatusLow;

  /// No description provided for @anStatusInsufficient.
  ///
  /// In zh, this message translates to:
  /// **'🔴 不足'**
  String get anStatusInsufficient;

  /// No description provided for @anMayhewNote.
  ///
  /// In zh, this message translates to:
  /// **'  (基于 Mayhew 公式估算，±5-8kg 误差)'**
  String get anMayhewNote;

  /// No description provided for @anRecoveryTrainable.
  ///
  /// In zh, this message translates to:
  /// **'✅ 可训练'**
  String get anRecoveryTrainable;

  /// No description provided for @anRecoveryRestMore.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 建议再休息{days}天'**
  String anRecoveryRestMore(int days);

  /// No description provided for @anRecoveryJustTrained.
  ///
  /// In zh, this message translates to:
  /// **'🔴 今日刚训练'**
  String get anRecoveryJustTrained;

  /// No description provided for @anGoalMuscleBuilding.
  ///
  /// In zh, this message translates to:
  /// **'增肌'**
  String get anGoalMuscleBuilding;

  /// No description provided for @anGoalFatLoss.
  ///
  /// In zh, this message translates to:
  /// **'减脂'**
  String get anGoalFatLoss;

  /// No description provided for @anGoalStrength.
  ///
  /// In zh, this message translates to:
  /// **'力量提升'**
  String get anGoalStrength;

  /// No description provided for @anGoalEndurance.
  ///
  /// In zh, this message translates to:
  /// **'耐力增强'**
  String get anGoalEndurance;

  /// No description provided for @anDateRange.
  ///
  /// In zh, this message translates to:
  /// **'{startMonth}月{startDay}日 - {endMonth}月{endDay}日'**
  String anDateRange(int startMonth, int startDay, int endMonth, int endDay);

  /// No description provided for @anPromptOpening.
  ///
  /// In zh, this message translates to:
  /// **'你是一位专业的健身教练。请根据我的训练数据报告，分析我的训练状态。'**
  String get anPromptOpening;

  /// No description provided for @anPromptReportHeader.
  ///
  /// In zh, this message translates to:
  /// **'## 训练数据报告'**
  String get anPromptReportHeader;

  /// No description provided for @anPromptBasicInfoHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 基本信息'**
  String get anPromptBasicInfoHeader;

  /// No description provided for @anPromptPeriod.
  ///
  /// In zh, this message translates to:
  /// **'- 分析周期: {period} ({range})'**
  String anPromptPeriod(String period, String range);

  /// No description provided for @anPromptSessions.
  ///
  /// In zh, this message translates to:
  /// **'- 训练次数: {sessions} 次 / {days} 天'**
  String anPromptSessions(int sessions, int days);

  /// No description provided for @anPromptTotalVolume.
  ///
  /// In zh, this message translates to:
  /// **'- 总训练量: {volume} kg (组×次×重量)'**
  String anPromptTotalVolume(String volume);

  /// No description provided for @anPromptDensity.
  ///
  /// In zh, this message translates to:
  /// **'- 训练密度: {value} 组/分钟'**
  String anPromptDensity(String value);

  /// No description provided for @anPromptTrendHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 趋势变化（vs 上一个同长窗口）'**
  String get anPromptTrendHeader;

  /// No description provided for @anPromptMuscleDistHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 肌肉容量分布'**
  String get anPromptMuscleDistHeader;

  /// No description provided for @anPromptSetsPerMuscleHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 每肌群组数'**
  String get anPromptSetsPerMuscleHeader;

  /// No description provided for @anPrompt1rmHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 估算1RM（本周期最佳，TOP 10）'**
  String get anPrompt1rmHeader;

  /// No description provided for @anPrompt1rmProgressionHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 估算1RM进步趋势'**
  String get anPrompt1rmProgressionHeader;

  /// No description provided for @anPromptRecoveryHeader.
  ///
  /// In zh, this message translates to:
  /// **'### 恢复状态（截至今天，全局数据）'**
  String get anPromptRecoveryHeader;

  /// No description provided for @anPromptProfileHeader.
  ///
  /// In zh, this message translates to:
  /// **'## 用户画像'**
  String get anPromptProfileHeader;

  /// No description provided for @anPromptGoal.
  ///
  /// In zh, this message translates to:
  /// **'- 训练目标: {goal}'**
  String anPromptGoal(String goal);

  /// No description provided for @anPromptExperience.
  ///
  /// In zh, this message translates to:
  /// **'- 经验水平: {experience}'**
  String anPromptExperience(String experience);

  /// No description provided for @anPromptFrequency.
  ///
  /// In zh, this message translates to:
  /// **'- 每周频率: {frequency} 天'**
  String anPromptFrequency(int frequency);

  /// No description provided for @anPromptEquipment.
  ///
  /// In zh, this message translates to:
  /// **'- 可用设备: {equipment}'**
  String anPromptEquipment(String equipment);

  /// No description provided for @anPromptFocusAreas.
  ///
  /// In zh, this message translates to:
  /// **'- 重点加强: {areas}'**
  String anPromptFocusAreas(String areas);

  /// No description provided for @anPromptOutputHeader.
  ///
  /// In zh, this message translates to:
  /// **'## 输出格式'**
  String get anPromptOutputHeader;

  /// No description provided for @anPromptOutputIntro.
  ///
  /// In zh, this message translates to:
  /// **'请按以下两部分输出你的回复：'**
  String get anPromptOutputIntro;

  /// No description provided for @anPromptOutputPart1.
  ///
  /// In zh, this message translates to:
  /// **'**第一部分：计划设计说明**'**
  String get anPromptOutputPart1;

  /// No description provided for @anPromptOutputPart1Detail.
  ///
  /// In zh, this message translates to:
  /// **'根据我的训练数据报告，详细说明你为什么这样设计下个周期的训练计划，包括：'**
  String get anPromptOutputPart1Detail;

  /// No description provided for @anPromptOutputSplit.
  ///
  /// In zh, this message translates to:
  /// **'- 分化方式的选择理由（结合我每周 {days} 天的训练频率）'**
  String anPromptOutputSplit(int days);

  /// No description provided for @anPromptOutputComparison.
  ///
  /// In zh, this message translates to:
  /// **'- 与本周期数据的对比分析（哪些肌群训练不足需要加强，哪些已经过度需要恢复）'**
  String get anPromptOutputComparison;

  /// No description provided for @anPromptOutputSelection.
  ///
  /// In zh, this message translates to:
  /// **'- 每个训练日的动作选择逻辑和容量分配依据'**
  String get anPromptOutputSelection;

  /// No description provided for @anPromptOutputOverload.
  ///
  /// In zh, this message translates to:
  /// **'- 渐进超负荷的具体建议（重量、组数、频率的调整方向）'**
  String get anPromptOutputOverload;

  /// No description provided for @anPromptOutputPart2.
  ///
  /// In zh, this message translates to:
  /// **'**第二部分：训练计划 JSON**'**
  String get anPromptOutputPart2;

  /// No description provided for @anPromptOutputJson.
  ///
  /// In zh, this message translates to:
  /// **'在分析之后，用 ```json 代码块提供结构化训练计划：'**
  String get anPromptOutputJson;

  /// No description provided for @anPromptNamingHeader.
  ///
  /// In zh, this message translates to:
  /// **'## 动作命名规范'**
  String get anPromptNamingHeader;

  /// No description provided for @anPromptNamingIntro.
  ///
  /// In zh, this message translates to:
  /// **'使用标准英文动作名：'**
  String get anPromptNamingIntro;

  /// No description provided for @anPromptNamingClosing.
  ///
  /// In zh, this message translates to:
  /// **'如果不确定确切名称，使用标准术语即可。'**
  String get anPromptNamingClosing;

  /// No description provided for @anPromptClosing.
  ///
  /// In zh, this message translates to:
  /// **'请先解释你的设计思路和分析，然后生成训练计划。'**
  String get anPromptClosing;

  /// No description provided for @anPromptVolumeTrendWithChange.
  ///
  /// In zh, this message translates to:
  /// **'  - 总训练量: {volume} ({sign}{change}% {arrow})'**
  String anPromptVolumeTrendWithChange(
    String volume,
    String sign,
    int change,
    String arrow,
  );

  /// No description provided for @anPromptVolumeTrendNew.
  ///
  /// In zh, this message translates to:
  /// **'  - 总训练量: {volume} (新周期)'**
  String anPromptVolumeTrendNew(String volume);

  /// No description provided for @anPromptFreqTrend.
  ///
  /// In zh, this message translates to:
  /// **'  - 训练频率: {days} 天 ({diff}{arrow})'**
  String anPromptFreqTrend(int days, int diff, String arrow);

  /// No description provided for @anPromptMuscleTrend.
  ///
  /// In zh, this message translates to:
  /// **'  - {muscle}: {sign}{change}% {arrow}'**
  String anPromptMuscleTrend(
    String muscle,
    String sign,
    int change,
    String arrow,
  );

  /// No description provided for @anPromptMuscleDistLine.
  ///
  /// In zh, this message translates to:
  /// **'  {index}. {muscle}: {volume} kg ({pct}%)'**
  String anPromptMuscleDistLine(
    int index,
    String muscle,
    String volume,
    String pct,
  );

  /// No description provided for @anPromptSetsLine.
  ///
  /// In zh, this message translates to:
  /// **'  - {muscle}: {sets} 组 {status}'**
  String anPromptSetsLine(String muscle, int sets, String status);

  /// No description provided for @anPrompt1rmLine.
  ///
  /// In zh, this message translates to:
  /// **'  - {name}: ~{e1rm} kg (基于 {weight}kg×{reps})'**
  String anPrompt1rmLine(String name, String e1rm, String weight, int reps);

  /// No description provided for @anPrompt1rmProgressLine.
  ///
  /// In zh, this message translates to:
  /// **'  - {name}: {from} → {to} kg ({sign}{change}% {arrow}{weeks})'**
  String anPrompt1rmProgressLine(
    String name,
    String from,
    String to,
    String sign,
    String change,
    String arrow,
    String weeks,
  );

  /// No description provided for @anPrompt1rmWeeksSuffix.
  ///
  /// In zh, this message translates to:
  /// **' / {weeks}周'**
  String anPrompt1rmWeeksSuffix(String weeks);

  /// No description provided for @anPromptRecoveryLine.
  ///
  /// In zh, this message translates to:
  /// **'  - {muscle}: 已休息{days}天 {status}'**
  String anPromptRecoveryLine(String muscle, int days, String status);

  /// No description provided for @statsAiAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'AI 分析'**
  String get statsAiAnalysis;

  /// No description provided for @statsWeekView.
  ///
  /// In zh, this message translates to:
  /// **'周视图'**
  String get statsWeekView;

  /// No description provided for @statsMonthView.
  ///
  /// In zh, this message translates to:
  /// **'月视图'**
  String get statsMonthView;

  /// No description provided for @statsOverview.
  ///
  /// In zh, this message translates to:
  /// **'概览'**
  String get statsOverview;

  /// No description provided for @statsOverviewMonth.
  ///
  /// In zh, this message translates to:
  /// **'概览 ({month}月)'**
  String statsOverviewMonth(int month);

  /// No description provided for @statsDailyDurationTitle.
  ///
  /// In zh, this message translates to:
  /// **'每日训练时长'**
  String get statsDailyDurationTitle;

  /// No description provided for @statsVolumeTrendTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练量趋势'**
  String get statsVolumeTrendTitle;

  /// No description provided for @statsProgressTracking.
  ///
  /// In zh, this message translates to:
  /// **'进步追踪'**
  String get statsProgressTracking;

  /// No description provided for @statsBodyAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'身体分析'**
  String get statsBodyAnalysis;

  /// No description provided for @statsSessionCount.
  ///
  /// In zh, this message translates to:
  /// **'训练次数'**
  String get statsSessionCount;

  /// No description provided for @statsSessionCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'次'**
  String get statsSessionCountUnit;

  /// No description provided for @statsWorkoutDays.
  ///
  /// In zh, this message translates to:
  /// **'训练天数'**
  String get statsWorkoutDays;

  /// No description provided for @statsDaysUnit.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get statsDaysUnit;

  /// No description provided for @statsAvgPerWeek.
  ///
  /// In zh, this message translates to:
  /// **'周均训练'**
  String get statsAvgPerWeek;

  /// No description provided for @statsTotalVolume.
  ///
  /// In zh, this message translates to:
  /// **'总训练量'**
  String get statsTotalVolume;

  /// No description provided for @statsNoPrevComparison.
  ///
  /// In zh, this message translates to:
  /// **'暂无上期数据对比'**
  String get statsNoPrevComparison;

  /// No description provided for @statsVolumeChangeVsPrev.
  ///
  /// In zh, this message translates to:
  /// **'{sign}{percent}% vs 上期'**
  String statsVolumeChangeVsPrev(String sign, int percent);

  /// No description provided for @statsTotalSets.
  ///
  /// In zh, this message translates to:
  /// **'总组数'**
  String get statsTotalSets;

  /// No description provided for @statsSetsUnit.
  ///
  /// In zh, this message translates to:
  /// **'组'**
  String get statsSetsUnit;

  /// No description provided for @statsTotalDuration.
  ///
  /// In zh, this message translates to:
  /// **'总时长'**
  String get statsTotalDuration;

  /// No description provided for @statsAvgSetsPerSession.
  ///
  /// In zh, this message translates to:
  /// **'平均组数/次'**
  String get statsAvgSetsPerSession;

  /// No description provided for @statsAvgDurationPerSession.
  ///
  /// In zh, this message translates to:
  /// **'平均时长/次'**
  String get statsAvgDurationPerSession;

  /// No description provided for @statsPrevWeek.
  ///
  /// In zh, this message translates to:
  /// **'上一周'**
  String get statsPrevWeek;

  /// No description provided for @statsNextWeek.
  ///
  /// In zh, this message translates to:
  /// **'下一周'**
  String get statsNextWeek;

  /// No description provided for @statsPrevYear.
  ///
  /// In zh, this message translates to:
  /// **'上一年'**
  String get statsPrevYear;

  /// No description provided for @statsNextYear.
  ///
  /// In zh, this message translates to:
  /// **'下一年'**
  String get statsNextYear;

  /// No description provided for @statsToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get statsToday;

  /// No description provided for @statsYearLabel.
  ///
  /// In zh, this message translates to:
  /// **'{year}年'**
  String statsYearLabel(int year);

  /// No description provided for @statsWeekRange.
  ///
  /// In zh, this message translates to:
  /// **'{sm}月{sd}日 - {em}月{ed}日'**
  String statsWeekRange(int sm, int sd, int em, int ed);

  /// No description provided for @statsNoData.
  ///
  /// In zh, this message translates to:
  /// **'暂无训练数据'**
  String get statsNoData;

  /// No description provided for @statsEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'完成几次训练后这里会显示统计信息'**
  String get statsEmptyHint;

  /// No description provided for @statsDurationPerSetsLegend.
  ///
  /// In zh, this message translates to:
  /// **'时长/组数'**
  String get statsDurationPerSetsLegend;

  /// No description provided for @statsNoExerciseData.
  ///
  /// In zh, this message translates to:
  /// **'暂无动作数据'**
  String get statsNoExerciseData;

  /// No description provided for @statsTotalCapacity.
  ///
  /// In zh, this message translates to:
  /// **'总容量'**
  String get statsTotalCapacity;

  /// No description provided for @statsOtherPercent.
  ///
  /// In zh, this message translates to:
  /// **'其他 {value}%'**
  String statsOtherPercent(String value);

  /// No description provided for @statsNoRecoveryData.
  ///
  /// In zh, this message translates to:
  /// **'暂无恢复数据'**
  String get statsNoRecoveryData;

  /// No description provided for @statsRecoveryStatus.
  ///
  /// In zh, this message translates to:
  /// **'恢复状态'**
  String get statsRecoveryStatus;

  /// No description provided for @statsDensity.
  ///
  /// In zh, this message translates to:
  /// **'训练密度'**
  String get statsDensity;

  /// No description provided for @statsDensityRange7d.
  ///
  /// In zh, this message translates to:
  /// **'近7天'**
  String get statsDensityRange7d;

  /// No description provided for @statsDensityRange30d.
  ///
  /// In zh, this message translates to:
  /// **'近30天'**
  String get statsDensityRange30d;

  /// No description provided for @statsDensityRangeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get statsDensityRangeAll;

  /// No description provided for @tooltipDensity.
  ///
  /// In zh, this message translates to:
  /// **'口径内平均每次训练的组/分钟'**
  String get tooltipDensity;

  /// No description provided for @statsSetsPerMinute.
  ///
  /// In zh, this message translates to:
  /// **'{value} 组/分钟'**
  String statsSetsPerMinute(String value);

  /// No description provided for @statsSetsOverMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{sets}组 / {minutes}分钟'**
  String statsSetsOverMinutes(int sets, String minutes);

  /// No description provided for @statsNo1rmData.
  ///
  /// In zh, this message translates to:
  /// **'暂无1RM数据'**
  String get statsNo1rmData;

  /// No description provided for @statsEstimated1rmTrend.
  ///
  /// In zh, this message translates to:
  /// **'估算1RM趋势'**
  String get statsEstimated1rmTrend;

  /// No description provided for @statsNoMuscleSetsData.
  ///
  /// In zh, this message translates to:
  /// **'暂无肌群组数数据'**
  String get statsNoMuscleSetsData;

  /// No description provided for @statsSetsPerMuscleTitle.
  ///
  /// In zh, this message translates to:
  /// **'每肌群组数'**
  String get statsSetsPerMuscleTitle;

  /// No description provided for @statsMevReference.
  ///
  /// In zh, this message translates to:
  /// **'参考线: MEV 10组/周 (Schoenfeld 2017)'**
  String get statsMevReference;

  /// No description provided for @statsWeekdayMon.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get statsWeekdayMon;

  /// No description provided for @statsWeekdayTue.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get statsWeekdayTue;

  /// No description provided for @statsWeekdayWed.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get statsWeekdayWed;

  /// No description provided for @statsWeekdayThu.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get statsWeekdayThu;

  /// No description provided for @statsWeekdayFri.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get statsWeekdayFri;

  /// No description provided for @statsWeekdaySat.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get statsWeekdaySat;

  /// No description provided for @statsWeekdaySun.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get statsWeekdaySun;

  /// No description provided for @statsMonthLabel.
  ///
  /// In zh, this message translates to:
  /// **'{n}月'**
  String statsMonthLabel(int n);

  /// No description provided for @statsSetsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 组'**
  String statsSetsCount(int count);

  /// No description provided for @statsExerciseCount.
  ///
  /// In zh, this message translates to:
  /// **'{count}次'**
  String statsExerciseCount(int count);

  /// No description provided for @statsRecoveryDays.
  ///
  /// In zh, this message translates to:
  /// **'{muscle} {days}天'**
  String statsRecoveryDays(String muscle, int days);

  /// No description provided for @statsRecordsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count}次记录'**
  String statsRecordsCount(int count);

  /// No description provided for @historyExportAction.
  ///
  /// In zh, this message translates to:
  /// **'导出档案'**
  String get historyExportAction;

  /// No description provided for @exportHistorySheetTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出训练历史'**
  String get exportHistorySheetTitle;

  /// No description provided for @exportHistorySheetDescription.
  ///
  /// In zh, this message translates to:
  /// **'选择时间范围，导出训练记录档案供 AI agent 分析。'**
  String get exportHistorySheetDescription;

  /// No description provided for @exportHistoryRange4w.
  ///
  /// In zh, this message translates to:
  /// **'近 4 周'**
  String get exportHistoryRange4w;

  /// No description provided for @exportHistoryRange3m.
  ///
  /// In zh, this message translates to:
  /// **'近 3 月'**
  String get exportHistoryRange3m;

  /// No description provided for @exportHistoryRange6m.
  ///
  /// In zh, this message translates to:
  /// **'近 6 月'**
  String get exportHistoryRange6m;

  /// No description provided for @exportHistoryRange12m.
  ///
  /// In zh, this message translates to:
  /// **'近 12 月'**
  String get exportHistoryRange12m;

  /// No description provided for @exportHistoryRangeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get exportHistoryRangeAll;

  /// No description provided for @exportHistoryRangeCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get exportHistoryRangeCustom;

  /// No description provided for @exportHistoryRangeFromTo.
  ///
  /// In zh, this message translates to:
  /// **'{from} 至 {to}'**
  String exportHistoryRangeFromTo(String from, String to);

  /// No description provided for @exportHistoryButtonLabel.
  ///
  /// In zh, this message translates to:
  /// **'导出 {count} 条训练记录'**
  String exportHistoryButtonLabel(int count);

  /// No description provided for @exportHistoryNoRecords.
  ///
  /// In zh, this message translates to:
  /// **'该范围内无训练记录'**
  String get exportHistoryNoRecords;

  /// No description provided for @exportHistorySuccess.
  ///
  /// In zh, this message translates to:
  /// **'已导出到 Downloads 并弹出分享面板'**
  String get exportHistorySuccess;

  /// No description provided for @exportHistoryFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败：{error}'**
  String exportHistoryFailed(String error);

  /// No description provided for @exportHistoryCustomRangeTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择日期范围'**
  String get exportHistoryCustomRangeTitle;

  /// No description provided for @exportHistoryLoading.
  ///
  /// In zh, this message translates to:
  /// **'正在生成训练档案…'**
  String get exportHistoryLoading;

  /// No description provided for @exportMarkdownH1.
  ///
  /// In zh, this message translates to:
  /// **'训练档案 / Training History Archive'**
  String get exportMarkdownH1;

  /// No description provided for @exportMarkdownProfile.
  ///
  /// In zh, this message translates to:
  /// **'用户档案 / Profile'**
  String get exportMarkdownProfile;

  /// No description provided for @exportMarkdownRecords.
  ///
  /// In zh, this message translates to:
  /// **'训练记录 / Training Sessions'**
  String get exportMarkdownRecords;

  /// No description provided for @exportMarkdownSessionDuration.
  ///
  /// In zh, this message translates to:
  /// **'时长'**
  String get exportMarkdownSessionDuration;

  /// No description provided for @exportMarkdownSessionSets.
  ///
  /// In zh, this message translates to:
  /// **'总组数'**
  String get exportMarkdownSessionSets;

  /// No description provided for @exportMarkdownSessionPlan.
  ///
  /// In zh, this message translates to:
  /// **'计划'**
  String get exportMarkdownSessionPlan;

  /// No description provided for @exportMarkdownSessionMuscles.
  ///
  /// In zh, this message translates to:
  /// **'训练部位'**
  String get exportMarkdownSessionMuscles;

  /// No description provided for @exportMarkdownSet.
  ///
  /// In zh, this message translates to:
  /// **'第 {n} 组'**
  String exportMarkdownSet(int n);

  /// No description provided for @exportMarkdownVolumeNote.
  ///
  /// In zh, this message translates to:
  /// **'训练量'**
  String get exportMarkdownVolumeNote;

  /// No description provided for @exportMarkdownLegacyNote.
  ///
  /// In zh, this message translates to:
  /// **'简化记录（无动作级数据）'**
  String get exportMarkdownLegacyNote;

  /// No description provided for @exportMarkdownStructured.
  ///
  /// In zh, this message translates to:
  /// **'结构化数据 / Structured Data (for AI ingestion)'**
  String get exportMarkdownStructured;

  /// No description provided for @exportMarkdownGeneratedAt.
  ///
  /// In zh, this message translates to:
  /// **'生成时间'**
  String get exportMarkdownGeneratedAt;

  /// No description provided for @exportMarkdownRange.
  ///
  /// In zh, this message translates to:
  /// **'时间范围'**
  String get exportMarkdownRange;

  /// No description provided for @exportMarkdownSessions.
  ///
  /// In zh, this message translates to:
  /// **'训练次数'**
  String get exportMarkdownSessions;

  /// No description provided for @exportMarkdownGoal.
  ///
  /// In zh, this message translates to:
  /// **'目标'**
  String get exportMarkdownGoal;

  /// No description provided for @exportMarkdownExperience.
  ///
  /// In zh, this message translates to:
  /// **'经验等级'**
  String get exportMarkdownExperience;

  /// No description provided for @exportMarkdownFrequency.
  ///
  /// In zh, this message translates to:
  /// **'每周频率'**
  String get exportMarkdownFrequency;

  /// No description provided for @exportMarkdownEquipment.
  ///
  /// In zh, this message translates to:
  /// **'器械'**
  String get exportMarkdownEquipment;

  /// No description provided for @exportMarkdownFocusAreas.
  ///
  /// In zh, this message translates to:
  /// **'重点肌群'**
  String get exportMarkdownFocusAreas;

  /// No description provided for @notifIdleReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练还在进行中'**
  String get notifIdleReminderTitle;

  /// No description provided for @notifIdleReminderBody.
  ///
  /// In zh, this message translates to:
  /// **'已经运动超过{minutes}分钟没有休息了。如果训练已结束，请回到应用停止计时。'**
  String notifIdleReminderBody(int minutes);

  /// No description provided for @trainingDurationCorrectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练时长可能过长'**
  String get trainingDurationCorrectionTitle;

  /// No description provided for @trainingDurationCorrectionMessage.
  ///
  /// In zh, this message translates to:
  /// **'本次训练计时 {duration}（共 {sets} 组）。如果计时包含了忘记停止的时间，请修正为实际时长（分钟）：'**
  String trainingDurationCorrectionMessage(String duration, int sets);

  /// No description provided for @trainingDurationCorrectionKeep.
  ///
  /// In zh, this message translates to:
  /// **'保持原时长'**
  String get trainingDurationCorrectionKeep;

  /// No description provided for @trainingDurationCorrectionApply.
  ///
  /// In zh, this message translates to:
  /// **'修正并保存'**
  String get trainingDurationCorrectionApply;

  /// No description provided for @settingsIdleReminder.
  ///
  /// In zh, this message translates to:
  /// **'空闲提醒'**
  String get settingsIdleReminder;

  /// No description provided for @settingsIdleReminderDesc.
  ///
  /// In zh, this message translates to:
  /// **'运动中长时间无操作时发送通知提醒'**
  String get settingsIdleReminderDesc;

  /// No description provided for @settingsIdleReminderAfter.
  ///
  /// In zh, this message translates to:
  /// **'提醒阈值'**
  String get settingsIdleReminderAfter;

  /// No description provided for @settingsMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String settingsMinutes(int minutes);

  /// No description provided for @statsTodayTitle.
  ///
  /// In zh, this message translates to:
  /// **'今日状态'**
  String get statsTodayTitle;

  /// No description provided for @statsLoadRatioLabel.
  ///
  /// In zh, this message translates to:
  /// **'负荷比值'**
  String get statsLoadRatioLabel;

  /// No description provided for @statsLoadRatioHint.
  ///
  /// In zh, this message translates to:
  /// **'近7天容量 ÷ 28天基线'**
  String get statsLoadRatioHint;

  /// No description provided for @statsLoadRatioLow.
  ///
  /// In zh, this message translates to:
  /// **'偏低 · 掉量或假期回归'**
  String get statsLoadRatioLow;

  /// No description provided for @statsLoadRatioNormal.
  ///
  /// In zh, this message translates to:
  /// **'正常区间'**
  String get statsLoadRatioNormal;

  /// No description provided for @statsLoadRatioHigh.
  ///
  /// In zh, this message translates to:
  /// **'偏高 · 连续冲量'**
  String get statsLoadRatioHigh;

  /// No description provided for @statsLoadRatioNoData.
  ///
  /// In zh, this message translates to:
  /// **'基线不足，需要急性期之外的记录'**
  String get statsLoadRatioNoData;

  /// No description provided for @statsLoadRatioDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'护栏参考，非伤病预测'**
  String get statsLoadRatioDisclaimer;

  /// No description provided for @statsChipToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get statsChipToday;

  /// No description provided for @statsChipDaysAgo.
  ///
  /// In zh, this message translates to:
  /// **'{days}天前'**
  String statsChipDaysAgo(int days);

  /// No description provided for @statsChipNever.
  ///
  /// In zh, this message translates to:
  /// **'无数据'**
  String get statsChipNever;

  /// No description provided for @statsMuscleChip.
  ///
  /// In zh, this message translates to:
  /// **'{muscle} · {when}'**
  String statsMuscleChip(String muscle, String when);

  /// No description provided for @statsDoseTitle.
  ///
  /// In zh, this message translates to:
  /// **'剂量 · 滚动7天'**
  String get statsDoseTitle;

  /// No description provided for @statsDoseVolumeLabel.
  ///
  /// In zh, this message translates to:
  /// **'近7天容量'**
  String get statsDoseVolumeLabel;

  /// No description provided for @statsDoseMevLine.
  ///
  /// In zh, this message translates to:
  /// **'MEV {mev}'**
  String statsDoseMevLine(int mev);

  /// No description provided for @statsDoseMrvLine.
  ///
  /// In zh, this message translates to:
  /// **'MRV {mrv}'**
  String statsDoseMrvLine(int mrv);

  /// No description provided for @statsDoseBelow.
  ///
  /// In zh, this message translates to:
  /// **'不足'**
  String get statsDoseBelow;

  /// No description provided for @statsDoseIn.
  ///
  /// In zh, this message translates to:
  /// **'带内'**
  String get statsDoseIn;

  /// No description provided for @statsDoseAbove.
  ///
  /// In zh, this message translates to:
  /// **'过量'**
  String get statsDoseAbove;

  /// No description provided for @statsDoseDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'MEV/MRV 为实践参考线，非医学标准'**
  String get statsDoseDisclaimer;

  /// No description provided for @statsProgressAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get statsProgressAll;

  /// No description provided for @statsProgress90d.
  ///
  /// In zh, this message translates to:
  /// **'近90天'**
  String get statsProgress90d;

  /// No description provided for @statsProgressTrendTitle.
  ///
  /// In zh, this message translates to:
  /// **'近6周滚动容量'**
  String get statsProgressTrendTitle;

  /// No description provided for @statsTrendRising.
  ///
  /// In zh, this message translates to:
  /// **'递进中，注意安排减载'**
  String get statsTrendRising;

  /// No description provided for @statsTrendFalling.
  ///
  /// In zh, this message translates to:
  /// **'回落中'**
  String get statsTrendFalling;

  /// No description provided for @statsTrendFlat.
  ///
  /// In zh, this message translates to:
  /// **'平稳'**
  String get statsTrendFlat;

  /// No description provided for @statsLatestPr.
  ///
  /// In zh, this message translates to:
  /// **'最近PR'**
  String get statsLatestPr;

  /// No description provided for @statsPrLine.
  ///
  /// In zh, this message translates to:
  /// **'{name}：{weight}kg × {reps}'**
  String statsPrLine(String name, String weight, int reps);

  /// No description provided for @statsProgressEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无带组数据的动作（需要每组重量×次数）'**
  String get statsProgressEmpty;

  /// No description provided for @statsHabitTitle.
  ///
  /// In zh, this message translates to:
  /// **'习惯'**
  String get statsHabitTitle;

  /// No description provided for @statsHabitStreak.
  ///
  /// In zh, this message translates to:
  /// **'连续 {weeks} 周达标'**
  String statsHabitStreak(int weeks);

  /// No description provided for @statsHabitNoStreak.
  ///
  /// In zh, this message translates to:
  /// **'还没有完整达标周'**
  String get statsHabitNoStreak;

  /// No description provided for @statsHabitThisWeek.
  ///
  /// In zh, this message translates to:
  /// **'本周 {count}/{target} 次'**
  String statsHabitThisWeek(int count, int target);

  /// No description provided for @statsHabitHeatmapTitle.
  ///
  /// In zh, this message translates to:
  /// **'全年训练'**
  String get statsHabitHeatmapTitle;

  /// No description provided for @anRangeDays.
  ///
  /// In zh, this message translates to:
  /// **'最近 {days} 天'**
  String anRangeDays(int days);

  /// No description provided for @anTrendRolling.
  ///
  /// In zh, this message translates to:
  /// **'趋势变化（近 {days} 天）'**
  String anTrendRolling(int days);

  /// No description provided for @anSetsPerMuscleRolling.
  ///
  /// In zh, this message translates to:
  /// **'每肌群组数（近 {days} 天）'**
  String anSetsPerMuscleRolling(int days);

  /// No description provided for @anMevRangeLabel.
  ///
  /// In zh, this message translates to:
  /// **'MEV 参考：本周期折合 {mev} 组'**
  String anMevRangeLabel(int mev);

  /// No description provided for @anPromptRollingNote.
  ///
  /// In zh, this message translates to:
  /// **'本周期数据较充分，重点关注渐进超负荷趋势和肌群容量分配是否均衡。'**
  String get anPromptRollingNote;

  /// No description provided for @anPromptRollingNoteSparse.
  ///
  /// In zh, this message translates to:
  /// **'本周期数据量较少，重点关注恢复状态和肌群轮换安排。'**
  String get anPromptRollingNoteSparse;

  /// No description provided for @anPromptLoadRatio.
  ///
  /// In zh, this message translates to:
  /// **'- 急慢性负荷比(近7天÷28天基线): {ratio}（护栏参考，非伤病预测）'**
  String anPromptLoadRatio(String ratio);

  /// No description provided for @anPromptLoadRatioNoData.
  ///
  /// In zh, this message translates to:
  /// **'- 急慢性负荷比: 基线不足（急性期之外无记录）'**
  String get anPromptLoadRatioNoData;

  /// No description provided for @anOutputModeLabel.
  ///
  /// In zh, this message translates to:
  /// **'输出内容'**
  String get anOutputModeLabel;

  /// No description provided for @anOutputModeReview.
  ///
  /// In zh, this message translates to:
  /// **'纯复盘'**
  String get anOutputModeReview;

  /// No description provided for @anOutputModeReviewPlan.
  ///
  /// In zh, this message translates to:
  /// **'复盘 + 下周计划'**
  String get anOutputModeReviewPlan;

  /// No description provided for @anPromptOutputReviewPart1.
  ///
  /// In zh, this message translates to:
  /// **'**第一部分：数据解读与下阶段建议**'**
  String get anPromptOutputReviewPart1;

  /// No description provided for @anPromptOutputReviewDetail.
  ///
  /// In zh, this message translates to:
  /// **'请包含：\n- 数据解读（容量 / 频率 / 肌群均衡 / 恢复状态）\n- 问题清单（失衡、恢复不足、平台期信号）\n- 下阶段 2-3 条可执行调整（含减载时机建议）'**
  String get anPromptOutputReviewDetail;

  /// No description provided for @anPromptClosingReview.
  ///
  /// In zh, this message translates to:
  /// **'请先解读数据，再给出下阶段调整建议。'**
  String get anPromptClosingReview;

  /// No description provided for @anPromptJsonHardRules.
  ///
  /// In zh, this message translates to:
  /// **'JSON 硬性约束：`days` 数组最多 7 项；`dayOfWeek` 只能是 1-7 的整数；禁止输出多周/多月结构。'**
  String get anPromptJsonHardRules;

  /// No description provided for @anRangeCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get anRangeCustom;

  /// No description provided for @statsAiReviewSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择滚动复盘范围（锚定今天），生成提示词交给 AI'**
  String get statsAiReviewSubtitle;

  /// No description provided for @aiImportWarnOutOfRange.
  ///
  /// In zh, this message translates to:
  /// **'AI 返回 {count} 个越界日期（如 dayOfWeek > 7），已丢弃——AI 可能输出了多周结构，请核对'**
  String aiImportWarnOutOfRange(int count);

  /// No description provided for @aiImportWarnDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'存在重复的训练日（{days}）——同一天会导入多个计划'**
  String aiImportWarnDuplicate(String days);

  /// No description provided for @historySearchTooltip.
  ///
  /// In zh, this message translates to:
  /// **'搜索动作'**
  String get historySearchTooltip;

  /// No description provided for @historySearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索动作名（卧推 / bench）'**
  String get historySearchHint;

  /// No description provided for @historySearchNoResults.
  ///
  /// In zh, this message translates to:
  /// **'没有找到练过该动作的训练'**
  String get historySearchNoResults;

  /// No description provided for @historySearchBestSet.
  ///
  /// In zh, this message translates to:
  /// **'最佳 {weight}kg × {reps}'**
  String historySearchBestSet(String weight, int reps);

  /// No description provided for @historySearch1rm.
  ///
  /// In zh, this message translates to:
  /// **'1RM {value}'**
  String historySearch1rm(String value);

  /// No description provided for @historySearchNoSetData.
  ///
  /// In zh, this message translates to:
  /// **'无每组数据'**
  String get historySearchNoSetData;

  /// No description provided for @historyYearAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get historyYearAll;

  /// No description provided for @historyMonthHeader.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月'**
  String historyMonthHeader(int year, int month);

  /// No description provided for @historyMonthCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次训练'**
  String historyMonthCount(int count);

  /// No description provided for @statsHeatmapWdMon.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get statsHeatmapWdMon;

  /// No description provided for @statsHeatmapWdWed.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get statsHeatmapWdWed;

  /// No description provided for @statsHeatmapWdFri.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get statsHeatmapWdFri;

  /// No description provided for @historyDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这条记录？'**
  String get historyDeleteConfirmTitle;

  /// No description provided for @historyDeletedSnack.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get historyDeletedSnack;

  /// No description provided for @historyUndo.
  ///
  /// In zh, this message translates to:
  /// **'撤销'**
  String get historyUndo;

  /// No description provided for @exportHistoryFailedGeneric.
  ///
  /// In zh, this message translates to:
  /// **'导出失败，请重试'**
  String get exportHistoryFailedGeneric;

  /// No description provided for @trainingDiscardTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃这次训练？'**
  String get trainingDiscardTitle;

  /// No description provided for @trainingDiscardBody.
  ///
  /// In zh, this message translates to:
  /// **'未保存的组数与时长将全部丢失。'**
  String get trainingDiscardBody;

  /// No description provided for @semanticPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get semanticPause;

  /// No description provided for @semanticEndWorkout.
  ///
  /// In zh, this message translates to:
  /// **'结束训练'**
  String get semanticEndWorkout;

  /// No description provided for @semanticDeleteWorkout.
  ///
  /// In zh, this message translates to:
  /// **'删除本次训练'**
  String get semanticDeleteWorkout;

  /// No description provided for @semanticRestSecondsLeft.
  ///
  /// In zh, this message translates to:
  /// **'剩余{seconds}秒'**
  String semanticRestSecondsLeft(Object seconds);

  /// No description provided for @tooltipAcwr.
  ///
  /// In zh, this message translates to:
  /// **'近7天与28天平均训练量之比。0.8–1.3 表示负荷平稳，明显偏高提示应减量。'**
  String get tooltipAcwr;

  /// No description provided for @tooltipMayhew.
  ///
  /// In zh, this message translates to:
  /// **'估算单次极限重量（Mayhew 公式）'**
  String get tooltipMayhew;

  /// No description provided for @heatmapLegendLess.
  ///
  /// In zh, this message translates to:
  /// **'少'**
  String get heatmapLegendLess;

  /// No description provided for @heatmapLegendMore.
  ///
  /// In zh, this message translates to:
  /// **'多'**
  String get heatmapLegendMore;

  /// No description provided for @statsHabitFuture.
  ///
  /// In zh, this message translates to:
  /// **'还没到'**
  String get statsHabitFuture;

  /// No description provided for @histDateToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get histDateToday;

  /// No description provided for @histDateYesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天'**
  String get histDateYesterday;

  /// No description provided for @histDateShort.
  ///
  /// In zh, this message translates to:
  /// **'{m}月{d}日'**
  String histDateShort(int m, int d);

  /// No description provided for @histDateFull.
  ///
  /// In zh, this message translates to:
  /// **'{y}年{m}月{d}日 {weekday}'**
  String histDateFull(int y, int m, int d, String weekday);

  /// No description provided for @histWeekdayMon.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get histWeekdayMon;

  /// No description provided for @histWeekdayTue.
  ///
  /// In zh, this message translates to:
  /// **'周二'**
  String get histWeekdayTue;

  /// No description provided for @histWeekdayWed.
  ///
  /// In zh, this message translates to:
  /// **'周三'**
  String get histWeekdayWed;

  /// No description provided for @histWeekdayThu.
  ///
  /// In zh, this message translates to:
  /// **'周四'**
  String get histWeekdayThu;

  /// No description provided for @histWeekdayFri.
  ///
  /// In zh, this message translates to:
  /// **'周五'**
  String get histWeekdayFri;

  /// No description provided for @histWeekdaySat.
  ///
  /// In zh, this message translates to:
  /// **'周六'**
  String get histWeekdaySat;

  /// No description provided for @histWeekdaySun.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get histWeekdaySun;

  /// No description provided for @profileTitle.
  ///
  /// In zh, this message translates to:
  /// **'个人资料'**
  String get profileTitle;

  /// No description provided for @profileFirstRunHeading.
  ///
  /// In zh, this message translates to:
  /// **'先认识一下你'**
  String get profileFirstRunHeading;

  /// No description provided for @profileEditHeading.
  ///
  /// In zh, this message translates to:
  /// **'完善个人资料'**
  String get profileEditHeading;

  /// No description provided for @profileSubheading.
  ///
  /// In zh, this message translates to:
  /// **'这些资料用于计算消耗和个性化训练建议，可随时在设置里修改。'**
  String get profileSubheading;

  /// No description provided for @profileAgeLabel.
  ///
  /// In zh, this message translates to:
  /// **'年龄'**
  String get profileAgeLabel;

  /// No description provided for @profileAgeHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 28'**
  String get profileAgeHint;

  /// No description provided for @profileAgeUnit.
  ///
  /// In zh, this message translates to:
  /// **'岁'**
  String get profileAgeUnit;

  /// No description provided for @profileHeightLabel.
  ///
  /// In zh, this message translates to:
  /// **'身高'**
  String get profileHeightLabel;

  /// No description provided for @profileHeightHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 175'**
  String get profileHeightHint;

  /// No description provided for @profileHeightUnit.
  ///
  /// In zh, this message translates to:
  /// **'cm'**
  String get profileHeightUnit;

  /// No description provided for @profileWeightLabel.
  ///
  /// In zh, this message translates to:
  /// **'体重'**
  String get profileWeightLabel;

  /// No description provided for @profileWeightHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 70.5'**
  String get profileWeightHint;

  /// No description provided for @profileWeightUnit.
  ///
  /// In zh, this message translates to:
  /// **'kg'**
  String get profileWeightUnit;

  /// No description provided for @profileInjuryQuestion.
  ///
  /// In zh, this message translates to:
  /// **'有没有受伤或不适？'**
  String get profileInjuryQuestion;

  /// No description provided for @profileNoInjury.
  ///
  /// In zh, this message translates to:
  /// **'没有'**
  String get profileNoInjury;

  /// No description provided for @profileHasInjury.
  ///
  /// In zh, this message translates to:
  /// **'有'**
  String get profileHasInjury;

  /// No description provided for @profileInjuryNotesHint.
  ///
  /// In zh, this message translates to:
  /// **'简单说说哪里不舒服（选填）'**
  String get profileInjuryNotesHint;

  /// No description provided for @profileSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get profileSave;

  /// No description provided for @profileSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get profileSkip;

  /// No description provided for @profileSkipForNow.
  ///
  /// In zh, this message translates to:
  /// **'暂时跳过，以后在设置里补填'**
  String get profileSkipForNow;

  /// No description provided for @profileInvalidAge.
  ///
  /// In zh, this message translates to:
  /// **'年龄请填 10–120 之间的整数（也可以留空）'**
  String get profileInvalidAge;

  /// No description provided for @profileInvalidHeight.
  ///
  /// In zh, this message translates to:
  /// **'身高请填 100–250 cm 之间（也可以留空）'**
  String get profileInvalidHeight;

  /// No description provided for @profileInvalidWeight.
  ///
  /// In zh, this message translates to:
  /// **'体重请填 20–300 kg 之间（也可以留空）'**
  String get profileInvalidWeight;

  /// No description provided for @settingsProfileSection.
  ///
  /// In zh, this message translates to:
  /// **'我的资料'**
  String get settingsProfileSection;

  /// No description provided for @settingsProfileTitle.
  ///
  /// In zh, this message translates to:
  /// **'个人资料'**
  String get settingsProfileTitle;

  /// No description provided for @settingsProfileSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'年龄、身高、体重、伤病情况'**
  String get settingsProfileSubtitle;

  /// No description provided for @reminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'健身提醒'**
  String get reminderTitle;

  /// No description provided for @reminderAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加提醒'**
  String get reminderAdd;

  /// No description provided for @reminderEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有健身提醒'**
  String get reminderEmptyTitle;

  /// No description provided for @reminderEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'设个时间，到点用本地通知提醒你训练。'**
  String get reminderEmptyBody;

  /// No description provided for @reminderDaily.
  ///
  /// In zh, this message translates to:
  /// **'每天'**
  String get reminderDaily;

  /// No description provided for @reminderOnce.
  ///
  /// In zh, this message translates to:
  /// **'仅一次'**
  String get reminderOnce;

  /// No description provided for @reminderOnceOn.
  ///
  /// In zh, this message translates to:
  /// **'指定日期：{date}'**
  String reminderOnceOn(String date);

  /// No description provided for @reminderDeleteTooltip.
  ///
  /// In zh, this message translates to:
  /// **'删除提醒'**
  String get reminderDeleteTooltip;

  /// No description provided for @reminderNewTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建提醒'**
  String get reminderNewTitle;

  /// No description provided for @reminderEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑提醒'**
  String get reminderEditTitle;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In zh, this message translates to:
  /// **'提醒时间'**
  String get reminderTimeLabel;

  /// No description provided for @reminderRepeatLabel.
  ///
  /// In zh, this message translates to:
  /// **'重复'**
  String get reminderRepeatLabel;

  /// No description provided for @reminderDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get reminderDateLabel;

  /// No description provided for @reminderSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get reminderSave;

  /// No description provided for @reminderCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get reminderCancel;

  /// No description provided for @reminderSaved.
  ///
  /// In zh, this message translates to:
  /// **'已设置提醒：{summary}'**
  String reminderSaved(String summary);

  /// No description provided for @reminderDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除提醒'**
  String get reminderDeleted;

  /// No description provided for @reminderTimePast.
  ///
  /// In zh, this message translates to:
  /// **'这个时间已经过了，请选择将来的时间'**
  String get reminderTimePast;

  /// No description provided for @reminderSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存提醒失败，请重试'**
  String get reminderSaveFailed;

  /// No description provided for @settingsReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'健身提醒'**
  String get settingsReminderTitle;

  /// No description provided for @settingsReminderSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'设时间，到点本地通知你训练'**
  String get settingsReminderSubtitle;

  /// No description provided for @notifWorkoutReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'该训练啦'**
  String get notifWorkoutReminderTitle;

  /// No description provided for @notifWorkoutReminderBody.
  ///
  /// In zh, this message translates to:
  /// **'到点啦，打开 Veloce 开始今天的训练吧。'**
  String get notifWorkoutReminderBody;

  /// No description provided for @dietTitle.
  ///
  /// In zh, this message translates to:
  /// **'饮食计划'**
  String get dietTitle;

  /// No description provided for @dietAddFood.
  ///
  /// In zh, this message translates to:
  /// **'手动添加'**
  String get dietAddFood;

  /// No description provided for @dietAiImport.
  ///
  /// In zh, this message translates to:
  /// **'AI 导入'**
  String get dietAiImport;

  /// No description provided for @dietEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'手动添加食物，或者用 AI 导入一份饮食计划。'**
  String get dietEmptyBody;

  /// No description provided for @dietTotalCalories.
  ///
  /// In zh, this message translates to:
  /// **'总热量'**
  String get dietTotalCalories;

  /// No description provided for @dietCaloriesUnit.
  ///
  /// In zh, this message translates to:
  /// **'{value} 千卡'**
  String dietCaloriesUnit(int value);

  /// No description provided for @dietProtein.
  ///
  /// In zh, this message translates to:
  /// **'蛋白质'**
  String get dietProtein;

  /// No description provided for @dietCarbs.
  ///
  /// In zh, this message translates to:
  /// **'碳水'**
  String get dietCarbs;

  /// No description provided for @dietFat.
  ///
  /// In zh, this message translates to:
  /// **'脂肪'**
  String get dietFat;

  /// No description provided for @dietMealBreakfast.
  ///
  /// In zh, this message translates to:
  /// **'早餐'**
  String get dietMealBreakfast;

  /// No description provided for @dietMealLunch.
  ///
  /// In zh, this message translates to:
  /// **'午餐'**
  String get dietMealLunch;

  /// No description provided for @dietMealDinner.
  ///
  /// In zh, this message translates to:
  /// **'晚餐'**
  String get dietMealDinner;

  /// No description provided for @dietMealSnack.
  ///
  /// In zh, this message translates to:
  /// **'加餐'**
  String get dietMealSnack;

  /// No description provided for @dietDeleteFood.
  ///
  /// In zh, this message translates to:
  /// **'删除食物'**
  String get dietDeleteFood;

  /// No description provided for @dietAddFoodTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加食物'**
  String get dietAddFoodTitle;

  /// No description provided for @dietEditFoodTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑食物'**
  String get dietEditFoodTitle;

  /// No description provided for @dietMealLabel.
  ///
  /// In zh, this message translates to:
  /// **'哪一餐'**
  String get dietMealLabel;

  /// No description provided for @dietFoodName.
  ///
  /// In zh, this message translates to:
  /// **'食物名称'**
  String get dietFoodName;

  /// No description provided for @dietFoodNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：燕麦粥'**
  String get dietFoodNameHint;

  /// No description provided for @dietCaloriesLabel.
  ///
  /// In zh, this message translates to:
  /// **'热量（千卡）'**
  String get dietCaloriesLabel;

  /// No description provided for @dietCaloriesInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请填写食物名称和大于 0 的热量'**
  String get dietCaloriesInvalid;

  /// No description provided for @dietProteinLabel.
  ///
  /// In zh, this message translates to:
  /// **'蛋白质（克，选填）'**
  String get dietProteinLabel;

  /// No description provided for @dietCarbsLabel.
  ///
  /// In zh, this message translates to:
  /// **'碳水（克，选填）'**
  String get dietCarbsLabel;

  /// No description provided for @dietFatLabel.
  ///
  /// In zh, this message translates to:
  /// **'脂肪（克，选填）'**
  String get dietFatLabel;

  /// No description provided for @dietSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get dietSave;

  /// No description provided for @dietCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get dietCancel;

  /// No description provided for @dietNoFoodsInMeal.
  ///
  /// In zh, this message translates to:
  /// **'还没有添加食物'**
  String get dietNoFoodsInMeal;

  /// No description provided for @dietAiTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 导入饮食计划'**
  String get dietAiTitle;

  /// No description provided for @dietAiPromptHeading.
  ///
  /// In zh, this message translates to:
  /// **'第 1 步：复制提示词给 AI'**
  String get dietAiPromptHeading;

  /// No description provided for @dietAiCopyPrompt.
  ///
  /// In zh, this message translates to:
  /// **'复制提示词'**
  String get dietAiCopyPrompt;

  /// No description provided for @dietAiPromptCopied.
  ///
  /// In zh, this message translates to:
  /// **'提示词已复制'**
  String get dietAiPromptCopied;

  /// No description provided for @dietAiPasteHeading.
  ///
  /// In zh, this message translates to:
  /// **'第 2 步：粘贴 AI 回复'**
  String get dietAiPasteHeading;

  /// No description provided for @dietAiPasteHint.
  ///
  /// In zh, this message translates to:
  /// **'粘贴 JSON 或文字，例如：早餐：燕麦粥 300千卡 蛋白质12g'**
  String get dietAiPasteHint;

  /// No description provided for @dietAiParse.
  ///
  /// In zh, this message translates to:
  /// **'解析预览'**
  String get dietAiParse;

  /// No description provided for @dietAiParseError.
  ///
  /// In zh, this message translates to:
  /// **'没能识别出饮食内容，请确认回复里写有每样食物的热量（千卡）'**
  String get dietAiParseError;

  /// No description provided for @dietAiEmptyInput.
  ///
  /// In zh, this message translates to:
  /// **'请先粘贴 AI 回复内容'**
  String get dietAiEmptyInput;

  /// No description provided for @dietAiPreviewHeading.
  ///
  /// In zh, this message translates to:
  /// **'将导入 {count} 条食物'**
  String dietAiPreviewHeading(int count);

  /// No description provided for @dietAiImportConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get dietAiImportConfirm;

  /// No description provided for @dietAiImportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {count} 条食物'**
  String dietAiImportSuccess(int count);

  /// No description provided for @dietImportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败，请重试'**
  String get dietImportFailed;

  /// No description provided for @prefFocusAreaCardio.
  ///
  /// In zh, this message translates to:
  /// **'有氧'**
  String get prefFocusAreaCardio;

  /// No description provided for @prefFocusAreaOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get prefFocusAreaOther;

  /// No description provided for @movementPatternPush.
  ///
  /// In zh, this message translates to:
  /// **'推'**
  String get movementPatternPush;

  /// No description provided for @movementPatternPull.
  ///
  /// In zh, this message translates to:
  /// **'拉'**
  String get movementPatternPull;

  /// No description provided for @movementPatternSquat.
  ///
  /// In zh, this message translates to:
  /// **'蹲'**
  String get movementPatternSquat;

  /// No description provided for @movementPatternHinge.
  ///
  /// In zh, this message translates to:
  /// **'髋铰链'**
  String get movementPatternHinge;

  /// No description provided for @movementPatternCore.
  ///
  /// In zh, this message translates to:
  /// **'核心'**
  String get movementPatternCore;

  /// No description provided for @exerciseTagStrength.
  ///
  /// In zh, this message translates to:
  /// **'力量'**
  String get exerciseTagStrength;

  /// No description provided for @exerciseTagStretch.
  ///
  /// In zh, this message translates to:
  /// **'拉伸'**
  String get exerciseTagStretch;

  /// No description provided for @exerciseTagPlyometrics.
  ///
  /// In zh, this message translates to:
  /// **'跳跃'**
  String get exerciseTagPlyometrics;

  /// No description provided for @exerciseTagWeightlifting.
  ///
  /// In zh, this message translates to:
  /// **'举重'**
  String get exerciseTagWeightlifting;

  /// No description provided for @exerciseTagStrongman.
  ///
  /// In zh, this message translates to:
  /// **'大力士'**
  String get exerciseTagStrongman;

  /// No description provided for @exerciseTagCardio.
  ///
  /// In zh, this message translates to:
  /// **'有氧'**
  String get exerciseTagCardio;

  /// No description provided for @exFilterDifficulty.
  ///
  /// In zh, this message translates to:
  /// **'难度'**
  String get exFilterDifficulty;

  /// No description provided for @exFilterPattern.
  ///
  /// In zh, this message translates to:
  /// **'动作模式'**
  String get exFilterPattern;

  /// No description provided for @exFilterEquipment.
  ///
  /// In zh, this message translates to:
  /// **'器械'**
  String get exFilterEquipment;

  /// No description provided for @equipmentBodyweightFilter.
  ///
  /// In zh, this message translates to:
  /// **'徒手'**
  String get equipmentBodyweightFilter;

  /// No description provided for @exBeginnerRecommendations.
  ///
  /// In zh, this message translates to:
  /// **'新手推荐'**
  String get exBeginnerRecommendations;

  /// No description provided for @exAllExercises.
  ///
  /// In zh, this message translates to:
  /// **'全部动作'**
  String get exAllExercises;

  /// No description provided for @runningTitle.
  ///
  /// In zh, this message translates to:
  /// **'跑步'**
  String get runningTitle;

  /// No description provided for @runningEntryTitle.
  ///
  /// In zh, this message translates to:
  /// **'跑步模式'**
  String get runningEntryTitle;

  /// No description provided for @runningEntrySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'GPS 记录轨迹、距离和配速'**
  String get runningEntrySubtitle;

  /// No description provided for @runningStart.
  ///
  /// In zh, this message translates to:
  /// **'开始跑步'**
  String get runningStart;

  /// No description provided for @runningPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get runningPause;

  /// No description provided for @runningResume.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get runningResume;

  /// No description provided for @runningFinish.
  ///
  /// In zh, this message translates to:
  /// **'结束并保存'**
  String get runningFinish;

  /// No description provided for @runningDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get runningDone;

  /// No description provided for @runningDiscard.
  ///
  /// In zh, this message translates to:
  /// **'放弃'**
  String get runningDiscard;

  /// No description provided for @runningCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get runningCancel;

  /// No description provided for @runningDiscardConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃本次跑步？'**
  String get runningDiscardConfirmTitle;

  /// No description provided for @runningDiscardConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'本次计时和轨迹不会保存。'**
  String get runningDiscardConfirmBody;

  /// No description provided for @runningFinishConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'结束并保存跑步？'**
  String get runningFinishConfirmTitle;

  /// No description provided for @runningFinishConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'确认后将保存本次计时、距离和 GPS 轨迹。'**
  String get runningFinishConfirmBody;

  /// No description provided for @runningDistance.
  ///
  /// In zh, this message translates to:
  /// **'距离'**
  String get runningDistance;

  /// No description provided for @runningDuration.
  ///
  /// In zh, this message translates to:
  /// **'时长'**
  String get runningDuration;

  /// No description provided for @runningPace.
  ///
  /// In zh, this message translates to:
  /// **'平均配速'**
  String get runningPace;

  /// No description provided for @runningPaceUnit.
  ///
  /// In zh, this message translates to:
  /// **'{pace} /公里'**
  String runningPaceUnit(String pace);

  /// No description provided for @runningGpsWaiting.
  ///
  /// In zh, this message translates to:
  /// **'正在等待 GPS 信号…'**
  String get runningGpsWaiting;

  /// No description provided for @runningMapAttribution.
  ///
  /// In zh, this message translates to:
  /// **'地图数据 © OpenStreetMap 贡献者 · © CARTO'**
  String get runningMapAttribution;

  /// No description provided for @runningSetupTitle.
  ///
  /// In zh, this message translates to:
  /// **'开跑前设置'**
  String get runningSetupTitle;

  /// No description provided for @runningSetupHint.
  ///
  /// In zh, this message translates to:
  /// **'建议允许定位「始终允许」，并把 Veloce 加入电池优化白名单，锁屏或切到后台也能持续记录轨迹。'**
  String get runningSetupHint;

  /// No description provided for @runningRequestPermission.
  ///
  /// In zh, this message translates to:
  /// **'开启定位权限'**
  String get runningRequestPermission;

  /// No description provided for @runningRequestBackgroundPermission.
  ///
  /// In zh, this message translates to:
  /// **'允许始终定位'**
  String get runningRequestBackgroundPermission;

  /// No description provided for @runningBatteryWhitelist.
  ///
  /// In zh, this message translates to:
  /// **'电池优化白名单'**
  String get runningBatteryWhitelist;

  /// No description provided for @runningOpenSettings.
  ///
  /// In zh, this message translates to:
  /// **'打开系统设置'**
  String get runningOpenSettings;

  /// No description provided for @runningOpenLocationSettings.
  ///
  /// In zh, this message translates to:
  /// **'打开定位开关'**
  String get runningOpenLocationSettings;

  /// No description provided for @runningPermissionWhileInUse.
  ///
  /// In zh, this message translates to:
  /// **'定位权限：使用期间允许（切后台可能停止记录）'**
  String get runningPermissionWhileInUse;

  /// No description provided for @runningPermissionAlways.
  ///
  /// In zh, this message translates to:
  /// **'定位权限：始终允许'**
  String get runningPermissionAlways;

  /// No description provided for @runningPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'定位权限：未允许'**
  String get runningPermissionDenied;

  /// No description provided for @runningPermissionChecking.
  ///
  /// In zh, this message translates to:
  /// **'定位权限检查中…'**
  String get runningPermissionChecking;

  /// No description provided for @runningStartErrorLocationDisabled.
  ///
  /// In zh, this message translates to:
  /// **'请先打开手机定位（GPS）。'**
  String get runningStartErrorLocationDisabled;

  /// No description provided for @runningStartErrorPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'没有定位权限，无法记录轨迹。请点上方「开启定位权限」。'**
  String get runningStartErrorPermissionDenied;

  /// No description provided for @runningStartErrorPermissionDeniedForever.
  ///
  /// In zh, this message translates to:
  /// **'定位权限被永久拒绝，请点「打开系统设置」手动允许定位。'**
  String get runningStartErrorPermissionDeniedForever;

  /// No description provided for @runningSaveError.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，记录还在；请再点一次「结束并保存」重试。'**
  String get runningSaveError;

  /// No description provided for @runningSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get runningSaved;

  /// No description provided for @runningSavedSummary.
  ///
  /// In zh, this message translates to:
  /// **'本次跑步已计入历史'**
  String get runningSavedSummary;

  /// No description provided for @runningHistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'最近跑步'**
  String get runningHistoryTitle;

  /// No description provided for @runningHistoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有跑步记录'**
  String get runningHistoryEmpty;

  /// No description provided for @runningNoMapPoints.
  ///
  /// In zh, this message translates to:
  /// **'还没有 GPS 轨迹点'**
  String get runningNoMapPoints;

  /// No description provided for @runningNotificationTitle.
  ///
  /// In zh, this message translates to:
  /// **'Veloce 正在记录跑步'**
  String get runningNotificationTitle;

  /// No description provided for @runningNotificationText.
  ///
  /// In zh, this message translates to:
  /// **'正在记录 GPS 轨迹'**
  String get runningNotificationText;

  /// No description provided for @settingsPrivacyPermLocation.
  ///
  /// In zh, this message translates to:
  /// **'• 定位与跑步轨迹（ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION / ACCESS_BACKGROUND_LOCATION / FOREGROUND_SERVICE_LOCATION / WAKE_LOCK）：仅在您主动开始跑步时使用，用于记录 GPS 轨迹、距离和配速；选择「始终允许」后可在锁屏或后台继续记录，轨迹只保存在本机，不用于广告或跟踪'**
  String get settingsPrivacyPermLocation;

  /// No description provided for @pfCardioDurationLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标时长'**
  String get pfCardioDurationLabel;

  /// No description provided for @pfCardioDistanceLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标距离'**
  String get pfCardioDistanceLabel;

  /// No description provided for @pfDecreaseCardioDuration.
  ///
  /// In zh, this message translates to:
  /// **'减少一分钟'**
  String get pfDecreaseCardioDuration;

  /// No description provided for @pfIncreaseCardioDuration.
  ///
  /// In zh, this message translates to:
  /// **'增加一分钟'**
  String get pfIncreaseCardioDuration;

  /// No description provided for @pfDecreaseCardioDistance.
  ///
  /// In zh, this message translates to:
  /// **'减少 100 米'**
  String get pfDecreaseCardioDistance;

  /// No description provided for @pfIncreaseCardioDistance.
  ///
  /// In zh, this message translates to:
  /// **'增加 100 米'**
  String get pfIncreaseCardioDistance;

  /// No description provided for @cardioMinutesShort.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get cardioMinutesShort;

  /// No description provided for @cardioKilometersShort.
  ///
  /// In zh, this message translates to:
  /// **'公里'**
  String get cardioKilometersShort;

  /// No description provided for @cardioMetersShort.
  ///
  /// In zh, this message translates to:
  /// **'米'**
  String get cardioMetersShort;

  /// No description provided for @cardioTargetDuration.
  ///
  /// In zh, this message translates to:
  /// **'目标 {minutes} 分钟'**
  String cardioTargetDuration(int minutes);

  /// No description provided for @cardioTargetDistanceKm.
  ///
  /// In zh, this message translates to:
  /// **'目标 {km} 公里'**
  String cardioTargetDistanceKm(String km);

  /// No description provided for @cardioDistanceKmValue.
  ///
  /// In zh, this message translates to:
  /// **'{km} 公里'**
  String cardioDistanceKmValue(String km);

  /// No description provided for @cardioDistanceMetersValue.
  ///
  /// In zh, this message translates to:
  /// **'{meters} 米'**
  String cardioDistanceMetersValue(int meters);

  /// No description provided for @trainingCardioTarget.
  ///
  /// In zh, this message translates to:
  /// **'有氧目标'**
  String get trainingCardioTarget;

  /// No description provided for @trainingCardioInProgress.
  ///
  /// In zh, this message translates to:
  /// **'有氧 · 进行中'**
  String get trainingCardioInProgress;

  /// No description provided for @trainingCardioPaused.
  ///
  /// In zh, this message translates to:
  /// **'有氧 · 已暂停'**
  String get trainingCardioPaused;

  /// No description provided for @trainingFinishCardio.
  ///
  /// In zh, this message translates to:
  /// **'结束有氧'**
  String get trainingFinishCardio;

  /// No description provided for @trainingCardioDistanceTitle.
  ///
  /// In zh, this message translates to:
  /// **'记录本次距离'**
  String get trainingCardioDistanceTitle;

  /// No description provided for @trainingCardioDurationLabel.
  ///
  /// In zh, this message translates to:
  /// **'本次时长'**
  String get trainingCardioDurationLabel;

  /// No description provided for @trainingCardioDistanceFieldLabel.
  ///
  /// In zh, this message translates to:
  /// **'完成距离'**
  String get trainingCardioDistanceFieldLabel;

  /// No description provided for @trainingCardioUnitLabel.
  ///
  /// In zh, this message translates to:
  /// **'单位'**
  String get trainingCardioUnitLabel;

  /// No description provided for @trainingCardioDistanceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入大于 0 的距离'**
  String get trainingCardioDistanceInvalid;

  /// No description provided for @trainingCardioDistanceSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get trainingCardioDistanceSave;

  /// No description provided for @trainingSavedCardio.
  ///
  /// In zh, this message translates to:
  /// **'有氧已保存 · {summary}'**
  String trainingSavedCardio(String summary);

  /// No description provided for @widgetProgressSummaryCardio.
  ///
  /// In zh, this message translates to:
  /// **'{name} · {target}'**
  String widgetProgressSummaryCardio(String name, String target);

  /// No description provided for @planDetailCardioDuration.
  ///
  /// In zh, this message translates to:
  /// **'目标时长 {minutes} 分钟'**
  String planDetailCardioDuration(int minutes);

  /// No description provided for @planDetailCardioDistance.
  ///
  /// In zh, this message translates to:
  /// **'目标距离 {distance}'**
  String planDetailCardioDistance(String distance);

  /// No description provided for @recDetailStatCardioTime.
  ///
  /// In zh, this message translates to:
  /// **'有氧时长'**
  String get recDetailStatCardioTime;

  /// No description provided for @recDetailStatCardioDistance.
  ///
  /// In zh, this message translates to:
  /// **'有氧距离'**
  String get recDetailStatCardioDistance;

  /// No description provided for @recDetailStatCardioPace.
  ///
  /// In zh, this message translates to:
  /// **'平均配速'**
  String get recDetailStatCardioPace;

  /// No description provided for @statsCardioSection.
  ///
  /// In zh, this message translates to:
  /// **'有氧统计'**
  String get statsCardioSection;

  /// No description provided for @statsCardioTotalDuration.
  ///
  /// In zh, this message translates to:
  /// **'总有氧时长'**
  String get statsCardioTotalDuration;

  /// No description provided for @statsCardioTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'总距离'**
  String get statsCardioTotalDistance;

  /// No description provided for @statsCardioAvgPace.
  ///
  /// In zh, this message translates to:
  /// **'平均配速'**
  String get statsCardioAvgPace;

  /// No description provided for @runningGo.
  ///
  /// In zh, this message translates to:
  /// **'GO'**
  String get runningGo;

  /// No description provided for @runningPrepTitle.
  ///
  /// In zh, this message translates to:
  /// **'准备好，去跑一段'**
  String get runningPrepTitle;

  /// No description provided for @runningPrepSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'定位就绪后，Veloce 会记录你的路线、距离和配速。'**
  String get runningPrepSubtitle;

  /// No description provided for @cardioModeRunning.
  ///
  /// In zh, this message translates to:
  /// **'跑步模式'**
  String get cardioModeRunning;

  /// No description provided for @cardioModeWalking.
  ///
  /// In zh, this message translates to:
  /// **'快走模式'**
  String get cardioModeWalking;

  /// No description provided for @cardioModeSwimming.
  ///
  /// In zh, this message translates to:
  /// **'游泳模式'**
  String get cardioModeSwimming;

  /// No description provided for @runningStartWalking.
  ///
  /// In zh, this message translates to:
  /// **'开始快走'**
  String get runningStartWalking;

  /// No description provided for @runningStartSwimming.
  ///
  /// In zh, this message translates to:
  /// **'开始游泳'**
  String get runningStartSwimming;

  /// No description provided for @walkingPrepTitle.
  ///
  /// In zh, this message translates to:
  /// **'准备好，出去快走'**
  String get walkingPrepTitle;

  /// No description provided for @swimmingPrepTitle.
  ///
  /// In zh, this message translates to:
  /// **'准备好，下水游一趟'**
  String get swimmingPrepTitle;

  /// No description provided for @swimmingPrepSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'点击开始计时，结束时录入本次游泳距离。'**
  String get swimmingPrepSubtitle;

  /// No description provided for @swimmingPrepHint.
  ///
  /// In zh, this message translates to:
  /// **'室内泳池同样可以计时；结束时输入距离，帮你记下这一趟。'**
  String get swimmingPrepHint;

  /// No description provided for @swimmingActiveHint.
  ///
  /// In zh, this message translates to:
  /// **'保持节奏，结束时录入本次距离。'**
  String get swimmingActiveHint;

  /// No description provided for @runningHistoryTitleWalking.
  ///
  /// In zh, this message translates to:
  /// **'最近快走'**
  String get runningHistoryTitleWalking;

  /// No description provided for @runningHistoryTitleSwimming.
  ///
  /// In zh, this message translates to:
  /// **'最近游泳'**
  String get runningHistoryTitleSwimming;

  /// No description provided for @runningHistoryEmptyWalking.
  ///
  /// In zh, this message translates to:
  /// **'还没有快走记录'**
  String get runningHistoryEmptyWalking;

  /// No description provided for @runningHistoryEmptySwimming.
  ///
  /// In zh, this message translates to:
  /// **'还没有游泳记录'**
  String get runningHistoryEmptySwimming;

  /// No description provided for @runningGpsSearching.
  ///
  /// In zh, this message translates to:
  /// **'正在搜索 GPS…'**
  String get runningGpsSearching;

  /// No description provided for @runningGpsLocked.
  ///
  /// In zh, this message translates to:
  /// **'GPS 已定位'**
  String get runningGpsLocked;

  /// No description provided for @runningGpsAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'当前精度 ±{accuracy} 米'**
  String runningGpsAccuracy(int accuracy);

  /// No description provided for @runningGpsLocating.
  ///
  /// In zh, this message translates to:
  /// **'定位中…'**
  String get runningGpsLocating;

  /// No description provided for @runningGpsUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'GPS 暂不可用，请检查定位开关/权限'**
  String get runningGpsUnavailable;

  /// No description provided for @runningGuidePrecise.
  ///
  /// In zh, this message translates to:
  /// **'精确位置：定位权限里打开「精确位置」'**
  String get runningGuidePrecise;

  /// No description provided for @runningGuideBackground.
  ///
  /// In zh, this message translates to:
  /// **'始终允许：锁屏或切到后台也能继续记录'**
  String get runningGuideBackground;

  /// No description provided for @runningGuideBattery.
  ///
  /// In zh, this message translates to:
  /// **'电池优化白名单：点下方按钮，把 Veloce 加进白名单'**
  String get runningGuideBattery;

  /// No description provided for @settingsMyProfileTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的资料'**
  String get settingsMyProfileTitle;

  /// No description provided for @settingsMyProfileSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'个人资料与 AI 训练偏好，一页管理'**
  String get settingsMyProfileSubtitle;

  /// No description provided for @settingsTrainingSection.
  ///
  /// In zh, this message translates to:
  /// **'训练'**
  String get settingsTrainingSection;

  /// No description provided for @settingsRestReminderGroup.
  ///
  /// In zh, this message translates to:
  /// **'休息提醒'**
  String get settingsRestReminderGroup;

  /// No description provided for @settingsAboutVeloce.
  ///
  /// In zh, this message translates to:
  /// **'关于 Veloce'**
  String get settingsAboutVeloce;

  /// No description provided for @settingsAboutVeloceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'版本、更新、隐私政策、开源许可与致谢'**
  String get settingsAboutVeloceSubtitle;

  /// No description provided for @profileGenderLabel.
  ///
  /// In zh, this message translates to:
  /// **'性别'**
  String get profileGenderLabel;

  /// No description provided for @profileGenderMale.
  ///
  /// In zh, this message translates to:
  /// **'男'**
  String get profileGenderMale;

  /// No description provided for @profileGenderFemale.
  ///
  /// In zh, this message translates to:
  /// **'女'**
  String get profileGenderFemale;

  /// No description provided for @aboutCheckUpdate.
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get aboutCheckUpdate;

  /// No description provided for @aboutCheckingUpdate.
  ///
  /// In zh, this message translates to:
  /// **'正在检查更新…'**
  String get aboutCheckingUpdate;

  /// No description provided for @aboutUpToDate.
  ///
  /// In zh, this message translates to:
  /// **'已是最新版本'**
  String get aboutUpToDate;

  /// No description provided for @aboutUpdateAvailableTitle.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 v{version}'**
  String aboutUpdateAvailableTitle(String version);

  /// No description provided for @aboutUpdateAvailableBody.
  ///
  /// In zh, this message translates to:
  /// **'当前版本 {current}，最新版本 {latest}。前往 GitHub 查看并下载更新？'**
  String aboutUpdateAvailableBody(String current, String latest);

  /// No description provided for @aboutDownloadUpdate.
  ///
  /// In zh, this message translates to:
  /// **'前往下载'**
  String get aboutDownloadUpdate;

  /// No description provided for @aboutUpdateCheckFailed.
  ///
  /// In zh, this message translates to:
  /// **'检查更新失败，请检查网络后重试'**
  String get aboutUpdateCheckFailed;

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In zh, this message translates to:
  /// **'开源许可'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @aboutAcknowledgements.
  ///
  /// In zh, this message translates to:
  /// **'致谢'**
  String get aboutAcknowledgements;

  /// No description provided for @aboutLinkOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开链接，已复制到剪贴板'**
  String get aboutLinkOpenFailed;

  /// No description provided for @aboutOpenGitHub.
  ///
  /// In zh, this message translates to:
  /// **'打开 GitHub 仓库'**
  String get aboutOpenGitHub;

  /// No description provided for @pfScheduleHeading.
  ///
  /// In zh, this message translates to:
  /// **'排期方式'**
  String get pfScheduleHeading;

  /// No description provided for @pfScheduleToday.
  ///
  /// In zh, this message translates to:
  /// **'只今天'**
  String get pfScheduleToday;

  /// No description provided for @pfScheduleTodayHint.
  ///
  /// In zh, this message translates to:
  /// **'只安排今天，不自动重复'**
  String get pfScheduleTodayHint;

  /// No description provided for @pfScheduleWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每周同步'**
  String get pfScheduleWeekly;

  /// No description provided for @pfScheduleWeeklyHint.
  ///
  /// In zh, this message translates to:
  /// **'以后每周的今天都按这个计划练'**
  String get pfScheduleWeeklyHint;

  /// No description provided for @pfTransitionRestHeading.
  ///
  /// In zh, this message translates to:
  /// **'动作之间的休息'**
  String get pfTransitionRestHeading;

  /// No description provided for @pfTransitionRestHint.
  ///
  /// In zh, this message translates to:
  /// **'每个动作衔接可单独设置，没设的沿用计划默认休息'**
  String get pfTransitionRestHint;

  /// No description provided for @pfTransitionRestPickTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置过渡休息时长'**
  String get pfTransitionRestPickTitle;

  /// No description provided for @aiCardioTargetMissing.
  ///
  /// In zh, this message translates to:
  /// **'未填有氧目标（时长或距离）'**
  String get aiCardioTargetMissing;

  /// No description provided for @caloriesTitle.
  ///
  /// In zh, this message translates to:
  /// **'今日热量'**
  String get caloriesTitle;

  /// No description provided for @caloriesIntake.
  ///
  /// In zh, this message translates to:
  /// **'摄入'**
  String get caloriesIntake;

  /// No description provided for @caloriesExpenditure.
  ///
  /// In zh, this message translates to:
  /// **'消耗'**
  String get caloriesExpenditure;

  /// No description provided for @caloriesDeficit.
  ///
  /// In zh, this message translates to:
  /// **'缺口'**
  String get caloriesDeficit;

  /// No description provided for @caloriesSurplus.
  ///
  /// In zh, this message translates to:
  /// **'盈余 {kcal} 千卡'**
  String caloriesSurplus(int kcal);

  /// No description provided for @caloriesEstimateDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'估算，仅供参考'**
  String get caloriesEstimateDisclaimer;

  /// No description provided for @caloriesExerciseEstimate.
  ///
  /// In zh, this message translates to:
  /// **'约 {kcal} 千卡 · 估算，仅供参考'**
  String caloriesExerciseEstimate(int kcal);

  /// No description provided for @caloriesProfileIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'完善性别、年龄、身高、体重后估算'**
  String get caloriesProfileIncomplete;

  /// No description provided for @caloriesBmr.
  ///
  /// In zh, this message translates to:
  /// **'基础代谢'**
  String get caloriesBmr;

  /// No description provided for @caloriesDailyActivity.
  ///
  /// In zh, this message translates to:
  /// **'日常活动'**
  String get caloriesDailyActivity;

  /// No description provided for @caloriesWorkout.
  ///
  /// In zh, this message translates to:
  /// **'训练消耗'**
  String get caloriesWorkout;

  /// No description provided for @caloriesDailyTotal.
  ///
  /// In zh, this message translates to:
  /// **'每日总消耗'**
  String get caloriesDailyTotal;

  /// No description provided for @historyCaloriesEstimate.
  ///
  /// In zh, this message translates to:
  /// **'约 {kcal} 千卡'**
  String historyCaloriesEstimate(int kcal);

  /// No description provided for @caloriesNeedWeight.
  ///
  /// In zh, this message translates to:
  /// **'完善体重后估算'**
  String get caloriesNeedWeight;

  /// No description provided for @planDetailSetsSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{sets} 组 × {seconds} 秒/组'**
  String planDetailSetsSeconds(int sets, int seconds);

  /// No description provided for @widgetProgressSummaryHold.
  ///
  /// In zh, this message translates to:
  /// **'{name} {current}/{total}组 · {seconds}秒/组'**
  String widgetProgressSummaryHold(
    String name,
    int current,
    int total,
    int seconds,
  );

  /// No description provided for @pfTargetSecondsLabel.
  ///
  /// In zh, this message translates to:
  /// **'每组秒数'**
  String get pfTargetSecondsLabel;

  /// No description provided for @aiHoldTarget.
  ///
  /// In zh, this message translates to:
  /// **'{seconds} 秒/组'**
  String aiHoldTarget(int seconds);

  /// No description provided for @pfScheduleWeeklyDaysLabel.
  ///
  /// In zh, this message translates to:
  /// **'选择每周重复的星期（可多选）'**
  String get pfScheduleWeeklyDaysLabel;

  /// No description provided for @pfScheduleSelectWeekdayRequired.
  ///
  /// In zh, this message translates to:
  /// **'至少选一天'**
  String get pfScheduleSelectWeekdayRequired;

  /// No description provided for @aiEditWeekdays.
  ///
  /// In zh, this message translates to:
  /// **'调整星期'**
  String get aiEditWeekdays;

  /// No description provided for @trainingRestEnded.
  ///
  /// In zh, this message translates to:
  /// **'休息结束'**
  String get trainingRestEnded;

  /// No description provided for @trainingRestEndedHint.
  ///
  /// In zh, this message translates to:
  /// **'长按 1 秒确认开始下一组'**
  String get trainingRestEndedHint;

  /// No description provided for @trainingPrepareCountdown.
  ///
  /// In zh, this message translates to:
  /// **'准备'**
  String get trainingPrepareCountdown;

  /// No description provided for @settingsFeedback.
  ///
  /// In zh, this message translates to:
  /// **'意见反馈'**
  String get settingsFeedback;

  /// No description provided for @settingsFeedbackSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'发邮件或去 GitHub 提 Issue'**
  String get settingsFeedbackSubtitle;

  /// No description provided for @feedbackMailSubject.
  ///
  /// In zh, this message translates to:
  /// **'意见反馈'**
  String get feedbackMailSubject;

  /// No description provided for @feedbackIntro.
  ///
  /// In zh, this message translates to:
  /// **'遇到问题或有建议，欢迎告诉 Leo。'**
  String get feedbackIntro;

  /// No description provided for @feedbackEmailTitle.
  ///
  /// In zh, this message translates to:
  /// **'发邮件反馈'**
  String get feedbackEmailTitle;

  /// No description provided for @feedbackEmailSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'主题会自动带上 App 版本'**
  String get feedbackEmailSubtitle;

  /// No description provided for @feedbackIssueTitle.
  ///
  /// In zh, this message translates to:
  /// **'去 GitHub 提交 Issue'**
  String get feedbackIssueTitle;

  /// No description provided for @feedbackIssueSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'适合反馈 Bug、功能建议'**
  String get feedbackIssueSubtitle;

  /// No description provided for @feedbackCopyEmail.
  ///
  /// In zh, this message translates to:
  /// **'复制邮箱'**
  String get feedbackCopyEmail;

  /// No description provided for @statsBodyData.
  ///
  /// In zh, this message translates to:
  /// **'身体数据'**
  String get statsBodyData;

  /// No description provided for @statsBodyDataSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'记录体重、体脂、腰围，查看趋势'**
  String get statsBodyDataSubtitle;

  /// No description provided for @bodyDataWeight.
  ///
  /// In zh, this message translates to:
  /// **'体重（kg）'**
  String get bodyDataWeight;

  /// No description provided for @bodyDataBodyFat.
  ///
  /// In zh, this message translates to:
  /// **'体脂率（%）'**
  String get bodyDataBodyFat;

  /// No description provided for @bodyDataWaist.
  ///
  /// In zh, this message translates to:
  /// **'腰围（cm）'**
  String get bodyDataWaist;

  /// No description provided for @bodyDataAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加记录'**
  String get bodyDataAdd;

  /// No description provided for @bodyDataEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有身体数据，记下第一条吧'**
  String get bodyDataEmpty;

  /// No description provided for @bodyDataAtLeastOne.
  ///
  /// In zh, this message translates to:
  /// **'至少填一项'**
  String get bodyDataAtLeastOne;

  /// No description provided for @bodyDataInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的数值'**
  String get bodyDataInvalid;

  /// No description provided for @bodyDataDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除记录'**
  String get bodyDataDelete;

  /// No description provided for @bodyDataNoTrend.
  ///
  /// In zh, this message translates to:
  /// **'至少两条记录后显示趋势图'**
  String get bodyDataNoTrend;

  /// No description provided for @trainingLastBest.
  ///
  /// In zh, this message translates to:
  /// **'上次：{weight}kg × {reps}次'**
  String trainingLastBest(String weight, int reps);

  /// No description provided for @trainingLastBodyweight.
  ///
  /// In zh, this message translates to:
  /// **'上次：自重 × {reps}次'**
  String trainingLastBodyweight(int reps);

  /// No description provided for @trainingIncreaseHint.
  ///
  /// In zh, this message translates to:
  /// **'上次完成目标，这次可以试试加重'**
  String get trainingIncreaseHint;

  /// No description provided for @trainingExerciseMenu.
  ///
  /// In zh, this message translates to:
  /// **'动作选项'**
  String get trainingExerciseMenu;

  /// No description provided for @trainingReplaceExercise.
  ///
  /// In zh, this message translates to:
  /// **'替换动作'**
  String get trainingReplaceExercise;

  /// No description provided for @trainingSkipExercise.
  ///
  /// In zh, this message translates to:
  /// **'跳过这个动作'**
  String get trainingSkipExercise;

  /// No description provided for @trainingSkipExerciseConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'跳过这个动作？'**
  String get trainingSkipExerciseConfirmTitle;

  /// No description provided for @trainingSkipExerciseConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'本动作会跳过，不记录完成组，不影响其他动作。'**
  String get trainingSkipExerciseConfirmBody;

  /// No description provided for @trainingNoAlternativeExercise.
  ///
  /// In zh, this message translates to:
  /// **'没有可替换的动作'**
  String get trainingNoAlternativeExercise;

  /// No description provided for @trainingAddRpeNote.
  ///
  /// In zh, this message translates to:
  /// **'记录 RPE / 备注'**
  String get trainingAddRpeNote;

  /// No description provided for @trainingRpeSummary.
  ///
  /// In zh, this message translates to:
  /// **'RPE {rpe} · {note}'**
  String trainingRpeSummary(int rpe, String note);

  /// No description provided for @trainingRpeTitle.
  ///
  /// In zh, this message translates to:
  /// **'这次训练感觉如何？'**
  String get trainingRpeTitle;

  /// No description provided for @trainingRpeHint.
  ///
  /// In zh, this message translates to:
  /// **'RPE 1–10：1 很轻松，10 极限'**
  String get trainingRpeHint;

  /// No description provided for @trainingNoteLabel.
  ///
  /// In zh, this message translates to:
  /// **'训练备注'**
  String get trainingNoteLabel;

  /// No description provided for @trainingNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'写点什么，比如状态、失误或下次注意'**
  String get trainingNoteHint;

  /// No description provided for @completedShareSummary.
  ///
  /// In zh, this message translates to:
  /// **'分享总结'**
  String get completedShareSummary;

  /// No description provided for @completedShareSubject.
  ///
  /// In zh, this message translates to:
  /// **'Veloce 训练总结'**
  String get completedShareSubject;

  /// No description provided for @trainingSavedDuration.
  ///
  /// In zh, this message translates to:
  /// **'训练时长 {duration}'**
  String trainingSavedDuration(String duration);

  /// No description provided for @exerciseDemoBadge.
  ///
  /// In zh, this message translates to:
  /// **'动作示范 · 自动播放'**
  String get exerciseDemoBadge;

  /// No description provided for @toolsTitle.
  ///
  /// In zh, this message translates to:
  /// **'工具'**
  String get toolsTitle;

  /// No description provided for @hiitTitle.
  ///
  /// In zh, this message translates to:
  /// **'HIIT / Tabata'**
  String get hiitTitle;

  /// No description provided for @hiitTabata.
  ///
  /// In zh, this message translates to:
  /// **'Tabata'**
  String get hiitTabata;

  /// No description provided for @hiitCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义 HIIT'**
  String get hiitCustom;

  /// No description provided for @hiitWork.
  ///
  /// In zh, this message translates to:
  /// **'运动（秒）'**
  String get hiitWork;

  /// No description provided for @hiitRest.
  ///
  /// In zh, this message translates to:
  /// **'休息（秒）'**
  String get hiitRest;

  /// No description provided for @hiitRounds.
  ///
  /// In zh, this message translates to:
  /// **'轮数'**
  String get hiitRounds;

  /// No description provided for @hiitReady.
  ///
  /// In zh, this message translates to:
  /// **'准备开始'**
  String get hiitReady;

  /// No description provided for @hiitWorkPhase.
  ///
  /// In zh, this message translates to:
  /// **'运动'**
  String get hiitWorkPhase;

  /// No description provided for @hiitRestPhase.
  ///
  /// In zh, this message translates to:
  /// **'休息'**
  String get hiitRestPhase;

  /// No description provided for @hiitDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get hiitDone;

  /// No description provided for @hiitStart.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get hiitStart;

  /// No description provided for @hiitPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get hiitPause;

  /// No description provided for @hiitReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get hiitReset;

  /// No description provided for @hiitRoundProgress.
  ///
  /// In zh, this message translates to:
  /// **'第 {current} / {total} 轮'**
  String hiitRoundProgress(int current, int total);

  /// No description provided for @reportsTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练报告'**
  String get reportsTitle;

  /// No description provided for @reportsWeekly.
  ///
  /// In zh, this message translates to:
  /// **'周报'**
  String get reportsWeekly;

  /// No description provided for @reportsMonthly.
  ///
  /// In zh, this message translates to:
  /// **'月报'**
  String get reportsMonthly;

  /// No description provided for @reportsYearly.
  ///
  /// In zh, this message translates to:
  /// **'年报'**
  String get reportsYearly;

  /// No description provided for @reportsStreakDays.
  ///
  /// In zh, this message translates to:
  /// **'连续打卡 {days} 天'**
  String reportsStreakDays(int days);

  /// No description provided for @reportsSessions.
  ///
  /// In zh, this message translates to:
  /// **'训练次数'**
  String get reportsSessions;

  /// No description provided for @reportsDuration.
  ///
  /// In zh, this message translates to:
  /// **'训练时长'**
  String get reportsDuration;

  /// No description provided for @reportsTotalSets.
  ///
  /// In zh, this message translates to:
  /// **'完成组数'**
  String get reportsTotalSets;

  /// No description provided for @reportsVolume.
  ///
  /// In zh, this message translates to:
  /// **'训练容量'**
  String get reportsVolume;

  /// No description provided for @settingsPrivacyPermInstallPackages.
  ///
  /// In zh, this message translates to:
  /// **'• 安装应用（REQUEST_INSTALL_PACKAGES）：仅用于在 App 内下载更新后调起系统安装界面；是否允许安装未知应用由你在系统设置中决定'**
  String get settingsPrivacyPermInstallPackages;

  /// No description provided for @aboutUpdateNotesTitle.
  ///
  /// In zh, this message translates to:
  /// **'更新说明'**
  String get aboutUpdateNotesTitle;

  /// No description provided for @aboutUpdateNow.
  ///
  /// In zh, this message translates to:
  /// **'立即更新'**
  String get aboutUpdateNow;

  /// No description provided for @aboutUpdateLater.
  ///
  /// In zh, this message translates to:
  /// **'稍后'**
  String get aboutUpdateLater;

  /// No description provided for @aboutDownloadStarting.
  ///
  /// In zh, this message translates to:
  /// **'正在准备下载…'**
  String get aboutDownloadStarting;

  /// No description provided for @aboutDownloadProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在下载更新…'**
  String get aboutDownloadProgress;

  /// No description provided for @aboutDownloadBackground.
  ///
  /// In zh, this message translates to:
  /// **'后台下载'**
  String get aboutDownloadBackground;

  /// No description provided for @aboutDownloadCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消下载'**
  String get aboutDownloadCancel;

  /// No description provided for @aboutDownloadRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get aboutDownloadRetry;

  /// No description provided for @aboutDownloadFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'下载失败：{error}'**
  String aboutDownloadFailedDetail(String error);

  /// No description provided for @aboutDownloadSuccess.
  ///
  /// In zh, this message translates to:
  /// **'下载完成，正在打开系统安装界面…'**
  String get aboutDownloadSuccess;

  /// No description provided for @aboutDownloadPermission.
  ///
  /// In zh, this message translates to:
  /// **'请在系统设置中允许 Veloce 安装未知应用，返回后继续安装'**
  String get aboutDownloadPermission;

  /// No description provided for @aboutDownloadInstallFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开系统安装界面，请重试'**
  String get aboutDownloadInstallFailed;

  /// No description provided for @aboutDownloadChecksum.
  ///
  /// In zh, this message translates to:
  /// **'安装包校验失败，请重试'**
  String get aboutDownloadChecksum;

  /// No description provided for @aboutDownloadMirror.
  ///
  /// In zh, this message translates to:
  /// **'直连较慢，已自动切换镜像下载'**
  String get aboutDownloadMirror;

  /// No description provided for @aboutInstallUpdate.
  ///
  /// In zh, this message translates to:
  /// **'安装'**
  String get aboutInstallUpdate;

  /// No description provided for @runningGpsLocatingMap.
  ///
  /// In zh, this message translates to:
  /// **'正在定位…'**
  String get runningGpsLocatingMap;

  /// No description provided for @runningGpsWeak.
  ///
  /// In zh, this message translates to:
  /// **'信号弱，去开阔处'**
  String get runningGpsWeak;

  /// No description provided for @runningGpsReady.
  ///
  /// In zh, this message translates to:
  /// **'GPS 信号良好，可以开跑'**
  String get runningGpsReady;

  /// No description provided for @runningRecenter.
  ///
  /// In zh, this message translates to:
  /// **'回到当前位置'**
  String get runningRecenter;

  /// No description provided for @aiImportConfirmUnmatched.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 个动作未匹配，将保留为「无详情」，导入后可在计划详情里点「重新匹配动作」。'**
  String aiImportConfirmUnmatched(int count);

  /// No description provided for @planRematchAction.
  ///
  /// In zh, this message translates to:
  /// **'重新匹配动作'**
  String get planRematchAction;

  /// No description provided for @planRematching.
  ///
  /// In zh, this message translates to:
  /// **'正在重新匹配…'**
  String get planRematching;

  /// No description provided for @planRematchSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已补全 {count} 个动作的详情和部位'**
  String planRematchSuccess(int count);

  /// No description provided for @planRematchNone.
  ///
  /// In zh, this message translates to:
  /// **'当前库仍匹配不到这些动作'**
  String get planRematchNone;

  /// No description provided for @planRematchFailed.
  ///
  /// In zh, this message translates to:
  /// **'重新匹配失败，请重试'**
  String get planRematchFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
