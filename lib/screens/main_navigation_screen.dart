import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/brand_logo.dart';
import 'dashboard_screen.dart';
import 'meal_list_screen.dart';
import 'analytics_screen.dart';
import 'recipe_search_screen.dart';
import 'profile_screen.dart';
import 'meal_form_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  /// Shows sync details and lets the user retry a failed sync.
  void _showSyncStatus(BuildContext context, DatabaseService dbService) {
    final String message;
    if (!dbService.isCloudAvailable) {
      message = 'Offline mode: data is saved on this device only.';
    } else if (dbService.pendingQueueCount > 0) {
      message = '${dbService.pendingQueueCount} change(s) waiting to sync.'
          '${dbService.lastError != null ? ' ${dbService.lastError}' : ''}';
    } else {
      message = 'All meals are synced with the cloud.';
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: dbService.isCloudAvailable
            ? SnackBarAction(label: 'Sync now', onPressed: () => dbService.syncData())
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);

    final List<Widget> screens = [
      DashboardScreen(
        onNavigateToDiary: () => setState(() => _currentIndex = 1),
        onNavigateToAnalytics: () => setState(() => _currentIndex = 2),
        onNavigateToSearch: () => setState(() => _currentIndex = 3),
      ),
      const MealListScreen(),
      const AnalyticsScreen(),
      const RecipeSearchScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const NutriTrackBrandLogo(
          size: LogoSize.small,
          showText: true,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ActionChip(
              tooltip: 'Sync status',
              onPressed: () => _showSyncStatus(context, dbService),
              avatar: Icon(
                dbService.syncStatus == SyncStatus.synced
                    ? Icons.cloud_done
                    : (dbService.syncStatus == SyncStatus.syncing ? Icons.cloud_sync : Icons.cloud_off),
                size: 15,
                color: dbService.syncStatus == SyncStatus.synced
                    ? AppColors.success
                    : (dbService.syncStatus == SyncStatus.syncing ? AppColors.primary : Colors.orange),
              ),
              label: Text(
                dbService.syncStatus == SyncStatus.synced
                    ? 'Synced'
                    : (dbService.syncStatus == SyncStatus.syncing ? 'Syncing...' : 'Local Storage'),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      floatingActionButton: _currentIndex != 1
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MealFormScreen()),
                );
              },
              tooltip: 'Log New Meal',
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Diary',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Food DB',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

