import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'NutriTrack';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Smart Meal & Nutrition Tracker';
  static const String studentName = 'Hammad Mehdi';
  static const String instructorName = 'Ma\'am Umber Nisar';
  static const String courseName = 'Mobile App Development';
  static const String appLogoPath = 'assets/images/logo.png';

  // Open Food Facts REST API
  static const String foodApiBaseUrl = 'https://world.openfoodfacts.org/cgi/search.pl';
  static const Duration apiTimeout = Duration(seconds: 10);

  // Meal Categories
  static const List<String> mealCategories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  // Default targets
  static const int defaultDailyCalories = 2000;
  static const double defaultDailyProtein = 120.0;
  static const double defaultDailyCarbs = 200.0;
  static const double defaultDailyFat = 65.0;

  // SharedPreferences Keys
  static const String prefKeyThemeMode = 'nutritrack_theme_mode';
  static const String prefKeyCalorieGoal = 'nutritrack_calorie_goal';
  static const String prefKeyNotifications = 'nutritrack_notifications_enabled';
  static const String prefKeyUnitSystem = 'nutritrack_unit_system';
  static const String prefKeyRememberMe = 'nutritrack_remember_me';
  static const String prefKeySavedEmail = 'nutritrack_saved_email';
  static const String prefKeyLocalMeals = 'nutritrack_local_meals_json';
  static const String prefKeyOfflineQueue = 'nutritrack_offline_queue_json';
  static const String prefKeyUserName = 'nutritrack_user_name';
  static const String prefKeyUserPhoto = 'nutritrack_user_photo';
  static const String prefKeyCurrentUserId = 'nutritrack_current_user_id';
  static const String prefKeyCurrentUserEmail = 'nutritrack_current_user_email';
  static const String prefKeyWaterGlasses = 'nutritrack_water_glasses';
  static const String prefKeyWaterDate = 'nutritrack_water_date';
  static const String prefKeyWaterTarget = 'nutritrack_water_target';
  static const String prefKeyUserAge = 'nutritrack_user_age';
  static const String prefKeyUserHeight = 'nutritrack_user_height';
  static const String prefKeyUserWeight = 'nutritrack_user_weight';
  static const String prefKeyUserActivity = 'nutritrack_user_activity';
  static const String prefKeyUserGoal = 'nutritrack_user_goal';
}

class AppColors {
  static const Color primary = Color(0xFF10B981);
  static const Color primaryDark = Color(0xFF059669);
  static const Color secondary = Color(0xFF06B6D4);
  static const Color accent = Color(0xFFF59E0B);

  static const Color proteinColor = Color(0xFF3B82F6);
  static const Color carbsColor = Color(0xFFF59E0B);
  static const Color fatColor = Color(0xFFEF4444);

  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Colors.white;
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);

  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
}
