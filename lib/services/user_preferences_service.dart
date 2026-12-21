import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User training preferences for AI plan generation and personalization
class UserPreferences {
  final String goal;
  final String experience;
  final String equipment;
  final int frequency;
  final String focusAreas;
  final double bodyWeight;
  final int age; // 0 = 未填
  final double heightCm; // 0 = 未填
  /// 'male' / 'female' / ''（未填）。热量 BMR 估算需要。
  final String gender;
  final bool hasInjury;
  final String injuryNotes;

  const UserPreferences({
    this.goal = 'muscle_building',
    this.experience = 'intermediate',
    this.equipment = 'gym',
    this.frequency = 4,
    this.focusAreas = '',
    this.bodyWeight = 0.0,
    this.age = 0,
    this.heightCm = 0.0,
    this.gender = '',
    this.hasInjury = false,
    this.injuryNotes = '',
  });

  /// Splits comma-separated focus areas into a list
  List<String> get focusAreasList {
    if (focusAreas.isEmpty) return [];
    return focusAreas.split(',').where((s) => s.isNotEmpty).toList();
  }

  UserPreferences copyWith({
    String? goal,
    String? experience,
    String? equipment,
    int? frequency,
    String? focusAreas,
    double? bodyWeight,
    int? age,
    double? heightCm,
    String? gender,
    bool? hasInjury,
    String? injuryNotes,
  }) {
    return UserPreferences(
      goal: goal ?? this.goal,
      experience: experience ?? this.experience,
      equipment: equipment ?? this.equipment,
      frequency: frequency ?? this.frequency,
      focusAreas: focusAreas ?? this.focusAreas,
      bodyWeight: bodyWeight ?? this.bodyWeight,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      gender: gender ?? this.gender,
      hasInjury: hasInjury ?? this.hasInjury,
      injuryNotes: injuryNotes ?? this.injuryNotes,
    );
  }

  @override
  String toString() {
    return 'UserPreferences(goal: $goal, experience: $experience, equipment: $equipment, frequency: $frequency, focusAreas: $focusAreas, bodyWeight: $bodyWeight, age: $age, heightCm: $heightCm, gender: $gender, hasInjury: $hasInjury, injuryNotes: $injuryNotes)';
  }
}

/// Service for reading/writing user training preferences via SharedPreferences
class UserPreferencesService {
  /// 首次个人资料引导是否已处理（保存或跳过都置位）。
  static const String profileSetupDoneKey = 'profile_setup_done';

  static const String _keyGoal = 'pref_goal';
  static const String _keyExperience = 'pref_experience';
  static const String _keyEquipment = 'pref_equipment';
  static const String _keyFrequency = 'pref_frequency';
  static const String _keyFocusAreas = 'pref_focus_areas';
  static const String _keyBodyWeight = 'pref_body_weight';
  static const String _keyAge = 'pref_age';
  static const String _keyHeightCm = 'pref_height_cm';
  static const String _keyGender = 'pref_gender';
  static const String _keyHasInjury = 'pref_has_injury';
  static const String _keyInjuryNotes = 'pref_injury_notes';

  /// Load user preferences from SharedPreferences
  /// Returns a UserPreferences object with defaults if not set
  Future<UserPreferences> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return UserPreferences(
        goal: prefs.getString(_keyGoal) ?? 'muscle_building',
        experience: prefs.getString(_keyExperience) ?? 'intermediate',
        equipment: prefs.getString(_keyEquipment) ?? 'gym',
        frequency: prefs.getInt(_keyFrequency) ?? 4,
        focusAreas: prefs.getString(_keyFocusAreas) ?? '',
        bodyWeight: prefs.getDouble(_keyBodyWeight) ?? 0.0,
        age: prefs.getInt(_keyAge) ?? 0,
        heightCm: prefs.getDouble(_keyHeightCm) ?? 0.0,
        gender: prefs.getString(_keyGender) ?? '',
        hasInjury: prefs.getBool(_keyHasInjury) ?? false,
        injuryNotes: prefs.getString(_keyInjuryNotes) ?? '',
      );
    } catch (e) {
      debugPrint('Error loading user preferences: $e');
      return const UserPreferences();
    }
  }

  /// Save user preferences to SharedPreferences
  ///
  /// bodyWeight=0 = 清除已存体重（统计侧 bodyWeight<=0 一律按未设置处理，
  /// 见 bodyweight_coefficient_service / stats_calculator_service）。
  /// 保存失败时 rethrow：偏好是用户明确录入的数据，不允许静默丢失，
  /// 由 UI 层向用户提示。
  Future<void> savePreferences(UserPreferences prefs) async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      await sharedPreferences.setString(_keyGoal, prefs.goal);
      await sharedPreferences.setString(_keyExperience, prefs.experience);
      await sharedPreferences.setString(_keyEquipment, prefs.equipment);
      await sharedPreferences.setInt(_keyFrequency, prefs.frequency);
      await sharedPreferences.setString(_keyFocusAreas, prefs.focusAreas);
      await sharedPreferences.setDouble(_keyBodyWeight, prefs.bodyWeight);
      await sharedPreferences.setInt(_keyAge, prefs.age);
      await sharedPreferences.setDouble(_keyHeightCm, prefs.heightCm);
      await sharedPreferences.setString(_keyGender, prefs.gender);
      await sharedPreferences.setBool(_keyHasInjury, prefs.hasInjury);
      await sharedPreferences.setString(_keyInjuryNotes, prefs.injuryNotes);
    } catch (e) {
      debugPrint('Error saving user preferences: $e');
      rethrow;
    }
  }
}
