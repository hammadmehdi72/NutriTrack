// PURPOSE:  Fixed values in one place.
// USES:     Plain Dart.
// STRATEGY: Avoid repeating text and numbers around the app.
// DOES:     App name, storage keys, API address and colours.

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
  static const String prefKeyGeminiApiKey = 'nutritrack_gemini_api_key';
  static const String prefKeyLocalAccounts = 'nutritrack_local_accounts_json';

  // Defaults
  static const String defaultDisplayName = 'Health Enthusiast';
  static const int searchDebounceMs = 350;
}

class AppColors {
  // Modern Blue & Indigo Primary Palette
  static const Color primary = Color(0xFF2563EB); // Modern Royal Blue
  static const Color primaryDark = Color(0xFF1D4ED8); // Deep Sapphire Blue
  static const Color primaryLight = Color(0xFFEFF6FF); // Soft Tint
  static const Color secondary = Color(0xFF0284C7); // Crisp Ocean Blue
  static const Color accent = Color(0xFFF59E0B); // Amber Accent
  static const Color success = Color(0xFF10B981); // Emerald Green for positive metrics
  static const Color waterBlue = Color(0xFF0EA5E9); // Hydration Blue

  // Macronutrients
  static const Color proteinColor = Color(0xFF2563EB);
  static const Color carbsColor = Color(0xFFD97706);
  static const Color fatColor = Color(0xFFE11D48);

  // Surfaces & Backgrounds (Light Mode)
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Colors.white;
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);

  // Surfaces & Backgrounds (Dark Mode)
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Navigation tokens
  static const Color navSelectedBgLight = Color(0xFFEFF6FF);
  static const Color navSelectedIconLight = Color(0xFF1D4ED8);
  static const Color navSelectedBgDark = Color(0xFF1E3A8A);
  static const Color navSelectedIconDark = Color(0xFF93C5FD);
}

