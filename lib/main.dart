// PURPOSE:  The starting point of the app.
// USES:     Firebase, Provider.
// STRATEGY: Start Firebase and the services first, then share them with every screen.
// DOES:     Opens the app, sets light/dark theme and shows the splash screen.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/storage_service.dart';
import 'services/preference_service.dart';
import 'services/api_service.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Attempt Firebase initialization
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase not initialized: $e. Using local offline storage fallback.');
  }

  // Pre-initialize services
  final prefService = PreferenceService();
  await prefService.initialize();

  final authService = AuthService();
  await authService.initialize();

  final storageService = StorageService();
  await storageService.initialize();

  final dbService = DatabaseService();
  // Settings, water and body stats are also saved to Firestore (users/{uid}.settings).
  // Hooks are set BEFORE initialize() so the very first sync includes them.
  prefService.cloudPush = dbService.saveUserProfile;
  prefService.cloudPull = dbService.loadUserProfile;
  dbService.onSynced = prefService.syncFromCloud;
  await dbService.initialize(authService.currentUserId);

  // Cascading delete: removing a meal also removes its photo from Firebase Storage
  dbService.imageDeleter = storageService.deleteImage;

  // Wire auth changes to DB user scope
  authService.authStateChanges.listen((userId) {
    dbService.updateUserId(userId);
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<PreferenceService>.value(value: prefService),
        ChangeNotifierProvider<AuthService>.value(value: authService),
        ChangeNotifierProvider<StorageService>.value(value: storageService),
        ChangeNotifierProvider<DatabaseService>.value(value: dbService),
        ChangeNotifierProvider<ApiService>(create: (_) => ApiService()),
      ],
      child: const NutriTrackApp(),
    ),
  );
}

class NutriTrackApp extends StatelessWidget {
  const NutriTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final prefService = Provider.of<PreferenceService>(context);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: prefService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
