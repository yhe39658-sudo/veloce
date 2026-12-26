// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Veloce';

  @override
  String get navPlans => 'Plans';

  @override
  String get navHistory => 'History';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get navTimer => 'Timer';

  @override
  String timerSecondsRemaining(int seconds) {
    return '${seconds}s remaining';
  }

  @override
  String get timerInProgress => 'In Progress';

  @override
  String get timerReady => 'Ready';

  @override
  String get timerCompletedSets => 'Completed Sets';

  @override
  String get timerReset => 'Reset Timer';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerStart => 'Start';

  @override
  String get timerSkipSet => 'Skip Set';

  @override
  String timerSecondsLabel(int seconds) {
    return '${seconds}s';
  }

  @override
  String trainingNextExercise(String name) {
    return 'Next: $name';
  }

  @override
  String get trainingNextDone => 'Next: Done';

  @override
  String get trainingRestCountdown => 'Rest Countdown';

  @override
  String get trainingExercising => 'Exercising';

  @override
  String get trainingRestDuration => 'Rest Duration';

  @override
  String get trainingCheckIn => 'Check in';

  @override
  String get trainingCheckedIn => 'Checked in';

  @override
  String trainingCheckInSuccess(int days) {
    return 'Checked in · $days-day streak';
  }

  @override
  String trainingCheckInAlready(int days) {
    return 'Already checked in today · $days-day streak';
  }

  @override
  String trainingExerciseProgress(String name, int set) {
    return '$name · Set $set · Exercise';
  }

  @override
  String trainingSetExercising(int set) {
    return 'Set $set · Exercising';
  }

  @override
  String trainingExerciseRest(String name, int set) {
    return '$name · $set sets done · Resting';
  }

  @override
  String trainingSetRest(int set) {
    return 'Set $set · Resting';
  }

  @override
  String get trainingCompleted => 'Training Complete';

  @override
  String trainingSetPaused(int set) {
    return 'Set $set · Paused';
  }

  @override
  String trainingPlanReady(String name) {
    return '$name · Ready';
  }

  @override
  String get trainingReady => 'Ready';

  @override
  String trainingSetCount(int set) {
    return '$set sets';
  }

  @override
  String get trainingStartExercise => 'Start';

  @override
  String get trainingRest => 'Rest';

  @override
  String get trainingContinue => 'Continue';

  @override
  String get trainingSkipRest => 'Skip Rest';

  @override
  String get trainingSave => 'Save';

  @override
  String get trainingNoPlan => 'No plan yet, create one first';

  @override
  String get trainingNoPlanAction => 'Create One';

  @override
  String get trainingPlanAction => 'Plan';

  @override
  String get trainingSelectPlan => 'Select Plan';

  @override
  String get trainingCancelPlan => 'Cancel Plan';

  @override
  String get trainingSwitchPlanTitle => 'End current workout?';

  @override
  String get trainingSwitchPlanBody =>
      'A workout is in progress. Starting a new plan will end it and discard the current progress.';

  @override
  String get trainingSwitchPlanConfirm => 'End & start new plan';

  @override
  String trainingTodayPlan(String name) {
    return 'Today: $name';
  }

  @override
  String get aiPrefsHint =>
      'Want plans that fit you? Set your training preferences first';

  @override
  String get aiPrefsHintAction => 'Set up';

  @override
  String get aiPrefsPrefilled => 'Pre-filled from your training preferences';

  @override
  String get onboardingPage1Title => 'Rest, timed for you';

  @override
  String get onboardingPage1Body =>
      '30/60/90/120s presets with a reminder when rest is over';

  @override
  String get onboardingPage2Title => 'Train to a plan';

  @override
  String get onboardingPage2Body =>
      'Generate one with AI in a minute, or build your own';

  @override
  String get onboardingPage3Title => 'Every set counts';

  @override
  String get onboardingPage3Body =>
      'Log reps and weight; history and stats show your progress';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingCta => 'Create your first plan';

  @override
  String trainingPlanSummary(int exerciseCount, int totalSets) {
    return '$exerciseCount exercises · $totalSets sets';
  }

  @override
  String trainingSavedDetail(int sets, String duration) {
    return 'Saved: $sets sets, $duration total';
  }

  @override
  String trainingSavedCompleted(int sets, String duration) {
    return 'Saved: $sets sets complete, $duration total';
  }

  @override
  String get notifNextSet => 'Get ready for the next set!';

  @override
  String get notifRestDone => 'Rest time over!';

  @override
  String get soundDefault => 'Default';

  @override
  String get soundBeep => 'Beep';

  @override
  String get soundRing => 'Ring';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundWhistle => 'Whistle';

  @override
  String get recReps => 'Reps';

  @override
  String get recSkip => 'Skip';

  @override
  String get recSave => 'Save';

  @override
  String get recWeightKg => 'Weight (kg)';

  @override
  String get recAddedWeightKg => 'Added Weight (kg)';

  @override
  String get recBodyweightOnly => '0 = bodyweight only';

  @override
  String get recInvalidInput => 'Please enter valid weight and reps';

  @override
  String get recRecordData => 'Record Workout Data';

  @override
  String get recScrollHint => 'Scroll to select reps, enter weight';

  @override
  String get recAdded => 'Added';

  @override
  String get calPrevMonth => 'Previous month';

  @override
  String get calNextMonth => 'Next month';

  @override
  String get oemSectionTitle => 'OEM Background Manager';

  @override
  String oemCardTitle(String name) {
    return '$name Power Manager';
  }

  @override
  String oemExplanation(String name) {
    return 'Your $name phone has its own power management that may override the standard battery whitelist. Tap below and allow this app to run in the background.';
  }

  @override
  String get oemFlowHint =>
      'Tip: complete \'Allow background activity\' (the standard whitelist) above first, then do the OEM-specific setting below — both are needed for reliable background timing.';

  @override
  String oemGoButton(String name) {
    return 'Open $name Settings';
  }

  @override
  String get oemDefaultInstruction =>
      'Allow this app to auto-start and run in the background in system settings';

  @override
  String unitMinutes(int m) {
    return '$m min';
  }

  @override
  String unitMinutesSeconds(int m, int s) {
    return '${m}m ${s}s';
  }

  @override
  String unitSeconds(int s) {
    return '${s}s';
  }

  @override
  String unitRepsRange(int min, int max) {
    return '$min-$max reps';
  }

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelExpert => 'Advanced';

  @override
  String get equipmentBarbell => 'Barbell';

  @override
  String get equipmentDumbbell => 'Dumbbell';

  @override
  String get equipmentBodyweight => 'Bodyweight';

  @override
  String get equipmentCable => 'Cable';

  @override
  String get equipmentMachine => 'Machine';

  @override
  String get equipmentKettlebells => 'Kettlebells';

  @override
  String get equipmentBands => 'Bands';

  @override
  String get equipmentMedicineBall => 'Medicine Ball';

  @override
  String get equipmentEzBarbell => 'EZ Barbell';

  @override
  String get equipmentSmithMachine => 'Smith Machine';

  @override
  String get errorGeneric => 'Operation failed, please retry';

  @override
  String get dataTransferShareText => 'Veloce data backup';

  @override
  String get dataTransferWebUnsupported =>
      'File import is not supported on Web';

  @override
  String get dataTransferInvalidFormat => 'Invalid backup file format';

  @override
  String aiPromptOutputInstructions(
    int frequency,
    String goal,
    String experience,
    String equipment,
  ) {
    return 'Please structure your reply in the following two parts:\n\n**Part 1: Plan Design Rationale**\n\nExplain in detail why you designed the plan this way, including:\n- The reasoning behind the split you chose (e.g. push/pull/legs, upper/lower, full body, etc., considering my training frequency of $frequency days/week)\n- The exercise selection logic for each training day (why these exercises were chosen, and the compound/isolation pairing principles)\n- The volume allocation rationale (weekly sets per muscle group, and how they match my goal of $goal)\n- How the plan fits my experience level $experience and equipment access $equipment\n\n**Part 2: Workout Plan JSON**\n\nAfter your analysis, provide the structured workout plan in a ```json code block:';
  }

  @override
  String aiPromptClosing(int frequency) {
    return 'Based on the above information (training frequency of $frequency days/week), first explain your design rationale, then generate the workout plan.';
  }

  @override
  String dialogSetTitle(int set) {
    return 'Set $set';
  }

  @override
  String dialogSetTitleWithName(int set, String name) {
    return 'Set $set - $name';
  }

  @override
  String repsWithValue(int reps) {
    return '$reps reps';
  }

  @override
  String bodyweightReference(String bw, String pct, String result) {
    return 'Bodyweight ${bw}kg × $pct% = ${result}kg';
  }

  @override
  String trainingSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get trainingSaveFailedDb =>
      'Database error. Please restart the app and retry.';

  @override
  String get trainingSaveFailedStorage =>
      'Not enough storage. Please free up space and retry.';

  @override
  String get trainingSaveFailedGeneric => 'Save failed. Please try again.';

  @override
  String get calDayHasPlan => 'has workout plan';

  @override
  String get calDayToday => 'today';

  @override
  String get calDaySelected => 'selected';

  @override
  String calDaySemantics(
    String date,
    String plan,
    String today,
    String selected,
  ) {
    return '$date, $plan$today$selected';
  }

  @override
  String get widgetSearchExercise => 'Search exercises';

  @override
  String get widgetClearSearch => 'Clear search';

  @override
  String get widgetAll => 'All';

  @override
  String get widgetNoExerciseFound => 'No exercises found';

  @override
  String widgetSelectedCount(int count) {
    return '$count exercises selected';
  }

  @override
  String get widgetClearAll => 'Clear';

  @override
  String widgetSetsSuffix(int n) {
    return '$n sets';
  }

  @override
  String widgetPlanExercisesCount(int n) {
    return '$n exercises';
  }

  @override
  String widgetPlanSetsCount(int n) {
    return '$n sets';
  }

  @override
  String widgetPlanDuration(int n) {
    return '~$n min';
  }

  @override
  String widgetPlanSummaryShort(int exerciseCount, int totalSets) {
    return '$exerciseCount exercises · $totalSets sets';
  }

  @override
  String widgetCurrentExercise(String name, int set, int total) {
    return 'Current: $name Set $set/$total';
  }

  @override
  String widgetExerciseProgressHeader(String plan, String exercise, int set) {
    return '$plan · $exercise Set $set';
  }

  @override
  String widgetNoDetail(String name) {
    return '$name (no details)';
  }

  @override
  String get widgetSwitchNextExercise => 'Next exercise';

  @override
  String get widgetEmptyPlanTitle => 'No plan yet';

  @override
  String get widgetEmptyPlanSubtitle => 'Tap to create your first workout plan';

  @override
  String widgetProgressSummary(String name, int current, int total) {
    return '$name · $current/$total sets';
  }

  @override
  String widgetProgressSummaryReps(
    String name,
    int current,
    int total,
    int reps,
  ) {
    return '$name · $current/$total sets · $reps reps/set';
  }

  @override
  String get widgetSelectMuscleTitle => 'Select target muscles';

  @override
  String get widgetNoDailyData => 'No daily volume data yet';

  @override
  String get widgetTrainingComplete => 'Workout complete';

  @override
  String get widgetImageLoadFailed => 'Image failed to load';

  @override
  String get widgetTapToClose => 'Tap anywhere to close';

  @override
  String get widgetClose => 'Close';

  @override
  String get widgetSetRestDuration => 'Set rest duration';

  @override
  String get widgetRestMinDuration =>
      'Rest duration must be at least 10 seconds';

  @override
  String get widgetMinuteSuffix => 'min';

  @override
  String get widgetSecondSuffix => 'sec';

  @override
  String get widgetCancel => 'Cancel';

  @override
  String get widgetConfirm => 'Done';

  @override
  String widgetSelectedDuration(String duration) {
    return 'Selected: $duration';
  }

  @override
  String get widgetConfirmButton => 'Confirm';

  @override
  String get widgetSearchExerciseHint => 'Search exercises...';

  @override
  String get widgetInvolvedMuscles => 'Muscles';

  @override
  String get widgetRemoveFromPlan => 'Remove from plan';

  @override
  String get widgetAddToPlan => 'Add to plan';

  @override
  String widgetImageStepIndicator(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get widgetExerciseInstructions => 'Instructions';

  @override
  String get widgetRecommendedConfig => 'Recommended';

  @override
  String get widgetRecommendedSets => 'Sets';

  @override
  String widgetRecommendedSetsValue(int n) {
    return '$n sets';
  }

  @override
  String get widgetRepsRangeLabel => 'Reps';

  @override
  String get widgetRestLabel => 'Rest';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsSelectTheme => 'Select Theme';

  @override
  String get settingsNotificationSection => 'Reminders & notifications';

  @override
  String get settingsEnableSound => 'Enable Sound';

  @override
  String get settingsNotificationRingtone => 'Notification Ringtone';

  @override
  String get settingsEnableVibration => 'Enable Vibration';

  @override
  String get settingsDetailedRecording => 'Detailed Recording Mode';

  @override
  String get settingsDetailedRecordingDesc =>
      'When saving a planned workout, review reps and weight for every set in one dialog';

  @override
  String get settingsSelectRingtone => 'Select Ringtone';

  @override
  String get settingsClose => 'Close';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsClear => 'Clear';

  @override
  String get settingsCustomMessageDefault => 'Get ready for the next set!';

  @override
  String get settingsCustomMessageSection => 'Custom Reminder Message';

  @override
  String get settingsCustomMessageHint => 'Enter reminder message';

  @override
  String get settingsBackgroundSection => 'Background Running';

  @override
  String get settingsAllowBackground => 'Allow Background Activity';

  @override
  String get settingsBackgroundAllowed =>
      'Allowed — the timer can run normally in the background';

  @override
  String get settingsBackgroundNotAllowed =>
      'Not allowed — the background timer may be paused by the system';

  @override
  String get settingsBackgroundHint =>
      'Tap the option above and choose \"Allow\" in the system dialog so the timer can keep running in the background';

  @override
  String get settingsDataSection => 'Data & background';

  @override
  String get settingsExportData => 'Export Data';

  @override
  String get settingsExportSubtitle =>
      'Export all workout records, plans, etc. to a file';

  @override
  String get settingsImportData => 'Import Data';

  @override
  String get settingsImportSubtitle =>
      'Restore all data from a backup file (overwrites existing data)';

  @override
  String get settingsClearHistory => 'Clear All History';

  @override
  String get settingsClearHistoryConfirmTitle => 'Confirm Clear';

  @override
  String get settingsClearHistoryConfirmBody =>
      'Are you sure you want to clear all history? This action cannot be undone.';

  @override
  String get settingsHistoryCleared => 'History cleared';

  @override
  String get settingsExport => 'Export';

  @override
  String get settingsExportConfirmBody =>
      'All workout records, plans, exercises, etc. will be exported.\n\nThe file will be saved to your phone\'s Downloads folder and a share sheet will appear.';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsImportConfirmTitle => 'Confirm Import';

  @override
  String settingsImportConfirmBody(String source) {
    return '⚠️ Importing will overwrite all existing data!\n\nRestoring from:\n$source';
  }

  @override
  String get settingsConfirmImport => 'Confirm Import';

  @override
  String settingsImportSuccess(int count) {
    return 'Import successful — $count records restored';
  }

  @override
  String settingsImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get settingsFoundLocalBackups => 'Local backups found';

  @override
  String get settingsSelectManually => 'Select file manually';

  @override
  String get settingsSelectManuallySubtitle =>
      'Choose a JSON backup file from another location';

  @override
  String get settingsAiPreferencesSection => 'AI Training Preferences';

  @override
  String get settingsTrainingPreferences => 'Training Preferences';

  @override
  String get settingsTrainingPreferencesSubtitle =>
      'Set training goals, experience level, etc. — AI features will read these automatically';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicySubtitle => 'View this app\'s privacy policy';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsBackupPrefix => 'Backup';

  @override
  String get settingsVersionLoading => 'Loading…';

  @override
  String get settingsDeveloper => 'Developer';

  @override
  String get settingsDeveloperName => 'Leo';

  @override
  String get settingsContactEmail => 'Contact Email';

  @override
  String get settingsEmailCopied => 'Email copied';

  @override
  String get settingsGitHub => 'GitHub';

  @override
  String get settingsGitHubName =>
      'yhe39658-sudo\nhttps://github.com/yhe39658-sudo/veloce';

  @override
  String get settingsGitHubCopied => 'GitHub link copied';

  @override
  String get settingsBasedOn =>
      'Based on Kaiji-Z/workout-timer, modified (MIT License)\nOriginal repository: https://github.com/Kaiji-Z/workout-timer';

  @override
  String get settingsOpenSourceCredit => 'Open-source credit';

  @override
  String get settingsPrivacyHeadline =>
      'Veloce does not collect or upload your personal information. Your health profile, diet records, training data, and GPS routes stay on this device only.';

  @override
  String get settingsPrivacyDataStorage => 'Data Storage';

  @override
  String get settingsPrivacyDataStorageBody =>
      'Your workout records, training plans, schedules, personal health profile (age, height, weight, injuries), diet records, daily check-ins, running GPS routes, and app settings are stored only on this device (SQLite database and local preferences). They are never uploaded to any server, and no account is required. Clearing app data or uninstalling permanently deletes this local data.';

  @override
  String get settingsPrivacyPermissions => 'Device Permissions';

  @override
  String get settingsPrivacyPermNotifications =>
      '• Notifications (POST_NOTIFICATIONS): rest-end and idle reminders; requested only when you tap Start Exercise, and denying does not affect basic timing';

  @override
  String get settingsPrivacyPermExactAlarm =>
      '• Exact alarms (SCHEDULE_EXACT_ALARM): lets workout reminders fire on time; you can grant it in system settings, and if denied reminders still arrive at an inexact time';

  @override
  String get settingsPrivacyPermVibration =>
      '• Vibration (VIBRATE): vibration alert when a rest countdown ends';

  @override
  String get settingsPrivacyPermForegroundService =>
      '• Foreground service (FOREGROUND_SERVICE / FOREGROUND_SERVICE_SPECIAL_USE): keep accurate timing while locked or in the background';

  @override
  String get settingsPrivacyPermNetwork =>
      '• Network (INTERNET): only to load open-source exercise illustrations (CC0) and OpenStreetMap map tiles on demand; core training features work offline';

  @override
  String get settingsPrivacyPermBoot =>
      '• Boot completed (RECEIVE_BOOT_COMPLETED): restore timer notification channels after a device reboot, never used for silent background wakeups';

  @override
  String get settingsPrivacyPermBatteryExempt =>
      '• Battery optimization exemption (REQUEST_IGNORE_BATTERY_OPTIMIZATIONS): optionally triggered by you in Settings to prevent system power savers from stopping the timer';

  @override
  String get settingsPrivacyThirdParty => 'Third-Party Services';

  @override
  String get settingsPrivacyThirdPartyBody =>
      'This app does not integrate any third-party analytics, advertising, push, or tracking SDKs. Showing the map requests map tiles from OpenStreetMap tile servers (your health profile, diet records, and GPS routes are not sent); loading exercise illustrations requests open-source images hosted on Gitee. Other open-source components run locally.';

  @override
  String get settingsPrivacyFullPolicy =>
      'Full privacy policy & source repository:\nhttps://github.com/yhe39658-sudo/veloce';

  @override
  String get settingsPrivacyLinkCopied => 'Privacy policy link copied';

  @override
  String get settingsCopyLink => 'Copy Link';

  @override
  String get privacyPolicyEffectiveDate =>
      'Effective Date: December 20, 2026 · Version: v1.3';

  @override
  String get privacyPolicyDataCollection => 'Data Collection';

  @override
  String get privacyPolicyDataCollectionBody =>
      'Veloce does not collect or upload your personal information and requires no account. Health profile details such as age, height, weight, and injury notes, plus diet records, workout records, daily check-ins, and running GPS routes, are entered by you or generated on your device and stay on this device only. We never send them to any server or use them for ads or behavioral tracking.';

  @override
  String get privacyPolicyChildren => 'Children\'s Privacy';

  @override
  String get privacyPolicyChildrenBody =>
      'Veloce is suitable for all ages. We do not collect or upload personal information from any user, including children and minors; health profiles, diet records, and training data also stay on this device only.';

  @override
  String get privacyPolicyExport => 'Data Export';

  @override
  String get privacyPolicyExportBody =>
      'You can export your local workout, diet, running, and other data as JSON anytime via Settings → Export Data, or export Markdown workout logs from History. You keep full control over your data.';

  @override
  String get privacyPolicyRights => 'Your Rights';

  @override
  String get privacyPolicyRightsBody =>
      'You may view, edit, export, or delete all local workout data anytime, or uninstall the app to remove it completely (no account to delete). You may also withdraw consent at the bottom of Settings → Privacy Policy without deleting saved local data. For inquiries or complaints via email, we will review and respond within 15 business days.';

  @override
  String get privacyPolicyChanges => 'Policy Changes';

  @override
  String get privacyPolicyChangesBody =>
      'Updates to this policy will be published both in-app and online with the updated date. Material changes affecting permissions or data practices will prompt for your explicit consent again on launch.';

  @override
  String get privacyPolicyDeveloper => 'Developer & Contact';

  @override
  String get privacyPolicyDeveloperBody =>
      'Developer: Leo\nEmail: yhe39658@gmail.com\nRepository: https://github.com/yhe39658-sudo/veloce\nBased on Kaiji-Z/workout-timer, modified (MIT License). Original repository: https://github.com/Kaiji-Z/workout-timer';

  @override
  String get privacyConsentTitle => 'Privacy Policy Notice';

  @override
  String get privacyConsentIntro =>
      'Welcome to Veloce. Please review these key points before using the app:';

  @override
  String get privacyConsentBulletOffline =>
      '• Workout records, health profile details (age, height, weight, injuries), diet records, and GPS running routes stay only on your device. They are not uploaded or collected on any server.';

  @override
  String get privacyConsentBulletNoSdk =>
      '• No third-party analytics, advertising, or tracking SDKs are included.';

  @override
  String get privacyConsentBulletPermissions =>
      '• Notification, location, and background permissions are requested only when you trigger the relevant feature (for example starting a run or setting a reminder); denying them does not block basic timing or local data.';

  @override
  String get privacyConsentReadSentence =>
      'Please read the full Privacy Policy. Tapping \"Agree\" means you have read and accepted all terms.';

  @override
  String get privacyConsentReadButton => 'Read the full Privacy Policy';

  @override
  String get privacyConsentAgree => 'Agree';

  @override
  String get privacyConsentDecline => 'Disagree';

  @override
  String get privacyPolicyWithdraw => 'Withdraw Consent';

  @override
  String get privacyPolicyWithdrawTitle => 'Withdraw Privacy Consent';

  @override
  String get privacyPolicyWithdrawBody =>
      'After withdrawing consent, the privacy policy confirmation dialog will appear again and you must agree before continuing. Your locally saved workout data will not be deleted.';

  @override
  String get privacyPolicyWithdrawConfirm => 'Confirm Withdraw';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Follow system';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get brandHuawei => 'Huawei';

  @override
  String get brandHonor => 'Honor';

  @override
  String get brandXiaomi => 'Xiaomi';

  @override
  String get brandOppo => 'OPPO';

  @override
  String get brandVivo => 'vivo';

  @override
  String get brandMeizu => 'Meizu';

  @override
  String get brandSamsung => 'Samsung';

  @override
  String get brandOneplus => 'OnePlus';

  @override
  String get oemInstructionHuawei =>
      'In \"App launch management\", find Veloce, turn off \"Automatic management\", then manually enable all three toggles';

  @override
  String get oemInstructionHonor =>
      'In \"App launch management\", find Veloce, turn off \"Automatic management\", then manually enable all three toggles';

  @override
  String get oemInstructionXiaomi =>
      'In \"Autostart management\", find Veloce and enable autostart. Then under \"Battery saver policy\" choose \"No restrictions\"';

  @override
  String get oemInstructionOppo =>
      'In \"Autostart management\", find Veloce and allow autostart';

  @override
  String get oemInstructionVivo =>
      'In \"High background power use\" or \"Autostart\", find Veloce and allow background running';

  @override
  String get oemInstructionMeizu =>
      'In \"Smart sleep\" or \"Background management\", find Veloce and allow background running';

  @override
  String get oemInstructionSamsung =>
      'In \"Battery\" settings, find Veloce and choose \"Unrestricted\"';

  @override
  String get oemInstructionOneplus =>
      'In \"Battery optimization\" advanced settings, find Veloce and choose \"Don\'t optimize\"';

  @override
  String get prefTitle => 'Training Preferences';

  @override
  String get prefCloseTooltip => 'Close';

  @override
  String get prefSaveFailed => 'Failed to save preferences. Please try again';

  @override
  String get prefBodyWeightSection => 'Body Weight';

  @override
  String get prefBodyWeightHint =>
      'Used to calculate training volume for bodyweight exercises (e.g. pull-ups, push-ups)';

  @override
  String get prefBodyWeightPlaceholder => 'e.g. 70';

  @override
  String get prefGoalSection => 'Training Goal';

  @override
  String get prefGoalMuscleBuilding => 'Muscle Building';

  @override
  String get prefGoalFatLoss => 'Fat Loss';

  @override
  String get prefGoalStrength => 'Strength';

  @override
  String get prefGoalEndurance => 'Endurance';

  @override
  String get prefExperienceSection => 'Experience Level';

  @override
  String get prefExperienceBeginner => 'Beginner';

  @override
  String get prefExperienceIntermediate => 'Intermediate';

  @override
  String get prefExperienceAdvanced => 'Advanced';

  @override
  String get prefEquipmentSection => 'Available Equipment';

  @override
  String get prefEquipmentGym => 'Gym';

  @override
  String get prefEquipmentHomeDumbbell => 'Home Dumbbell';

  @override
  String get prefEquipmentBodyweight => 'Bodyweight';

  @override
  String get prefFrequencySection => 'Weekly Frequency';

  @override
  String prefFrequencyDays(int count) {
    return '$count days';
  }

  @override
  String get prefFocusAreaSection => 'Focus Areas';

  @override
  String get prefFocusAreaChest => 'Chest';

  @override
  String get prefFocusAreaBack => 'Back';

  @override
  String get prefFocusAreaShoulders => 'Shoulders';

  @override
  String get prefFocusAreaArms => 'Arms';

  @override
  String get prefFocusAreaLegs => 'Legs';

  @override
  String get prefFocusAreaCore => 'Core';

  @override
  String get historyTitle => 'History';

  @override
  String get historyLoadFailed => 'Load failed';

  @override
  String get historyEmpty => 'No records yet';

  @override
  String get historyEmptyHint => 'Complete a workout to see results';

  @override
  String get historyClearConfirmTitle => 'Clear history';

  @override
  String get historyClearConfirmBody => 'Clear all history records?';

  @override
  String get historyPlanMode => 'Plan mode';

  @override
  String get historyFreeWorkout => 'Free workout';

  @override
  String get historyCompletedSets => 'Completed sets';

  @override
  String historySetsSuffix(int count) {
    return '$count sets';
  }

  @override
  String historyExercisesSuffix(int count) {
    return '$count exercises';
  }

  @override
  String get recDetailTitle => 'Workout Detail';

  @override
  String get recDetailBackTooltip => 'Back';

  @override
  String get recDetailExercisesSection => 'Exercise Details';

  @override
  String get recDetailStatTotalSets => 'Total Sets';

  @override
  String get recDetailStatExerciseCount => 'Exercises';

  @override
  String get recDetailStatMuscles => 'Muscles';

  @override
  String get recDetailNone => 'None';

  @override
  String get recDetailAddSet => 'Add Set';

  @override
  String get recDetailTotalVolume => 'Total Volume';

  @override
  String get recDetailAddDataPrompt => 'Tap to add training data';

  @override
  String get recDetailSaved => 'Saved';

  @override
  String recDetailSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get recDetailUnsavedTitle => 'Save changes?';

  @override
  String get recDetailUnsavedBody => 'You have unsaved changes. Save them?';

  @override
  String get recDetailDontSave => 'Don\'t save';

  @override
  String get recDetailUnknownExercise => 'Unknown exercise';

  @override
  String get recDetailUnspecifiedMuscle => 'Unspecified';

  @override
  String get recDetailDeleteButton => 'Delete this record';

  @override
  String get recDetailDeleteTitle => 'Delete record';

  @override
  String get recDetailDeleteBody =>
      'Delete this workout record? This action cannot be undone.';

  @override
  String get recDetailDeleted => 'Deleted';

  @override
  String recDetailDeleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get recDetailDeleteAction => 'Delete';

  @override
  String get planTitle => 'Training Plans';

  @override
  String get planAiButton => 'AI Plan';

  @override
  String get planTodayPlans => 'Today\'s plans';

  @override
  String plansForDate(String date) {
    return 'Plans for $date';
  }

  @override
  String get planAddButton => '+ Add';

  @override
  String get planRemoveTitle => 'Remove plan';

  @override
  String planRemoveFromDateConfirm(int month, int day, String name) {
    return 'Remove \"$name\" from $month/$day?';
  }

  @override
  String get planRemoveAction => 'Remove';

  @override
  String planRemovedToast(int month, int day, String name) {
    return 'Removed \"$name\" from $month/$day';
  }

  @override
  String get planLibraryButton => '📚 My plan library';

  @override
  String get planEmptyAddToday => 'Add today\'s plan';

  @override
  String get planEmptyLibraryTitle => 'No plans yet';

  @override
  String get planEmptyLibraryBody =>
      'Generate one with AI in a minute, or build your own';

  @override
  String planSelectToAddTitle(int month, int day) {
    return 'Select a plan to add to $month/$day';
  }

  @override
  String get planCreateNew => 'Create new plan';

  @override
  String get planLibraryTitle => 'My plan library';

  @override
  String get planEdit => 'Edit';

  @override
  String get planDelete => 'Delete';

  @override
  String planAddedToDateToast(int month, int day, String name) {
    return 'Added \"$name\" to $month/$day';
  }

  @override
  String planAddFailed(String error) {
    return 'Add failed: $error';
  }

  @override
  String get planDeleteTitle => 'Delete plan';

  @override
  String planDeleteConfirm(String name) {
    return 'Delete \"$name\"? This action cannot be undone.';
  }

  @override
  String planDeletedToast(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String planDeleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String planDetailTargetMuscles(String muscles) {
    return 'Target muscles: $muscles';
  }

  @override
  String get planDetailExerciseCountUnit => 'exercises';

  @override
  String get planDetailSetsUnit => 'sets';

  @override
  String get planDetailMinutesUnit => 'min';

  @override
  String get planDetailExerciseList => 'Exercise list';

  @override
  String get planDetailNoDetailsSuffix => '(no details)';

  @override
  String planDetailEffectiveSets(int count) {
    return '$count sets';
  }

  @override
  String planDetailSetsReps(int sets, int reps) {
    return '$sets sets × $reps reps';
  }

  @override
  String planDetailWeeklyRepeat(String weekday) {
    return 'Repeats every $weekday';
  }

  @override
  String get planDetailAddToCalendar => 'Add to calendar';

  @override
  String get planDetailStartTraining => 'Start workout';

  @override
  String get exSelectTitle => 'Select exercises';

  @override
  String get exFavoritesChip => 'Favorites';

  @override
  String get exSelectHint => 'Tap an exercise card to select';

  @override
  String get equipmentAll => 'All';

  @override
  String get aiCloseTooltip => 'Close';

  @override
  String get aiTitle => 'AI Plan Generator';

  @override
  String get aiPreviousStep => 'Previous';

  @override
  String get aiStepImportAnalysis => 'Import analysis';

  @override
  String get aiStepPreviewImport => 'Preview import';

  @override
  String get aiStepProfile => 'Profile';

  @override
  String get aiStepGeneratePrompt => 'Generate prompt';

  @override
  String get aiStepPasteJson => 'Paste plan';

  @override
  String get aiStepStartWeek => 'Start week';

  @override
  String get aiTabNewPlan => 'New plan';

  @override
  String get aiTabImportAnalysis => 'Import analysis';

  @override
  String get aiNewPlanHeading => 'Your training profile';

  @override
  String get aiNewPlanSubheading =>
      'Answer these questions to help the AI design the best plan for you';

  @override
  String get aiQuestionFrequency => 'Weekly frequency';

  @override
  String get aiQuestionDuration => 'Session duration';

  @override
  String get aiQuestionEquipment => 'Available equipment';

  @override
  String aiDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get aiImportHeading => 'Import AI-analyzed plan';

  @override
  String get aiImportSubheading =>
      'Paste the plan text or JSON returned by the AI below, then preview and import';

  @override
  String get aiJsonLabel => 'Workout plan (text or JSON)';

  @override
  String get aiJsonHelper =>
      'Paste a day-by-day text plan or JSON. JSON is recognized directly.';

  @override
  String get aiParsing => 'Parsing...';

  @override
  String get aiParseJson => 'Parse & preview';

  @override
  String get aiErrorEmptyJson => 'Please paste a workout plan as text or JSON';

  @override
  String get aiErrorInvalidJson =>
      'Could not recognize a workout plan. Paste JSON, or write each day with exercises, sets, and reps (e.g. Mon: Bench Press 4 sets x 10 reps).';

  @override
  String aiErrorParseFailed(String error) {
    return 'Plan parse failed: $error';
  }

  @override
  String get aiGeneratePromptHeading => 'Generate AI prompt';

  @override
  String get aiGeneratePromptSubheading =>
      'Set the start date and generate the prompt, then copy it into an AI app to get the plan';

  @override
  String get aiStartDateLabel => 'Start date';

  @override
  String aiDateDisplay(int year, int month, int day) {
    return '$month/$day/$year';
  }

  @override
  String get aiGeneratePromptButton => 'Generate prompt';

  @override
  String get aiGeneratedPromptLabel => 'Generated prompt';

  @override
  String get aiCopyToClipboard => 'Copy to clipboard';

  @override
  String get aiCopyHint =>
      'Copy this prompt into an AI app (Doubao, Qwen, etc.), then return and paste the JSON';

  @override
  String get aiCopiedToast => 'Copied to clipboard';

  @override
  String get aiPasteJsonHeading => 'Paste a workout plan (text or JSON)';

  @override
  String get aiPasteJsonSubheading =>
      'Paste a text plan directly, or JSON returned by the AI';

  @override
  String get aiPreviewEmpty => 'Parse the JSON first to preview the plan';

  @override
  String get aiStartWeekHeading => 'Choose start week';

  @override
  String get aiStartWeekSubheading =>
      'The plan will be scheduled starting from the Monday of your chosen week, by dayOfWeek.';

  @override
  String get aiStartWeekThisWeek => 'This week';

  @override
  String get aiStartWeekThisWeekDesc =>
      'Starting from this Monday (if today is not Monday, exercises before today will be scheduled to past dates)';

  @override
  String get aiStartWeekNextWeek => 'Next week';

  @override
  String get aiStartWeekNextWeekDesc => 'Starting from next Monday';

  @override
  String get aiPreviewHeading => 'Preview workout plan';

  @override
  String aiPlanNameLabel(String name) {
    return 'Plan name: $name';
  }

  @override
  String get aiImporting => 'Importing...';

  @override
  String get aiConfirmImport => 'Confirm import';

  @override
  String aiMatchSummary(int matched, int candidates, int unmatched) {
    return 'Matched: $matched ✅ | Candidates: $candidates ⚠️ | Unmatched: $unmatched';
  }

  @override
  String get aiDayNameMon => 'Mon';

  @override
  String get aiDayNameTue => 'Tue';

  @override
  String get aiDayNameWed => 'Wed';

  @override
  String get aiDayNameThu => 'Thu';

  @override
  String get aiDayNameFri => 'Fri';

  @override
  String get aiDayNameSat => 'Sat';

  @override
  String get aiDayNameSun => 'Sun';

  @override
  String aiDayTitle(int n, String name) {
    return 'Day $n - $name';
  }

  @override
  String get aiRestDay => 'Rest day';

  @override
  String aiExerciseCountSuffix(int count) {
    return '$count exercises';
  }

  @override
  String aiTargetMusclesLabel(String muscles) {
    return 'Target muscles: $muscles';
  }

  @override
  String aiCandidatesBadge(int count) {
    return '$count candidates';
  }

  @override
  String aiOriginalLabel(String name) {
    return 'Orig: $name';
  }

  @override
  String get aiDecreaseSets => 'Decrease';

  @override
  String get aiIncreaseSets => 'Increase';

  @override
  String get aiSetsUnit => 'sets';

  @override
  String get aiSelectMatchTitle => 'Select matching exercise';

  @override
  String aiSelectMatchSubtitle(String name, int count) {
    return 'AI\'s \"$name\" has $count candidates';
  }

  @override
  String get aiKeepUnmatched => 'Keep as \"no details\"';

  @override
  String get aiImportConfirmTitle => 'Confirm import';

  @override
  String get aiImportConfirmBody =>
      'Import this workout plan? The plan will be added to the calendar.';

  @override
  String get aiImportSuccessToast => 'Workout plan imported successfully!';

  @override
  String aiImportFailedToast(String error) {
    return 'Import failed: $error';
  }

  @override
  String get aiNextPreviewImport => 'Next: preview import';

  @override
  String get aiNextStartWeek => 'Next: start week';

  @override
  String get aiComplete => 'Done';

  @override
  String get aiNextGeneratePrompt => 'Next: generate prompt';

  @override
  String get aiNextPasteJson => 'Next: paste plan';

  @override
  String get pfCloseTooltip => 'Close';

  @override
  String get pfCreateTitle => 'Create plan';

  @override
  String get pfEditTitle => 'Edit plan';

  @override
  String get pfStepSelectMuscle => 'Muscles';

  @override
  String get pfStepSelectExercise => 'Exercises';

  @override
  String get pfStepConfirm => 'Confirm';

  @override
  String get pfSelectMuscleHeading => 'Select target muscles';

  @override
  String get pfSelectMuscleSubheading =>
      'Pick the muscle groups this plan will cover (multi-select)';

  @override
  String get pfQuickSelect => 'Quick select';

  @override
  String get pfQuickUpper => 'Upper body';

  @override
  String get pfQuickLower => 'Lower body';

  @override
  String get pfQuickFull => 'Full body';

  @override
  String pfQuickRemovedToast(String muscles) {
    return 'Removed: $muscles';
  }

  @override
  String pfQuickAddedToast(String muscles) {
    return 'Added: $muscles';
  }

  @override
  String get pfSelectExerciseHeading => 'Select exercises';

  @override
  String pfSelectedMusclesLine(String muscles) {
    return 'Selected: $muscles';
  }

  @override
  String get pfNotSelected => 'None';

  @override
  String get pfSelectedExercisesHeading => 'Selected exercises';

  @override
  String get pfClearSelectedTitle => 'Clear selected exercises?';

  @override
  String get pfClearSelectedBody =>
      'Clear all selected exercises? This action cannot be undone.';

  @override
  String get pfNoDetailsSuffix => '(no details)';

  @override
  String pfSetsSuffix(int count) {
    return '($count sets)';
  }

  @override
  String get pfContinueAdding => 'Add more exercises';

  @override
  String pfSelectedCountLine(int count) {
    return '$count exercises selected';
  }

  @override
  String get pfConfirmHeading => 'Confirm plan';

  @override
  String get pfPlanNameLabel => 'Plan name';

  @override
  String get pfPlanNameHint => 'e.g. Upper body day';

  @override
  String get pfSummaryHeading => 'Plan summary';

  @override
  String get pfSummaryMuscles => 'Muscles';

  @override
  String get pfSummaryExerciseCount => 'Exercises';

  @override
  String pfExerciseCountValue(int count) {
    return '$count';
  }

  @override
  String get pfSummaryTotalSets => 'Total sets';

  @override
  String pfTotalSetsValue(int count) {
    return '$count sets';
  }

  @override
  String get pfSummaryDuration => 'Est. duration';

  @override
  String pfDurationValue(int count) {
    return '~$count min';
  }

  @override
  String get pfDurationFootnote =>
      '※ Estimated = total sets × 2.5 min (incl. rest)';

  @override
  String get pfDefaultRestLabel => 'Plan default rest';

  @override
  String get pfDefaultRestHint => 'Exercises without a custom rest use this';

  @override
  String get pfDefaultRestPickerTitle => 'Plan default rest duration';

  @override
  String get pfExerciseRestPickerTitle => 'Set exercise rest duration';

  @override
  String pfRestFollowDefaultValue(String duration) {
    return 'Default rest $duration';
  }

  @override
  String pfRestCustomValue(String duration) {
    return 'Custom rest $duration';
  }

  @override
  String get pfResetExerciseRest => 'Use default rest';

  @override
  String get pfAdjustSetsHeading => 'Adjust sets (drag to reorder)';

  @override
  String get pfDecreaseSets => 'Decrease sets';

  @override
  String get pfIncreaseSets => 'Increase sets';

  @override
  String get pfTargetRepsLabel => 'Reps per set';

  @override
  String get pfDecreaseReps => 'Decrease reps';

  @override
  String get pfIncreaseReps => 'Increase reps';

  @override
  String get pfDeleteExercise => 'Remove exercise';

  @override
  String get pfNextSelectExercise => 'Next: select exercises';

  @override
  String get pfNextConfirm => 'Next: confirm plan';

  @override
  String get pfSaveChanges => 'Save changes';

  @override
  String get pfPreviousStep => 'Previous';

  @override
  String get pfDefaultPlanName => 'Workout plan';

  @override
  String pfSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get pfDiscardTitle => 'Discard edits?';

  @override
  String get pfDiscardBody => 'You have unsaved changes. Exit anyway?';

  @override
  String get pfKeepEditing => 'Keep editing';

  @override
  String get pfDiscard => 'Discard';

  @override
  String get anTitle => 'AI Workout Analysis';

  @override
  String get anInstructionsHeading => 'Instructions';

  @override
  String get anInstruction1 => '1. Review the workout data report below';

  @override
  String get anInstruction2 => '2. Copy the generated prompt';

  @override
  String get anInstruction3 =>
      '3. Paste it into ChatGPT / Doubao / Qwen or another AI';

  @override
  String get anInstruction4 => '4. The AI returns analysis and a JSON plan';

  @override
  String get anInstruction5 =>
      '5. Go to the \"Plans\" page → \"Import analysis\" to import the plan';

  @override
  String get anReportHeading => 'Workout data report';

  @override
  String get anPromptHeading => 'Generated prompt';

  @override
  String get anGeneratingPrompt => 'Generating prompt...';

  @override
  String get anCopiedToast => 'Prompt copied to clipboard';

  @override
  String get anCopiedLabel => 'Copied';

  @override
  String get anCopyPrompt => 'Copy prompt';

  @override
  String get anCloseTooltip => 'Close';

  @override
  String get anBasicInfo => 'Basic info';

  @override
  String anSessionsAndDays(int sessions, int days) {
    return '$sessions sessions / $days days';
  }

  @override
  String get anSessionCount => 'Sessions';

  @override
  String get anTotalVolume => 'Total volume';

  @override
  String get anDensity => 'Density';

  @override
  String anDensityValue(String value) {
    return '$value sets/min';
  }

  @override
  String get anAvgPerSession => 'Avg per session';

  @override
  String anAvgPerSessionValue(String volume, int minutes) {
    return '$volume kg / $minutes min';
  }

  @override
  String get anMuscleDistribution => 'Muscle volume distribution';

  @override
  String get anEstimated1rm => 'Estimated 1RM (Mayhew)';

  @override
  String get an1rmProgression => 'Estimated 1RM progression';

  @override
  String get anRecovery => 'Recovery status';

  @override
  String get anNoMuscleData => '- No muscle training data';

  @override
  String get anNoTrendData => '- No trend data';

  @override
  String get anNoSetsData => '- No sets data';

  @override
  String get anNo1rmData =>
      '- No 1RM data (requires per-set weight and rep records)';

  @override
  String get anNo1rmTrendData => '- No 1RM trend data';

  @override
  String get anNoProgressData =>
      '- Each exercise was trained only once this period; cannot compute progression';

  @override
  String get anNoRecoveryData => '- No recovery data';

  @override
  String get anNoMuscleRecoveryData => '- No muscle recovery data';

  @override
  String get anStatusSufficient => '✅ Sufficient';

  @override
  String get anStatusLow => '⚠️ Low';

  @override
  String get anStatusInsufficient => '🔴 Insufficient';

  @override
  String get anMayhewNote => '  (Estimated via Mayhew formula, ±5-8 kg error)';

  @override
  String get anRecoveryTrainable => '✅ Ready to train';

  @override
  String anRecoveryRestMore(int days) {
    return '⚠️ Rest $days more day(s)';
  }

  @override
  String get anRecoveryJustTrained => '🔴 Trained today';

  @override
  String get anGoalMuscleBuilding => 'Muscle building';

  @override
  String get anGoalFatLoss => 'Fat loss';

  @override
  String get anGoalStrength => 'Strength';

  @override
  String get anGoalEndurance => 'Endurance';

  @override
  String anDateRange(int startMonth, int startDay, int endMonth, int endDay) {
    return '$startMonth/$startDay - $endMonth/$endDay';
  }

  @override
  String get anPromptOpening =>
      'You are a professional fitness coach. Please analyze my training status based on my training data report.';

  @override
  String get anPromptReportHeader => '## Workout Data Report';

  @override
  String get anPromptBasicInfoHeader => '### Basic Info';

  @override
  String anPromptPeriod(String period, String range) {
    return '- Period: $period ($range)';
  }

  @override
  String anPromptSessions(int sessions, int days) {
    return '- Sessions: $sessions / $days days';
  }

  @override
  String anPromptTotalVolume(String volume) {
    return '- Total volume: $volume kg (sets×reps×weight)';
  }

  @override
  String anPromptDensity(String value) {
    return '- Density: $value sets/min';
  }

  @override
  String get anPromptTrendHeader =>
      '### Trends (vs previous equal-length window)';

  @override
  String get anPromptMuscleDistHeader => '### Muscle Volume Distribution';

  @override
  String get anPromptSetsPerMuscleHeader => '### Sets Per Muscle Group';

  @override
  String get anPrompt1rmHeader =>
      '### Estimated 1RM (best this period, TOP 10)';

  @override
  String get anPrompt1rmProgressionHeader => '### Estimated 1RM Progression';

  @override
  String get anPromptRecoveryHeader =>
      '### Recovery Status (as of today, global data)';

  @override
  String get anPromptProfileHeader => '## User Profile';

  @override
  String anPromptGoal(String goal) {
    return '- Goal: $goal';
  }

  @override
  String anPromptExperience(String experience) {
    return '- Experience: $experience';
  }

  @override
  String anPromptFrequency(int frequency) {
    return '- Weekly frequency: $frequency days';
  }

  @override
  String anPromptEquipment(String equipment) {
    return '- Equipment: $equipment';
  }

  @override
  String anPromptFocusAreas(String areas) {
    return '- Focus areas: $areas';
  }

  @override
  String get anPromptOutputHeader => '## Output Format';

  @override
  String get anPromptOutputIntro => 'Reply in two parts:';

  @override
  String get anPromptOutputPart1 => '**Part 1: Plan design rationale**';

  @override
  String get anPromptOutputPart1Detail =>
      'Based on my training data report, explain in detail why you designed the next cycle this way, including:';

  @override
  String anPromptOutputSplit(int days) {
    return '- Split rationale (given my $days-day weekly frequency)';
  }

  @override
  String get anPromptOutputComparison =>
      '- Comparison with this cycle\'s data (which muscles are under-trained and need more, which are over-trained and need recovery)';

  @override
  String get anPromptOutputSelection =>
      '- Exercise selection logic and volume allocation for each training day';

  @override
  String get anPromptOutputOverload =>
      '- Specific progressive overload advice (weight, sets, frequency adjustments)';

  @override
  String get anPromptOutputPart2 => '**Part 2: Workout Plan JSON**';

  @override
  String get anPromptOutputJson =>
      'After the analysis, provide a structured workout plan in a ```json block:';

  @override
  String get anPromptNamingHeader => '## Exercise Naming';

  @override
  String get anPromptNamingIntro => 'Use standard English exercise names:';

  @override
  String get anPromptNamingClosing =>
      'If unsure of the exact name, use standard terminology.';

  @override
  String get anPromptClosing =>
      'Explain your design rationale and analysis first, then generate the workout plan.';

  @override
  String anPromptVolumeTrendWithChange(
    String volume,
    String sign,
    int change,
    String arrow,
  ) {
    return '  - Total volume: $volume ($sign$change% $arrow)';
  }

  @override
  String anPromptVolumeTrendNew(String volume) {
    return '  - Total volume: $volume (new period)';
  }

  @override
  String anPromptFreqTrend(int days, int diff, String arrow) {
    return '  - Frequency: $days days ($diff$arrow)';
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
    return '  - $muscle: $sets sets $status';
  }

  @override
  String anPrompt1rmLine(String name, String e1rm, String weight, int reps) {
    return '  - $name: ~$e1rm kg (from ${weight}kg×$reps)';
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
    return ' / ${weeks}w';
  }

  @override
  String anPromptRecoveryLine(String muscle, int days, String status) {
    return '  - $muscle: rested $days day(s) $status';
  }

  @override
  String get statsAiAnalysis => 'AI analysis';

  @override
  String get statsWeekView => 'Week';

  @override
  String get statsMonthView => 'Month';

  @override
  String get statsOverview => 'Overview';

  @override
  String statsOverviewMonth(int month) {
    return 'Overview (month $month)';
  }

  @override
  String get statsDailyDurationTitle => 'Daily training duration';

  @override
  String get statsVolumeTrendTitle => 'Volume trend';

  @override
  String get statsProgressTracking => 'Progress tracking';

  @override
  String get statsBodyAnalysis => 'Body analysis';

  @override
  String get statsSessionCount => 'Sessions';

  @override
  String get statsSessionCountUnit => '';

  @override
  String get statsWorkoutDays => 'Workout days';

  @override
  String get statsDaysUnit => 'days';

  @override
  String get statsAvgPerWeek => 'Avg / week';

  @override
  String get statsTotalVolume => 'Total volume';

  @override
  String get statsNoPrevComparison => 'No previous period to compare';

  @override
  String statsVolumeChangeVsPrev(String sign, int percent) {
    return '$sign$percent% vs prev';
  }

  @override
  String get statsTotalSets => 'Total sets';

  @override
  String get statsSetsUnit => 'sets';

  @override
  String get statsTotalDuration => 'Total duration';

  @override
  String get statsAvgSetsPerSession => 'Avg sets / session';

  @override
  String get statsAvgDurationPerSession => 'Avg duration / session';

  @override
  String get statsPrevWeek => 'Previous week';

  @override
  String get statsNextWeek => 'Next week';

  @override
  String get statsPrevYear => 'Previous year';

  @override
  String get statsNextYear => 'Next year';

  @override
  String get statsToday => 'Today';

  @override
  String statsYearLabel(int year) {
    return '$year';
  }

  @override
  String statsWeekRange(int sm, int sd, int em, int ed) {
    return '$sm/$sd - $em/$ed';
  }

  @override
  String get statsNoData => 'No training data';

  @override
  String get statsEmptyHint => 'Complete a few workouts to see statistics here';

  @override
  String get statsDurationPerSetsLegend => 'Duration / sets';

  @override
  String get statsNoExerciseData => 'No exercise data';

  @override
  String get statsTotalCapacity => 'Total volume';

  @override
  String statsOtherPercent(String value) {
    return 'Other $value%';
  }

  @override
  String get statsNoRecoveryData => 'No recovery data';

  @override
  String get statsRecoveryStatus => 'Recovery status';

  @override
  String get statsDensity => 'Density';

  @override
  String get statsDensityRange7d => '7 days';

  @override
  String get statsDensityRange30d => '30 days';

  @override
  String get statsDensityRangeAll => 'All';

  @override
  String get tooltipDensity =>
      'Average sets/min per workout in the selected range';

  @override
  String statsSetsPerMinute(String value) {
    return '$value sets/min';
  }

  @override
  String statsSetsOverMinutes(int sets, String minutes) {
    return '$sets sets / $minutes min';
  }

  @override
  String get statsNo1rmData => 'No 1RM data';

  @override
  String get statsEstimated1rmTrend => 'Estimated 1RM trend';

  @override
  String get statsNoMuscleSetsData => 'No muscle sets data';

  @override
  String get statsSetsPerMuscleTitle => 'Sets per muscle';

  @override
  String get statsMevReference =>
      'Reference: MEV 10 sets/week (Schoenfeld 2017)';

  @override
  String get statsWeekdayMon => 'M';

  @override
  String get statsWeekdayTue => 'T';

  @override
  String get statsWeekdayWed => 'W';

  @override
  String get statsWeekdayThu => 'T';

  @override
  String get statsWeekdayFri => 'F';

  @override
  String get statsWeekdaySat => 'S';

  @override
  String get statsWeekdaySun => 'S';

  @override
  String statsMonthLabel(int n) {
    return 'Month $n';
  }

  @override
  String statsSetsCount(int count) {
    return '$count sets';
  }

  @override
  String statsExerciseCount(int count) {
    return '$count×';
  }

  @override
  String statsRecoveryDays(String muscle, int days) {
    return '$muscle ${days}d';
  }

  @override
  String statsRecordsCount(int count) {
    return '$count records';
  }

  @override
  String get historyExportAction => 'Export Archive';

  @override
  String get exportHistorySheetTitle => 'Export Training History';

  @override
  String get exportHistorySheetDescription =>
      'Pick a time range to export your training records for AI agent analysis.';

  @override
  String get exportHistoryRange4w => 'Last 4 weeks';

  @override
  String get exportHistoryRange3m => 'Last 3 months';

  @override
  String get exportHistoryRange6m => 'Last 6 months';

  @override
  String get exportHistoryRange12m => 'Last 12 months';

  @override
  String get exportHistoryRangeAll => 'All';

  @override
  String get exportHistoryRangeCustom => 'Custom';

  @override
  String exportHistoryRangeFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String exportHistoryButtonLabel(int count) {
    return 'Export $count session(s)';
  }

  @override
  String get exportHistoryNoRecords => 'No training records in this range';

  @override
  String get exportHistorySuccess =>
      'Exported to Downloads and share sheet opened';

  @override
  String exportHistoryFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportHistoryCustomRangeTitle => 'Select date range';

  @override
  String get exportHistoryLoading => 'Generating training archive…';

  @override
  String get exportMarkdownH1 => 'Training History Archive';

  @override
  String get exportMarkdownProfile => 'Profile';

  @override
  String get exportMarkdownRecords => 'Training Sessions';

  @override
  String get exportMarkdownSessionDuration => 'Duration';

  @override
  String get exportMarkdownSessionSets => 'Total sets';

  @override
  String get exportMarkdownSessionPlan => 'Plan';

  @override
  String get exportMarkdownSessionMuscles => 'Trained muscles';

  @override
  String exportMarkdownSet(int n) {
    return 'Set $n';
  }

  @override
  String get exportMarkdownVolumeNote => 'Volume';

  @override
  String get exportMarkdownLegacyNote => 'Legacy record (no per-exercise data)';

  @override
  String get exportMarkdownStructured => 'Structured Data (for AI ingestion)';

  @override
  String get exportMarkdownGeneratedAt => 'Generated';

  @override
  String get exportMarkdownRange => 'Range';

  @override
  String get exportMarkdownSessions => 'Sessions';

  @override
  String get exportMarkdownGoal => 'Goal';

  @override
  String get exportMarkdownExperience => 'Experience';

  @override
  String get exportMarkdownFrequency => 'Weekly frequency';

  @override
  String get exportMarkdownEquipment => 'Equipment';

  @override
  String get exportMarkdownFocusAreas => 'Focus areas';

  @override
  String get notifIdleReminderTitle => 'Workout still in progress';

  @override
  String notifIdleReminderBody(int minutes) {
    return 'You\'ve been exercising for over $minutes min without a rest. If you\'re done, come back and stop the timer.';
  }

  @override
  String get trainingDurationCorrectionTitle =>
      'Session duration may be too long';

  @override
  String trainingDurationCorrectionMessage(String duration, int sets) {
    return 'This session recorded $duration ($sets sets). If the timer kept running after you finished, correct it to the actual duration (minutes):';
  }

  @override
  String get trainingDurationCorrectionKeep => 'Keep original';

  @override
  String get trainingDurationCorrectionApply => 'Correct and save';

  @override
  String get settingsIdleReminder => 'Idle reminder';

  @override
  String get settingsIdleReminderDesc =>
      'Notify when exercising for too long without interaction';

  @override
  String get settingsIdleReminderAfter => 'Remind after';

  @override
  String settingsMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get statsTodayTitle => 'Today';

  @override
  String get statsLoadRatioLabel => 'Load ratio';

  @override
  String get statsLoadRatioHint => '7-day volume ÷ 28-day baseline';

  @override
  String get statsLoadRatioLow => 'Low · reduced load or returning';

  @override
  String get statsLoadRatioNormal => 'Normal range';

  @override
  String get statsLoadRatioHigh => 'High · sustained spike';

  @override
  String get statsLoadRatioNoData => 'Not enough baseline beyond this week yet';

  @override
  String get statsLoadRatioDisclaimer =>
      'Guardrail reference, not injury prediction';

  @override
  String get statsChipToday => 'Today';

  @override
  String statsChipDaysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get statsChipNever => 'No data';

  @override
  String statsMuscleChip(String muscle, String when) {
    return '$muscle · $when';
  }

  @override
  String get statsDoseTitle => 'Dose · rolling 7 days';

  @override
  String get statsDoseVolumeLabel => '7-day volume';

  @override
  String statsDoseMevLine(int mev) {
    return 'MEV $mev';
  }

  @override
  String statsDoseMrvLine(int mrv) {
    return 'MRV $mrv';
  }

  @override
  String get statsDoseBelow => 'Below';

  @override
  String get statsDoseIn => 'In range';

  @override
  String get statsDoseAbove => 'Above';

  @override
  String get statsDoseDisclaimer =>
      'MEV/MRV are practice-informed reference lines, not medical standards';

  @override
  String get statsProgressAll => 'All';

  @override
  String get statsProgress90d => '90 days';

  @override
  String get statsProgressTrendTitle => 'Rolling volume · 6 weeks';

  @override
  String get statsTrendRising => 'Rising — plan a deload';

  @override
  String get statsTrendFalling => 'Falling';

  @override
  String get statsTrendFlat => 'Steady';

  @override
  String get statsLatestPr => 'Latest PR';

  @override
  String statsPrLine(String name, String weight, int reps) {
    return '$name: ${weight}kg × $reps';
  }

  @override
  String get statsProgressEmpty =>
      'No exercises with per-set data yet (needs weight × reps per set)';

  @override
  String get statsHabitTitle => 'Consistency';

  @override
  String statsHabitStreak(int weeks) {
    return '$weeks-week streak';
  }

  @override
  String get statsHabitNoStreak => 'No qualifying week yet';

  @override
  String statsHabitThisWeek(int count, int target) {
    return 'This week $count/$target';
  }

  @override
  String get statsHabitHeatmapTitle => 'Year in training';

  @override
  String anRangeDays(int days) {
    return 'Last $days days';
  }

  @override
  String anTrendRolling(int days) {
    return 'Trends (last $days days)';
  }

  @override
  String anSetsPerMuscleRolling(int days) {
    return 'Sets per muscle (last $days days)';
  }

  @override
  String anMevRangeLabel(int mev) {
    return 'MEV reference: ≈$mev sets for this range';
  }

  @override
  String get anPromptRollingNote =>
      'This window has enough data; focus on progressive-overload trends and balanced per-muscle volume.';

  @override
  String get anPromptRollingNoteSparse =>
      'This window has little data; focus on recovery status and muscle rotation.';

  @override
  String anPromptLoadRatio(String ratio) {
    return '- Acute:chronic load ratio (7d ÷ 28d baseline): $ratio (guardrail reference, not injury prediction)';
  }

  @override
  String get anPromptLoadRatioNoData =>
      '- Acute:chronic load ratio: not enough baseline yet';

  @override
  String get anOutputModeLabel => 'Output';

  @override
  String get anOutputModeReview => 'Review only';

  @override
  String get anOutputModeReviewPlan => 'Review + next-week plan';

  @override
  String get anPromptOutputReviewPart1 =>
      '**Part 1: Data interpretation & next-phase advice**';

  @override
  String get anPromptOutputReviewDetail =>
      'Include:\n- Data interpretation (volume / frequency / muscle balance / recovery)\n- Problem list (imbalance, under-recovery, plateau signals)\n- 2-3 actionable adjustments for the next phase (incl. deload timing)';

  @override
  String get anPromptClosingReview =>
      'Interpret the data first, then give next-phase adjustments.';

  @override
  String get anPromptJsonHardRules =>
      'JSON hard constraints: at most 7 items in `days`; `dayOfWeek` must be an integer 1-7; never output multi-week or monthly structures.';

  @override
  String get anRangeCustom => 'Custom';

  @override
  String get statsAiReviewSubtitle =>
      'Pick a rolling review window anchored on today';

  @override
  String aiImportWarnOutOfRange(int count) {
    return '$count out-of-range days dropped (e.g. dayOfWeek > 7) — the AI may have emitted a multi-week plan, please double-check';
  }

  @override
  String aiImportWarnDuplicate(String days) {
    return 'Duplicate training days ($days) — multiple plans will land on the same date';
  }

  @override
  String get historySearchTooltip => 'Search exercises';

  @override
  String get historySearchHint => 'Search exercise (bench…)';

  @override
  String get historySearchNoResults => 'No workouts found for this exercise';

  @override
  String historySearchBestSet(String weight, int reps) {
    return 'Best ${weight}kg × $reps';
  }

  @override
  String historySearch1rm(String value) {
    return '1RM $value';
  }

  @override
  String get historySearchNoSetData => 'No per-set data';

  @override
  String get historyYearAll => 'All';

  @override
  String historyMonthHeader(int year, int month) {
    return '$month/$year';
  }

  @override
  String historyMonthCount(int count) {
    return '$count workouts';
  }

  @override
  String get statsHeatmapWdMon => 'M';

  @override
  String get statsHeatmapWdWed => 'W';

  @override
  String get statsHeatmapWdFri => 'F';

  @override
  String get historyDeleteConfirmTitle => 'Delete this record?';

  @override
  String get historyDeletedSnack => 'Deleted';

  @override
  String get historyUndo => 'Undo';

  @override
  String get exportHistoryFailedGeneric => 'Export failed, please try again';

  @override
  String get trainingDiscardTitle => 'Discard this workout?';

  @override
  String get trainingDiscardBody => 'Unsaved sets and duration will be lost.';

  @override
  String get semanticPause => 'Pause';

  @override
  String get semanticEndWorkout => 'End workout';

  @override
  String get semanticDeleteWorkout => 'Delete this workout';

  @override
  String semanticRestSecondsLeft(Object seconds) {
    return '$seconds seconds left';
  }

  @override
  String get tooltipAcwr =>
      'Ratio of the last 7 days to the 28-day average training volume. 0.8-1.3 is steady; well above that suggests backing off.';

  @override
  String get tooltipMayhew => 'Estimated one-rep max (Mayhew formula)';

  @override
  String get heatmapLegendLess => 'Less';

  @override
  String get heatmapLegendMore => 'More';

  @override
  String get statsHabitFuture => 'Upcoming';

  @override
  String get histDateToday => 'Today';

  @override
  String get histDateYesterday => 'Yesterday';

  @override
  String histDateShort(int m, int d) {
    return '$m/$d';
  }

  @override
  String histDateFull(int y, int m, int d, String weekday) {
    return '$weekday, $m/$d/$y';
  }

  @override
  String get histWeekdayMon => 'Monday';

  @override
  String get histWeekdayTue => 'Tuesday';

  @override
  String get histWeekdayWed => 'Wednesday';

  @override
  String get histWeekdayThu => 'Thursday';

  @override
  String get histWeekdayFri => 'Friday';

  @override
  String get histWeekdaySat => 'Saturday';

  @override
  String get histWeekdaySun => 'Sunday';

  @override
  String get profileTitle => 'Personal profile';

  @override
  String get profileFirstRunHeading => 'Let\'s get to know you';

  @override
  String get profileEditHeading => 'Personal details';

  @override
  String get profileSubheading =>
      'Used for calorie estimates and personalized training suggestions. You can edit these anytime in Settings.';

  @override
  String get profileAgeLabel => 'Age';

  @override
  String get profileAgeHint => 'e.g. 28';

  @override
  String get profileAgeUnit => 'yrs';

  @override
  String get profileHeightLabel => 'Height';

  @override
  String get profileHeightHint => 'e.g. 175';

  @override
  String get profileHeightUnit => 'cm';

  @override
  String get profileWeightLabel => 'Weight';

  @override
  String get profileWeightHint => 'e.g. 70.5';

  @override
  String get profileWeightUnit => 'kg';

  @override
  String get profileInjuryQuestion => 'Any injuries or discomfort?';

  @override
  String get profileNoInjury => 'No injuries';

  @override
  String get profileHasInjury => 'Yes';

  @override
  String get profileInjuryNotesHint => 'Briefly describe it (optional)';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSkip => 'Skip';

  @override
  String get profileSkipForNow =>
      'Skip for now — you can fill it in later in Settings';

  @override
  String get profileInvalidAge =>
      'Age should be a whole number between 10 and 120 (or leave it empty)';

  @override
  String get profileInvalidHeight =>
      'Height should be between 100 and 250 cm (or leave it empty)';

  @override
  String get profileInvalidWeight =>
      'Weight should be between 20 and 300 kg (or leave it empty)';

  @override
  String get settingsProfileSection => 'My profile';

  @override
  String get settingsProfileTitle => 'Personal profile';

  @override
  String get settingsProfileSubtitle => 'Age, height, weight, and injuries';

  @override
  String get reminderTitle => 'Workout reminders';

  @override
  String get reminderAdd => 'Add reminder';

  @override
  String get reminderEmptyTitle => 'No reminders yet';

  @override
  String get reminderEmptyBody =>
      'Pick a time and get a local notification to work out.';

  @override
  String get reminderDaily => 'Every day';

  @override
  String get reminderOnce => 'Once';

  @override
  String reminderOnceOn(String date) {
    return 'On $date';
  }

  @override
  String get reminderDeleteTooltip => 'Delete reminder';

  @override
  String get reminderNewTitle => 'New reminder';

  @override
  String get reminderEditTitle => 'Edit reminder';

  @override
  String get reminderTimeLabel => 'Time';

  @override
  String get reminderRepeatLabel => 'Repeat';

  @override
  String get reminderDateLabel => 'Date';

  @override
  String get reminderSave => 'Save';

  @override
  String get reminderCancel => 'Cancel';

  @override
  String reminderSaved(String summary) {
    return 'Reminder set: $summary';
  }

  @override
  String get reminderDeleted => 'Reminder deleted';

  @override
  String get reminderTimePast => 'That time has passed — pick a future time';

  @override
  String get reminderSaveFailed =>
      'Could not save the reminder. Please try again.';

  @override
  String get settingsReminderTitle => 'Workout reminders';

  @override
  String get settingsReminderSubtitle =>
      'Set a time for a local workout notification';

  @override
  String get notifWorkoutReminderTitle => 'Time to work out';

  @override
  String get notifWorkoutReminderBody =>
      'It\'s time — open Veloce and start today\'s workout.';

  @override
  String get dietTitle => 'Meal plan';

  @override
  String get dietAddFood => 'Add food';

  @override
  String get dietAiImport => 'AI import';

  @override
  String get dietEmptyBody =>
      'Add foods manually, or let AI generate a meal plan for you.';

  @override
  String get dietTotalCalories => 'Total calories';

  @override
  String dietCaloriesUnit(int value) {
    return '$value kcal';
  }

  @override
  String get dietProtein => 'Protein';

  @override
  String get dietCarbs => 'Carbs';

  @override
  String get dietFat => 'Fat';

  @override
  String get dietMealBreakfast => 'Breakfast';

  @override
  String get dietMealLunch => 'Lunch';

  @override
  String get dietMealDinner => 'Dinner';

  @override
  String get dietMealSnack => 'Snack';

  @override
  String get dietDeleteFood => 'Delete food';

  @override
  String get dietAddFoodTitle => 'Add food';

  @override
  String get dietEditFoodTitle => 'Edit food';

  @override
  String get dietMealLabel => 'Meal';

  @override
  String get dietFoodName => 'Food name';

  @override
  String get dietFoodNameHint => 'e.g. Oatmeal';

  @override
  String get dietCaloriesLabel => 'Calories (kcal)';

  @override
  String get dietCaloriesInvalid =>
      'Enter a food name and calories greater than 0';

  @override
  String get dietProteinLabel => 'Protein (g, optional)';

  @override
  String get dietCarbsLabel => 'Carbs (g, optional)';

  @override
  String get dietFatLabel => 'Fat (g, optional)';

  @override
  String get dietSave => 'Save';

  @override
  String get dietCancel => 'Cancel';

  @override
  String get dietNoFoodsInMeal => 'No foods added yet';

  @override
  String get dietAiTitle => 'Import meal plan with AI';

  @override
  String get dietAiPromptHeading => 'Step 1: Copy the prompt to your AI';

  @override
  String get dietAiCopyPrompt => 'Copy prompt';

  @override
  String get dietAiPromptCopied => 'Prompt copied';

  @override
  String get dietAiPasteHeading => 'Step 2: Paste the AI reply';

  @override
  String get dietAiPasteHint =>
      'Paste JSON or text, e.g. Breakfast: Oatmeal 300 kcal protein 12g';

  @override
  String get dietAiParse => 'Parse & preview';

  @override
  String get dietAiParseError =>
      'Couldn\'t find any foods with calories. Check that the reply includes kcal for each food.';

  @override
  String get dietAiEmptyInput => 'Paste the AI reply first';

  @override
  String dietAiPreviewHeading(int count) {
    return '$count foods to import';
  }

  @override
  String get dietAiImportConfirm => 'Import';

  @override
  String dietAiImportSuccess(int count) {
    return 'Imported $count foods';
  }

  @override
  String get dietImportFailed => 'Import failed. Please try again.';

  @override
  String get prefFocusAreaCardio => 'Cardio';

  @override
  String get prefFocusAreaOther => 'Other';

  @override
  String get movementPatternPush => 'Push';

  @override
  String get movementPatternPull => 'Pull';

  @override
  String get movementPatternSquat => 'Squat';

  @override
  String get movementPatternHinge => 'Hip hinge';

  @override
  String get movementPatternCore => 'Core';

  @override
  String get exerciseTagStrength => 'Strength';

  @override
  String get exerciseTagStretch => 'Stretch';

  @override
  String get exerciseTagPlyometrics => 'Plyometrics';

  @override
  String get exerciseTagWeightlifting => 'Weightlifting';

  @override
  String get exerciseTagStrongman => 'Strongman';

  @override
  String get exerciseTagCardio => 'Cardio';

  @override
  String get exFilterDifficulty => 'Difficulty';

  @override
  String get exFilterPattern => 'Movement pattern';

  @override
  String get exFilterEquipment => 'Equipment';

  @override
  String get equipmentBodyweightFilter => 'Bodyweight';

  @override
  String get exBeginnerRecommendations => 'Beginner picks';

  @override
  String get exAllExercises => 'All exercises';

  @override
  String get runningTitle => 'Run';

  @override
  String get runningEntryTitle => 'Running mode';

  @override
  String get runningEntrySubtitle =>
      'Record your route, distance, and pace with GPS';

  @override
  String get runningStart => 'Start run';

  @override
  String get runningPause => 'Pause';

  @override
  String get runningResume => 'Resume';

  @override
  String get runningFinish => 'Finish & save';

  @override
  String get runningDone => 'Done';

  @override
  String get runningDiscard => 'Discard';

  @override
  String get runningCancel => 'Cancel';

  @override
  String get runningDiscardConfirmTitle => 'Discard this run?';

  @override
  String get runningDiscardConfirmBody =>
      'This run\'s time and route will not be saved.';

  @override
  String get runningFinishConfirmTitle => 'Finish and save this run?';

  @override
  String get runningFinishConfirmBody =>
      'This will save the elapsed time, distance, and GPS route.';

  @override
  String get runningDistance => 'Distance';

  @override
  String get runningDuration => 'Time';

  @override
  String get runningPace => 'Avg pace';

  @override
  String runningPaceUnit(String pace) {
    return '$pace /km';
  }

  @override
  String get runningGpsWaiting => 'Waiting for GPS signal…';

  @override
  String get runningMapAttribution =>
      'Map data © OpenStreetMap contributors · © CARTO';

  @override
  String get runningSetupTitle => 'Before you run';

  @override
  String get runningSetupHint =>
      'Allow location as \"Always\", and add Veloce to the battery optimization allowlist so tracking keeps running with the screen off or the app in the background.';

  @override
  String get runningRequestPermission => 'Allow location';

  @override
  String get runningRequestBackgroundPermission => 'Allow all the time';

  @override
  String get runningBatteryWhitelist => 'Battery allowlist';

  @override
  String get runningOpenSettings => 'Open system settings';

  @override
  String get runningOpenLocationSettings => 'Turn on location';

  @override
  String get runningPermissionWhileInUse =>
      'Location: while in use (may stop in background)';

  @override
  String get runningPermissionAlways => 'Location: allowed all the time';

  @override
  String get runningPermissionDenied => 'Location: not allowed';

  @override
  String get runningPermissionChecking => 'Checking location permission…';

  @override
  String get runningStartErrorLocationDisabled =>
      'Turn on your phone\'s location (GPS) first.';

  @override
  String get runningStartErrorPermissionDenied =>
      'No location permission, so the route cannot be recorded. Tap \"Allow location\" above.';

  @override
  String get runningStartErrorPermissionDeniedForever =>
      'Location permission was permanently denied. Tap \"Open system settings\" to allow it.';

  @override
  String get runningSaveError =>
      'Could not save, but your run is still here. Tap \"Finish & save\" to try again.';

  @override
  String get runningSaved => 'Saved';

  @override
  String get runningSavedSummary => 'This run is now in your history';

  @override
  String get runningHistoryTitle => 'Recent runs';

  @override
  String get runningHistoryEmpty => 'No runs yet';

  @override
  String get runningNoMapPoints => 'No GPS points yet';

  @override
  String get runningNotificationTitle => 'Veloce is recording your run';

  @override
  String get runningNotificationText => 'Recording GPS route';

  @override
  String get settingsPrivacyPermLocation =>
      '• Location and running route (ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION / ACCESS_BACKGROUND_LOCATION / FOREGROUND_SERVICE_LOCATION / WAKE_LOCK): used only when you start a run, to record your GPS route, distance, and pace. With \"Always allow\" selected, tracking can continue with the screen off or in the background. Routes stay on your device and are not used for ads or tracking';

  @override
  String get pfCardioDurationLabel => 'Target time';

  @override
  String get pfCardioDistanceLabel => 'Target distance';

  @override
  String get pfDecreaseCardioDuration => 'Decrease by one minute';

  @override
  String get pfIncreaseCardioDuration => 'Increase by one minute';

  @override
  String get pfDecreaseCardioDistance => 'Decrease by 100 m';

  @override
  String get pfIncreaseCardioDistance => 'Increase by 100 m';

  @override
  String get cardioMinutesShort => 'min';

  @override
  String get cardioKilometersShort => 'km';

  @override
  String get cardioMetersShort => 'm';

  @override
  String cardioTargetDuration(int minutes) {
    return 'Target $minutes min';
  }

  @override
  String cardioTargetDistanceKm(String km) {
    return 'Target $km km';
  }

  @override
  String cardioDistanceKmValue(String km) {
    return '$km km';
  }

  @override
  String cardioDistanceMetersValue(int meters) {
    return '$meters m';
  }

  @override
  String get trainingCardioTarget => 'Cardio target';

  @override
  String get trainingCardioInProgress => 'Cardio · in progress';

  @override
  String get trainingCardioPaused => 'Cardio · paused';

  @override
  String get trainingFinishCardio => 'Finish cardio';

  @override
  String get trainingCardioDistanceTitle => 'Record this distance';

  @override
  String get trainingCardioDurationLabel => 'Time';

  @override
  String get trainingCardioDistanceFieldLabel => 'Distance covered';

  @override
  String get trainingCardioUnitLabel => 'Unit';

  @override
  String get trainingCardioDistanceInvalid => 'Enter a distance greater than 0';

  @override
  String get trainingCardioDistanceSave => 'Save';

  @override
  String trainingSavedCardio(String summary) {
    return 'Cardio saved · $summary';
  }

  @override
  String widgetProgressSummaryCardio(String name, String target) {
    return '$name · $target';
  }

  @override
  String planDetailCardioDuration(int minutes) {
    return 'Target $minutes min';
  }

  @override
  String planDetailCardioDistance(String distance) {
    return 'Target distance $distance';
  }

  @override
  String get recDetailStatCardioTime => 'Cardio time';

  @override
  String get recDetailStatCardioDistance => 'Cardio distance';

  @override
  String get recDetailStatCardioPace => 'Avg pace';

  @override
  String get statsCardioSection => 'Cardio stats';

  @override
  String get statsCardioTotalDuration => 'Total cardio time';

  @override
  String get statsCardioTotalDistance => 'Total distance';

  @override
  String get statsCardioAvgPace => 'Average pace';

  @override
  String get runningGo => 'GO';

  @override
  String get runningPrepTitle => 'Ready for a run?';

  @override
  String get runningPrepSubtitle =>
      'Once GPS is ready, Veloce tracks your route, distance, and pace.';

  @override
  String get cardioModeRunning => 'Running mode';

  @override
  String get cardioModeWalking => 'Brisk walking mode';

  @override
  String get cardioModeSwimming => 'Swimming mode';

  @override
  String get runningStartWalking => 'Start brisk walk';

  @override
  String get runningStartSwimming => 'Start swimming';

  @override
  String get walkingPrepTitle => 'Ready for a brisk walk?';

  @override
  String get swimmingPrepTitle => 'Ready for a swim?';

  @override
  String get swimmingPrepSubtitle =>
      'Start the timer, then enter your swim distance when finished.';

  @override
  String get swimmingPrepHint =>
      'Works indoors too. Enter the distance when you finish to log your swim.';

  @override
  String get swimmingActiveHint =>
      'Keep your rhythm. Enter the distance when you finish.';

  @override
  String get runningHistoryTitleWalking => 'Recent walks';

  @override
  String get runningHistoryTitleSwimming => 'Recent swims';

  @override
  String get runningHistoryEmptyWalking => 'No walks yet';

  @override
  String get runningHistoryEmptySwimming => 'No swims yet';

  @override
  String get runningGpsSearching => 'Searching for GPS…';

  @override
  String get runningGpsLocked => 'GPS locked';

  @override
  String runningGpsAccuracy(int accuracy) {
    return 'Accuracy ±$accuracy m';
  }

  @override
  String get runningGpsLocating => 'Locating…';

  @override
  String get runningGpsUnavailable => 'GPS unavailable — check location access';

  @override
  String get runningGuidePrecise =>
      'Precise location: turn on “Precise location” in location permission';

  @override
  String get runningGuideBackground =>
      'Allow all the time: keep recording when locked or in background';

  @override
  String get runningGuideBattery =>
      'Battery allowlist: tap the battery button below to add Veloce';

  @override
  String get settingsMyProfileTitle => 'My profile';

  @override
  String get settingsMyProfileSubtitle =>
      'Profile and AI training preferences in one place';

  @override
  String get settingsTrainingSection => 'Training';

  @override
  String get settingsRestReminderGroup => 'Rest reminder';

  @override
  String get settingsAboutVeloce => 'About Veloce';

  @override
  String get settingsAboutVeloceSubtitle =>
      'Version, updates, privacy policy, licenses and credits';

  @override
  String get profileGenderLabel => 'Sex';

  @override
  String get profileGenderMale => 'Male';

  @override
  String get profileGenderFemale => 'Female';

  @override
  String get aboutCheckUpdate => 'Check for updates';

  @override
  String get aboutCheckingUpdate => 'Checking for updates…';

  @override
  String get aboutUpToDate => 'You\'re on the latest version';

  @override
  String aboutUpdateAvailableTitle(String version) {
    return 'New version v$version available';
  }

  @override
  String aboutUpdateAvailableBody(String current, String latest) {
    return 'Current version $current, latest $latest. Open GitHub to view and download the update?';
  }

  @override
  String get aboutDownloadUpdate => 'Download';

  @override
  String get aboutUpdateCheckFailed =>
      'Couldn\'t check for updates. Check your connection and try again';

  @override
  String get aboutOpenSourceLicenses => 'Open-source licenses';

  @override
  String get aboutAcknowledgements => 'Acknowledgements';

  @override
  String get aboutLinkOpenFailed => 'Couldn\'t open link — copied to clipboard';

  @override
  String get aboutOpenGitHub => 'Open GitHub repository';

  @override
  String get pfScheduleHeading => 'Schedule';

  @override
  String get pfScheduleToday => 'Today only';

  @override
  String get pfScheduleTodayHint =>
      'Schedule today only; don\'t repeat automatically';

  @override
  String get pfScheduleWeekly => 'Sync weekly';

  @override
  String get pfScheduleWeeklyHint =>
      'Repeat this plan on this weekday every week';

  @override
  String get pfTransitionRestHeading => 'Rest between exercises';

  @override
  String get pfTransitionRestHint =>
      'Set each transition separately; unset ones use the plan default rest';

  @override
  String get pfTransitionRestPickTitle => 'Set transition rest';

  @override
  String get aiCardioTargetMissing => 'No cardio target (duration or distance)';

  @override
  String get caloriesTitle => 'Today\'s energy';

  @override
  String get caloriesIntake => 'Intake';

  @override
  String get caloriesExpenditure => 'Burn';

  @override
  String get caloriesDeficit => 'Deficit';

  @override
  String caloriesSurplus(int kcal) {
    return '$kcal kcal surplus';
  }

  @override
  String get caloriesEstimateDisclaimer => 'Estimate only';

  @override
  String caloriesExerciseEstimate(int kcal) {
    return '≈ $kcal kcal · estimate only';
  }

  @override
  String get caloriesProfileIncomplete =>
      'Complete sex, age, height and weight to estimate';

  @override
  String get caloriesBmr => 'Basal metabolism';

  @override
  String get caloriesDailyActivity => 'Daily activity';

  @override
  String get caloriesWorkout => 'Workout burn';

  @override
  String get caloriesDailyTotal => 'Daily total burn';

  @override
  String historyCaloriesEstimate(int kcal) {
    return '≈ $kcal kcal';
  }

  @override
  String get caloriesNeedWeight => 'Add your weight to estimate';

  @override
  String planDetailSetsSeconds(int sets, int seconds) {
    return '$sets sets × ${seconds}s per set';
  }

  @override
  String widgetProgressSummaryHold(
    String name,
    int current,
    int total,
    int seconds,
  ) {
    return '$name $current/$total sets · ${seconds}s/set';
  }

  @override
  String get pfTargetSecondsLabel => 'Seconds per set';

  @override
  String aiHoldTarget(int seconds) {
    return '${seconds}s/set';
  }

  @override
  String get pfScheduleWeeklyDaysLabel =>
      'Choose weekdays to repeat (multiple allowed)';

  @override
  String get pfScheduleSelectWeekdayRequired => 'Pick at least one day';

  @override
  String get aiEditWeekdays => 'Edit weekdays';

  @override
  String get trainingRestEnded => 'Rest finished';

  @override
  String get trainingRestEndedHint => 'Hold for 1 second to start the next set';

  @override
  String get trainingPrepareCountdown => 'Get ready';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsFeedbackSubtitle => 'Email us or open a GitHub issue';

  @override
  String get feedbackMailSubject => 'Feedback';

  @override
  String get feedbackIntro => 'Found a problem or have an idea? Let Leo know.';

  @override
  String get feedbackEmailTitle => 'Email feedback';

  @override
  String get feedbackEmailSubtitle =>
      'The app version is added to the subject automatically';

  @override
  String get feedbackIssueTitle => 'Open a GitHub issue';

  @override
  String get feedbackIssueSubtitle => 'Best for bugs and feature requests';

  @override
  String get feedbackCopyEmail => 'Copy email';

  @override
  String get statsBodyData => 'Body data';

  @override
  String get statsBodyDataSubtitle => 'Track weight, body fat and waist';

  @override
  String get bodyDataWeight => 'Weight (kg)';

  @override
  String get bodyDataBodyFat => 'Body fat (%)';

  @override
  String get bodyDataWaist => 'Waist (cm)';

  @override
  String get bodyDataAdd => 'Add entry';

  @override
  String get bodyDataEmpty => 'No body data yet — add your first entry';

  @override
  String get bodyDataAtLeastOne => 'Fill in at least one field';

  @override
  String get bodyDataInvalid => 'Enter a valid number';

  @override
  String get bodyDataDelete => 'Delete entry';

  @override
  String get bodyDataNoTrend => 'Add at least two entries to see the trend';

  @override
  String trainingLastBest(String weight, int reps) {
    return 'Last: ${weight}kg × $reps reps';
  }

  @override
  String trainingLastBodyweight(int reps) {
    return 'Last: bodyweight × $reps reps';
  }

  @override
  String get trainingIncreaseHint =>
      'You hit the target last time — try adding weight';

  @override
  String get trainingExerciseMenu => 'Exercise options';

  @override
  String get trainingReplaceExercise => 'Replace exercise';

  @override
  String get trainingSkipExercise => 'Skip this exercise';

  @override
  String get trainingSkipExerciseConfirmTitle => 'Skip this exercise?';

  @override
  String get trainingSkipExerciseConfirmBody =>
      'This exercise will be skipped and not recorded. Other exercises are unaffected.';

  @override
  String get trainingNoAlternativeExercise =>
      'No replacement exercises available';

  @override
  String get trainingAddRpeNote => 'Add RPE / notes';

  @override
  String trainingRpeSummary(int rpe, String note) {
    return 'RPE $rpe · $note';
  }

  @override
  String get trainingRpeTitle => 'How did this workout feel?';

  @override
  String get trainingRpeHint => 'RPE 1–10: 1 = very easy, 10 = maximal effort';

  @override
  String get trainingNoteLabel => 'Workout note';

  @override
  String get trainingNoteHint => 'How you felt, or what to improve next time';

  @override
  String get completedShareSummary => 'Share summary';

  @override
  String get completedShareSubject => 'Veloce workout summary';

  @override
  String trainingSavedDuration(String duration) {
    return 'Duration $duration';
  }

  @override
  String get exerciseDemoBadge => 'Movement demo · auto play';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get hiitTitle => 'HIIT / Tabata';

  @override
  String get hiitTabata => 'Tabata';

  @override
  String get hiitCustom => 'Custom HIIT';

  @override
  String get hiitWork => 'Work (seconds)';

  @override
  String get hiitRest => 'Rest (seconds)';

  @override
  String get hiitRounds => 'Rounds';

  @override
  String get hiitReady => 'Ready';

  @override
  String get hiitWorkPhase => 'Work';

  @override
  String get hiitRestPhase => 'Rest';

  @override
  String get hiitDone => 'Done';

  @override
  String get hiitStart => 'Start';

  @override
  String get hiitPause => 'Pause';

  @override
  String get hiitReset => 'Reset';

  @override
  String hiitRoundProgress(int current, int total) {
    return 'Round $current / $total';
  }

  @override
  String get reportsTitle => 'Training reports';

  @override
  String get reportsWeekly => 'Weekly';

  @override
  String get reportsMonthly => 'Monthly';

  @override
  String get reportsYearly => 'Yearly';

  @override
  String reportsStreakDays(int days) {
    return '$days-day check-in streak';
  }

  @override
  String get reportsSessions => 'Workouts';

  @override
  String get reportsDuration => 'Time';

  @override
  String get reportsTotalSets => 'Sets';

  @override
  String get reportsVolume => 'Volume';

  @override
  String get settingsPrivacyPermInstallPackages =>
      '• Install apps (REQUEST_INSTALL_PACKAGES): used only to open the system installer after an in-app update download; whether to allow unknown apps is decided by you in system settings';

  @override
  String get aboutUpdateNotesTitle => 'What\'s new';

  @override
  String get aboutUpdateNow => 'Update now';

  @override
  String get aboutUpdateLater => 'Later';

  @override
  String get aboutDownloadStarting => 'Preparing download…';

  @override
  String get aboutDownloadProgress => 'Downloading update…';

  @override
  String get aboutDownloadBackground => 'Download in background';

  @override
  String get aboutDownloadCancel => 'Cancel download';

  @override
  String get aboutDownloadRetry => 'Retry';

  @override
  String aboutDownloadFailedDetail(String error) {
    return 'Download failed: $error';
  }

  @override
  String get aboutDownloadSuccess =>
      'Download complete — opening the system installer…';

  @override
  String get aboutDownloadPermission =>
      'Allow Veloce to install unknown apps in system settings, then return to continue';

  @override
  String get aboutDownloadInstallFailed =>
      'Couldn\'t open the system installer. Please try again';

  @override
  String get aboutDownloadChecksum => 'APK checksum mismatch. Please try again';

  @override
  String get aboutDownloadMirror =>
      'Direct connection was slow — switched to a mirror';

  @override
  String get aboutInstallUpdate => 'Install';

  @override
  String get runningGpsLocatingMap => 'Locating…';

  @override
  String get runningGpsWeak => 'Weak signal — move to an open area';

  @override
  String get runningGpsReady => 'GPS is ready — you can start';

  @override
  String get runningRecenter => 'Recenter';

  @override
  String aiImportConfirmUnmatched(int count) {
    return '$count exercises are unmatched and will be kept as \"no details\". You can rematch them later in the plan details.';
  }

  @override
  String get planRematchAction => 'Rematch exercises';

  @override
  String get planRematching => 'Rematching…';

  @override
  String planRematchSuccess(int count) {
    return 'Filled in details and muscles for $count exercises';
  }

  @override
  String get planRematchNone =>
      'These exercises still don\'t match the current library';

  @override
  String get planRematchFailed => 'Rematch failed. Please try again';
}
