import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class PreferenceService extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _initialized = false;

  bool _isDarkMode = false;
  int _dailyCalorieGoal = AppConstants.defaultDailyCalories;
  bool _notificationsEnabled = true;
  String _unitSystem = 'metric';
  String _userName = 'Health Enthusiast';
  String? _userPhoto;

  bool get isDarkMode => _isDarkMode;
  int get dailyCalorieGoal => _dailyCalorieGoal;
  bool get notificationsEnabled => _notificationsEnabled;
  String get unitSystem => _unitSystem;
  String get userName => _userName;
  String? get userPhoto => _userPhoto;

  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();

    _isDarkMode = _prefs.getBool(AppConstants.prefKeyThemeMode) ?? false;
    _dailyCalorieGoal = _prefs.getInt(AppConstants.prefKeyCalorieGoal) ?? AppConstants.defaultDailyCalories;
    _notificationsEnabled = _prefs.getBool(AppConstants.prefKeyNotifications) ?? true;
    _unitSystem = _prefs.getString(AppConstants.prefKeyUnitSystem) ?? 'metric';
    _userName = _prefs.getString(AppConstants.prefKeyUserName) ?? 'Health Enthusiast';
    _userPhoto = _prefs.getString(AppConstants.prefKeyUserPhoto);

    _initialized = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _prefs.setBool(AppConstants.prefKeyThemeMode, value);
    notifyListeners();
  }

  Future<void> setDailyCalorieGoal(int goal) async {
    _dailyCalorieGoal = goal;
    await _prefs.setInt(AppConstants.prefKeyCalorieGoal, goal);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _prefs.setBool(AppConstants.prefKeyNotifications, value);
    notifyListeners();
  }

  Future<void> setUnitSystem(String value) async {
    _unitSystem = value;
    await _prefs.setString(AppConstants.prefKeyUnitSystem, value);
    notifyListeners();
  }

  Future<void> updateUserProfile({String? name, String? photo}) async {
    if (name != null) {
      _userName = name;
      await _prefs.setString(AppConstants.prefKeyUserName, name);
    }
    if (photo != null) {
      _userPhoto = photo;
      await _prefs.setString(AppConstants.prefKeyUserPhoto, photo);
    }
    notifyListeners();
  }
}
