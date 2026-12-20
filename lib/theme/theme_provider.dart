import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

/// 主题状态管理 Provider
class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'selected_theme';
  static const String _darkModeKey = 'dark_mode_enabled';

  // Veloce 橙暗色是唯一主题；旧持久化值一律映射到它。
  AppThemeType _currentThemeType = AppThemeType.veloce;
  AppThemeData _currentTheme = veloceOrangeTheme;
  bool _isDarkMode = true;

  AppThemeType get currentThemeType => _currentThemeType;
  bool get isDarkMode => _isDarkMode;

  /// 获取当前主题（根据深色模式设置返回对应变体）
  AppThemeData get currentTheme =>
      _isDarkMode ? _currentTheme.dark : _currentTheme;

  /// 初始化主题（从存储加载）
  Future<void> initialize() async {
    try {
      await SharedPreferences.getInstance();
      // Veloce 只保留暗色橙主题：忽略旧的浅色/多主题偏好。
      _currentThemeType = AppThemeType.veloce;
      _currentTheme = veloceOrangeTheme;
      _isDarkMode = true;
    } catch (e) {
      debugPrint('Error loading theme: $e');
    }
    notifyListeners();
  }

  /// 切换主题
  Future<void> setTheme(AppThemeType type) async {
    if (_currentThemeType == AppThemeType.veloce) return;
    _currentThemeType = AppThemeType.veloce;
    _currentTheme = veloceOrangeTheme;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, 'veloce');
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }

    notifyListeners();
  }

  /// 设置深色模式
  Future<void> setDarkMode(bool enabled) async {
    if (_isDarkMode == enabled) return;

    _isDarkMode = enabled;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, enabled);
    } catch (e) {
      debugPrint('Error saving dark mode: $e');
    }

    notifyListeners();
  }
}
