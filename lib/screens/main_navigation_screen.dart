// PURPOSE:  The frame around the main tabs.
// USES:     NavigationBar, IndexedStack.
// STRATEGY: Keep all tabs alive so they remember their state when you switch.
// DOES:     Switches between Dashboard, Diary, Analytics, Food DB and Profile.

import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'dashboard_screen.dart';
import 'meal_list_screen.dart';
import 'analytics_screen.dart';
import 'recipe_search_screen.dart';
import 'profile_screen.dart';
import 'meal_form_screen.dart';

/// Bottom-navigation shell. Each tab owns its own AppBar (with the sync
/// status chip), so there is a single compact header per screen.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  static const int _diaryTab = 1;

  @override
  Widget build(BuildContext context) {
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
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      // Only the Diary list gets a floating "Log Meal" button; the Dashboard
      // already has an Add Meal action, and on other tabs it covered content.
      floatingActionButton: _currentIndex == _diaryTab
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 3,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MealFormScreen()),
                );
              },
              tooltip: 'Log New Meal',
              icon: const Icon(Icons.add_rounded),
              label: const Text('Log Meal', style: TextStyle(fontWeight: FontWeight.w600)),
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
