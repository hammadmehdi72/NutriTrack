import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/preference_service.dart';
import '../utils/constants.dart';
import '../widgets/nutrition_chart.dart';
import '../widgets/meal_card.dart';
import 'meal_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToDiary;
  final VoidCallback onNavigateToSearch;

  const DashboardScreen({
    super.key,
    required this.onNavigateToDiary,
    required this.onNavigateToSearch,
  });

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final prefService = Provider.of<PreferenceService>(context);
    final dbService = Provider.of<DatabaseService>(context);

    final userName = authService.currentUserName ?? prefService.userName;
    final calorieGoal = prefService.dailyCalorieGoal;
    final consumedCalories = dbService.todayTotalCalories;
    final remainingCalories = (calorieGoal - consumedCalories).clamp(0, 10000);
    final progress = (consumedCalories / (calorieGoal > 0 ? calorieGoal : 2000)).clamp(0.0, 1.0);

    final today = DateTime.now();
    final todayMeals = dbService.meals.where((m) =>
      m.createdAt.year == today.year &&
      m.createdAt.month == today.month &&
      m.createdAt.day == today.day
    ).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => dbService.syncData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $userName 👋',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('EEEE, MMM d').format(today),
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Sync Meals',
                      onPressed: () => dbService.syncData(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Calorie Target Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primaryDark,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Calorie Budget',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$calorieGoal kcal Goal',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildCalorieStat('Consumed', '$consumedCalories', 'kcal'),
                            Container(width: 1, height: 40, color: Colors.white24),
                            _buildCalorieStat('Remaining', '$remainingCalories', 'kcal'),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Actions
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const MealFormScreen()),
                          );
                        },
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text('Add Meal', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: AppColors.primary),
                        ),
                        onPressed: onNavigateToSearch,
                        icon: const Icon(Icons.search, color: AppColors.primary),
                        label: const Text('Search Food', style: TextStyle(color: AppColors.primary)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Advanced Feature 1: Charts
                MacronutrientPieChart(
                  protein: dbService.todayTotalProtein,
                  carbs: dbService.todayTotalCarbs,
                  fat: dbService.todayTotalFat,
                ),
                const SizedBox(height: 16),
                WeeklyCalorieBarChart(
                  weeklyCalories: dbService.getWeeklyCalories(),
                  targetCalories: calorieGoal,
                ),
                const SizedBox(height: 16),

                // Today Meals Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Today's Meals",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: onNavigateToDiary,
                      child: const Text('View All', style: TextStyle(color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (todayMeals.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.restaurant_outlined, size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              'No meals recorded for today yet.',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap + Add Meal to start tracking your daily intake.',
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...todayMeals.take(4).map((meal) => MealCard(
                    meal: meal,
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MealFormScreen(existingMeal: meal)),
                      );
                    },
                    onDelete: () => _confirmDelete(context, dbService, meal.id),
                    onFavoriteToggle: () => dbService.toggleFavorite(meal.id),
                  )),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalorieStat(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, DatabaseService dbService, String mealId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Are you sure you want to delete this meal record? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              dbService.deleteMeal(mealId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Meal deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
