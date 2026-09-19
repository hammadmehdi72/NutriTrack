import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import 'dashboard_screen.dart';
import 'meal_list_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);

    final List<Widget> screens = [
      DashboardScreen(
        onNavigateToDiary: () => setState(() => _currentIndex = 1),
        onNavigateToSearch: () => setState(() => _currentIndex = 2),
      ),
      const MealListScreen(),
      const RecipeSearchScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.restaurant_menu, color: AppColors.primary),
            SizedBox(width: 8),
            Text(AppConstants.appName),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Chip(
              avatar: Icon(
                dbService.syncStatus == SyncStatus.synced
                    ? Icons.cloud_done
                    : (dbService.syncStatus == SyncStatus.syncing ? Icons.cloud_sync : Icons.cloud_off),
                size: 16,
                color: dbService.syncStatus == SyncStatus.synced
                    ? AppColors.primary
                    : (dbService.syncStatus == SyncStatus.syncing ? Colors.blue : Colors.orange),
              ),
              label: Text(
                dbService.syncStatus == SyncStatus.synced
                    ? 'Synced'
                    : (dbService.syncStatus == SyncStatus.syncing
                        ? 'Syncing...'
                        : 'Offline ()'),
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MealFormScreen()),
                );
              },
              tooltip: 'Log New Meal',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.primary),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book, color: AppColors.primary),
            label: 'Diary',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search, color: AppColors.primary),
            label: 'Food DB',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
