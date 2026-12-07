// PURPOSE:  Remembers the user's settings.
// USES:     shared_preferences.
// STRATEGY: Load once at start; every change is saved and screens update immediately.
// DOES:     Dark mode, calorie goal, reminders, water count and body stats.
// CLOUD:    Everything except the Gemini key is also saved to Firestore (users/{uid}.settings).
//           Local save is instant; the cloud push is retried until it succeeds (dirty flag).
//           Newest change wins (settingsUpdatedAt).

import 'dart:async';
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
  String _userName = AppConstants.defaultDisplayName;
  String? _userPhoto;

  // Water Tracking
  int _waterGlasses = 0;
  int _waterTargetGlasses = 8;
  String _waterDate = '';

  // Body & Health Stats
  int _userAge = 22;
  double _userHeightCm = 175.0;
  double _userWeightKg = 70.0;
  String _userActivityLevel = 'Moderate'; // Sedentary, Light, Moderate, Active
  String _userNutritionGoal = 'Maintain'; // Lose Weight, Maintain, Gain Muscle
  String _geminiApiKey = '';

  // ---- Cloud sync (set from main.dart) ----
  static const _kUpdatedAt = 'nutritrack_settings_updated_at';
  static const _kDirty = 'nutritrack_settings_dirty';
  Future<bool> Function(Map<String, dynamic> data)? cloudPush;
  Future<Map<String, dynamic>?> Function()? cloudPull;
  int _updatedAt = 0; // ms since epoch of the last local change
  bool _dirty = false; // true = local change not yet confirmed in the cloud
  bool _pushing = false;

  bool get isDarkMode => _isDarkMode;
  int get dailyCalorieGoal => _dailyCalorieGoal;
  bool get notificationsEnabled => _notificationsEnabled;
  String get unitSystem => _unitSystem;
  String get userName => _userName;
  String? get userPhoto => _userPhoto;
  String get geminiApiKey => _geminiApiKey;
  bool get hasGeminiApiKey => _geminiApiKey.trim().isNotEmpty;

  int get waterGlasses => _waterGlasses;
  int get waterTargetGlasses => _waterTargetGlasses;
  int get userAge => _userAge;
  double get userHeightCm => _userHeightCm;
  double get userWeightKg => _userWeightKg;
  String get userActivityLevel => _userActivityLevel;
  String get userNutritionGoal => _userNutritionGoal;

  // Load all saved settings when the app starts.
  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();

    _isDarkMode = _prefs.getBool(AppConstants.prefKeyThemeMode) ?? false;
    _dailyCalorieGoal = _prefs.getInt(AppConstants.prefKeyCalorieGoal) ?? AppConstants.defaultDailyCalories;
    _notificationsEnabled = _prefs.getBool(AppConstants.prefKeyNotifications) ?? true;
    _unitSystem = _prefs.getString(AppConstants.prefKeyUnitSystem) ?? 'metric';
    _userName = _prefs.getString(AppConstants.prefKeyUserName) ?? AppConstants.defaultDisplayName;
    _userPhoto = _prefs.getString(AppConstants.prefKeyUserPhoto);

    // Water tracking
    final todayStr = _formatToday();
    _waterDate = _prefs.getString(AppConstants.prefKeyWaterDate) ?? todayStr;
    _waterTargetGlasses = _prefs.getInt(AppConstants.prefKeyWaterTarget) ?? 8;
    if (_waterDate == todayStr) {
      _waterGlasses = _prefs.getInt(AppConstants.prefKeyWaterGlasses) ?? 5;
    } else {
      _waterGlasses = 0;
      _waterDate = todayStr;
      await _prefs.setString(AppConstants.prefKeyWaterDate, todayStr);
      await _prefs.setInt(AppConstants.prefKeyWaterGlasses, 0);
    }

    // Body Stats
    _userAge = _prefs.getInt(AppConstants.prefKeyUserAge) ?? 22;
    _userHeightCm = _prefs.getDouble(AppConstants.prefKeyUserHeight) ?? 175.0;
    _userWeightKg = _prefs.getDouble(AppConstants.prefKeyUserWeight) ?? 70.0;
    _userActivityLevel = _prefs.getString(AppConstants.prefKeyUserActivity) ?? 'Moderate';
    _userNutritionGoal = _prefs.getString(AppConstants.prefKeyUserGoal) ?? 'Maintain';
    _geminiApiKey = _prefs.getString(AppConstants.prefKeyGeminiApiKey) ?? '';
    _updatedAt = _prefs.getInt(_kUpdatedAt) ?? 0;
    _dirty = _prefs.getBool(_kDirty) ?? false;

    _initialized = true;
    notifyListeners();
  }

  Future<void> setGeminiApiKey(String key) async {
    _geminiApiKey = key.trim();
    await _prefs.setString(AppConstants.prefKeyGeminiApiKey, _geminiApiKey);
    notifyListeners();
  }

  String _formatToday() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _prefs.setBool(AppConstants.prefKeyThemeMode, value);
    _markChanged();
    notifyListeners();
  }

  Future<void> setDailyCalorieGoal(int goal) async {
    _dailyCalorieGoal = goal;
    await _prefs.setInt(AppConstants.prefKeyCalorieGoal, goal);
    _markChanged();
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _prefs.setBool(AppConstants.prefKeyNotifications, value);
    _markChanged();
    notifyListeners();
  }

  Future<void> setUnitSystem(String value) async {
    _unitSystem = value;
    await _prefs.setString(AppConstants.prefKeyUnitSystem, value);
    _markChanged();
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
    _markChanged();
    notifyListeners();
  }

  // Water Tracking Methods
  Future<void> incrementWater() async {
    _waterGlasses++;
    final todayStr = _formatToday();
    await _prefs.setString(AppConstants.prefKeyWaterDate, todayStr);
    await _prefs.setInt(AppConstants.prefKeyWaterGlasses, _waterGlasses);
    _markChanged();
    notifyListeners();
  }

  Future<void> decrementWater() async {
    if (_waterGlasses > 0) {
      _waterGlasses--;
      final todayStr = _formatToday();
      await _prefs.setString(AppConstants.prefKeyWaterDate, todayStr);
      await _prefs.setInt(AppConstants.prefKeyWaterGlasses, _waterGlasses);
      _markChanged();
      notifyListeners();
    }
  }

  Future<void> setWaterTarget(int target) async {
    if (target > 0) {
      _waterTargetGlasses = target;
      await _prefs.setInt(AppConstants.prefKeyWaterTarget, target);
      _markChanged();
    notifyListeners();
    }
  }

  // Body & Nutrition Stats
  Future<void> updateBodyStats({
    int? age,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    String? nutritionGoal,
  }) async {
    if (age != null) {
      _userAge = age;
      await _prefs.setInt(AppConstants.prefKeyUserAge, age);
    }
    if (heightCm != null) {
      _userHeightCm = heightCm;
      await _prefs.setDouble(AppConstants.prefKeyUserHeight, heightCm);
    }
    if (weightKg != null) {
      _userWeightKg = weightKg;
      await _prefs.setDouble(AppConstants.prefKeyUserWeight, weightKg);
    }
    if (activityLevel != null) {
      _userActivityLevel = activityLevel;
      await _prefs.setString(AppConstants.prefKeyUserActivity, activityLevel);
    }
    if (nutritionGoal != null) {
      _userNutritionGoal = nutritionGoal;
      await _prefs.setString(AppConstants.prefKeyUserGoal, nutritionGoal);
    }

    // Recalculate and update daily calorie target
    final recommended = calculateRecommendedCalories();
    await setDailyCalorieGoal(recommended);

    // Recommended water (glasses) ~ weight in kg * 35 ml / 250 ml
    final recommendedWater = ((_userWeightKg * 35) / 250).round().clamp(6, 16);
    await setWaterTarget(recommendedWater);

    _markChanged();
    notifyListeners();
  }

  // ---------------- Cloud sync ----------------

  /// Everything that is saved to the cloud. The Gemini API key is a private
  /// secret, so it is deliberately NOT included.
  Map<String, dynamic> _settingsMap() => {
        'settings': {
          'isDarkMode': _isDarkMode,
          'dailyCalorieGoal': _dailyCalorieGoal,
          'notificationsEnabled': _notificationsEnabled,
          'unitSystem': _unitSystem,
          'waterGlasses': _waterGlasses,
          'waterTargetGlasses': _waterTargetGlasses,
          'waterDate': _waterDate,
          'age': _userAge,
          'heightCm': _userHeightCm,
          'weightKg': _userWeightKg,
          'activityLevel': _userActivityLevel,
          'nutritionGoal': _userNutritionGoal,
          'updatedAtMs': _updatedAt,
        },
      };

  // A setting changed: remember when, then try to save it to the cloud.
  void _markChanged() {
    _updatedAt = DateTime.now().millisecondsSinceEpoch;
    _dirty = true;
    _prefs.setInt(_kUpdatedAt, _updatedAt);
    _prefs.setBool(_kDirty, true);
    notifyListeners();
    unawaited(_push());
  }

  Future<void> _push() async {
    final push = cloudPush;
    if (push == null || _pushing || !_dirty) return;
    _pushing = true;
    try {
      final stamp = _updatedAt;
      final ok = await push(_settingsMap());
      debugPrint('Settings cloud push: ${ok ? 'saved' : 'queued (offline)'}');
      // Only clear the flag if nothing changed while we were uploading.
      if (ok && stamp == _updatedAt) {
        _dirty = false;
        await _prefs.setBool(_kDirty, false);
      } else if (ok) {
        _pushing = false;
        await _push(); // changed during upload: send the newer values
      }
    } finally {
      _pushing = false;
    }
  }

  /// Called after login / reconnect. Unsent local changes win and are pushed;
  /// otherwise a newer cloud copy replaces the local one (e.g. new phone).
  Future<void> syncFromCloud() async {
    final pull = cloudPull;
    if (pull == null || !_initialized) return;
    if (_dirty) {
      await _push();
      return;
    }
    final doc = await pull();
    debugPrint('Settings cloud pull: ${doc?['settings'] != null ? 'found' : 'none'}');
    final remote = doc?['settings'];
    if (remote is! Map) {
      // Nothing in the cloud yet: upload what we have.
      _dirty = true;
      await _push();
      return;
    }
    final remoteAt = (remote['updatedAtMs'] as num?)?.toInt() ?? 0;
    if (remoteAt <= _updatedAt) {
      if (remoteAt < _updatedAt) {
        _dirty = true;
        await _push();
      }
      return;
    }
    await _applyRemote(Map<String, dynamic>.from(remote), remoteAt);
  }

  Future<void> _applyRemote(Map<String, dynamic> r, int remoteAt) async {
    _isDarkMode = r['isDarkMode'] as bool? ?? _isDarkMode;
    _dailyCalorieGoal = (r['dailyCalorieGoal'] as num?)?.toInt() ?? _dailyCalorieGoal;
    _notificationsEnabled = r['notificationsEnabled'] as bool? ?? _notificationsEnabled;
    _unitSystem = r['unitSystem'] as String? ?? _unitSystem;
    _waterTargetGlasses = (r['waterTargetGlasses'] as num?)?.toInt() ?? _waterTargetGlasses;
    _userAge = (r['age'] as num?)?.toInt() ?? _userAge;
    _userHeightCm = (r['heightCm'] as num?)?.toDouble() ?? _userHeightCm;
    _userWeightKg = (r['weightKg'] as num?)?.toDouble() ?? _userWeightKg;
    _userActivityLevel = r['activityLevel'] as String? ?? _userActivityLevel;
    _userNutritionGoal = r['nutritionGoal'] as String? ?? _userNutritionGoal;
    // Water only counts for today: ignore yesterday's number.
    if (r['waterDate'] == _formatToday()) {
      _waterGlasses = (r['waterGlasses'] as num?)?.toInt() ?? _waterGlasses;
      _waterDate = _formatToday();
    }
    _updatedAt = remoteAt;
    await _prefs.setBool(AppConstants.prefKeyThemeMode, _isDarkMode);
    await _prefs.setInt(AppConstants.prefKeyCalorieGoal, _dailyCalorieGoal);
    await _prefs.setBool(AppConstants.prefKeyNotifications, _notificationsEnabled);
    await _prefs.setString(AppConstants.prefKeyUnitSystem, _unitSystem);
    await _prefs.setInt(AppConstants.prefKeyWaterTarget, _waterTargetGlasses);
    await _prefs.setInt(AppConstants.prefKeyWaterGlasses, _waterGlasses);
    await _prefs.setString(AppConstants.prefKeyWaterDate, _waterDate);
    await _prefs.setInt(AppConstants.prefKeyUserAge, _userAge);
    await _prefs.setDouble(AppConstants.prefKeyUserHeight, _userHeightCm);
    await _prefs.setDouble(AppConstants.prefKeyUserWeight, _userWeightKg);
    await _prefs.setString(AppConstants.prefKeyUserActivity, _userActivityLevel);
    await _prefs.setString(AppConstants.prefKeyUserGoal, _userNutritionGoal);
    await _prefs.setInt(_kUpdatedAt, _updatedAt);
    notifyListeners();
  }

  // Daily calories from age, height, weight and activity (Mifflin-St Jeor).
  int calculateRecommendedCalories() {
    // Mifflin-St Jeor BMR Equation
    final bmr = (10 * _userWeightKg) + (6.25 * _userHeightCm) - (5 * _userAge) + 5;
    double factor = 1.375;
    switch (_userActivityLevel) {
      case 'Sedentary':
        factor = 1.2;
        break;
      case 'Light':
        factor = 1.375;
        break;
      case 'Moderate':
        factor = 1.55;
        break;
      case 'Active':
        factor = 1.725;
        break;
    }
    double tdee = bmr * factor;
    switch (_userNutritionGoal) {
      case 'Lose Weight':
        tdee -= 400;
        break;
      case 'Gain Muscle':
        tdee += 400;
        break;
      case 'Maintain':
      default:
        break;
    }
    return tdee.round().clamp(1200, 4500);
  }
}
