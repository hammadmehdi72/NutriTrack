// PURPOSE:  The home screen.
// USES:     Provider, DatabaseService, PreferenceService.
// STRATEGY: Read today's meals and goals and show them as cards.
// DOES:     Shows calories, macros, water, a tip and meals by category.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/meal_item.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/preference_service.dart';
import '../utils/constants.dart';
import '../widgets/meal_card.dart';
import '../widgets/ai_food_scanner_dialog.dart';
import '../widgets/brand_logo.dart';
import '../widgets/sync_status_chip.dart';
import 'meal_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToDiary;
  final VoidCallback onNavigateToAnalytics;
  final VoidCallback onNavigateToSearch;

  const DashboardScreen({
    super.key,
    required this.onNavigateToDiary,
    required this.onNavigateToAnalytics,
    required this.onNavigateToSearch,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) return 'Good Evening'; // late night
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _generateInsight(int consumed, int goal, double protein, int water, int waterTarget) {
    if (water >= waterTarget) {
      return 'Great! You have reached your water goal today. 💧';
    }
    final proteinTarget = (goal * 0.25 / 4).round(); // ~25% of calories from protein
    if (consumed > 600 && protein < (proteinTarget * 0.45)) {
      return 'You have consumed less protein than your daily target. Try adding eggs, chicken, or Greek yogurt! 💪';
    }
    final remaining = goal - consumed;
    if (remaining > 0 && remaining <= 400) {
      return 'Awesome pacing! You have $remaining kcal remaining for a light and healthy snack. 🔥';
    }
    if (remaining < 0) {
      return 'You have reached your daily calorie target. Focus on drinking plenty of water and resting well tonight. ✨';
    }
    return "Stay consistent! Track all your meals and don't forget to stay hydrated today. 🥑";
  }

  void _openAiScanner(BuildContext context) async {
    final result = await showDialog<AiFoodResult>(
      context: context,
      builder: (ctx) => const AiFoodScannerDialog(),
    );
    if (result != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MealFormScreen(
            existingMeal: MealItem(
              id: '',
              userId: '',
              name: result.foodName,
              calories: result.calories,
              protein: result.protein,
              carbs: result.carbs,
              fat: result.fat,
              category: result.category,
              createdAt: DateTime.now(),
              imageUrl: result.imageUrl,
              localImagePath: result.imagePath,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final prefService = Provider.of<PreferenceService>(context);
    final dbService = Provider.of<DatabaseService>(context);

    final userName = authService.currentUserName;
    final calorieGoal = prefService.dailyCalorieGoal;
    final consumedCalories = dbService.todayTotalCalories;
    final remainingCalories = (calorieGoal - consumedCalories).clamp(0, 10000);
    final progress = (consumedCalories / (calorieGoal > 0 ? calorieGoal : 2000)).clamp(0.0, 1.0);

    final targetProtein = (prefService.userWeightKg * 1.6).round().clamp(60, 220);
    final targetCarbs = (calorieGoal * 0.45 / 4).round().clamp(100, 450);
    final targetFat = (calorieGoal * 0.25 / 9).round().clamp(35, 120);

    final today = DateTime.now();
    final todayMeals = dbService.meals.where((m) =>
      m.createdAt.year == today.year &&
      m.createdAt.month == today.month &&
      m.createdAt.day == today.day
    ).toList();

    // Greet by first name, capitalised ("hammad ali" -> "Hammad")
    final firstWord = userName.trim().split(RegExp(r'\s+')).first;
    final firstName = firstWord.isEmpty
        ? userName
        : firstWord[0].toUpperCase() + firstWord.substring(1);

    return Scaffold(
      appBar: AppBar(
        title: const NutriTrackBrandLogo(size: LogoSize.small, showText: true),
        actions: const [SyncStatusChip()],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          // Pull down to sync with the cloud
          onRefresh: () => dbService.syncData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                // Header greeting: date caption above a first-name greeting
                Text(
                  DateFormat('EEEE, MMM d').format(today).toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_getGreeting()}, $firstName 👋',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),

                // Calorie Target Card
                Card(
                  elevation: 2,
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
                              'Today\'s Calorie Budget',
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

                // Today's Nutrition Overview Card (Calories, Protein, Carbs, Fats, Water)
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Today\'s Nutrition Progress',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMacroProgressTile(
                                label: 'Protein',
                                emoji: '💪',
                                current: dbService.todayTotalProtein.toStringAsFixed(0),
                                target: '$targetProtein g',
                                color: AppColors.proteinColor,
                                progress: (dbService.todayTotalProtein / targetProtein).clamp(0.0, 1.0),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMacroProgressTile(
                                label: 'Carbs',
                                emoji: '🍞',
                                current: dbService.todayTotalCarbs.toStringAsFixed(0),
                                target: '$targetCarbs g',
                                color: AppColors.carbsColor,
                                progress: (dbService.todayTotalCarbs / targetCarbs).clamp(0.0, 1.0),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMacroProgressTile(
                                label: 'Fats',
                                emoji: '🥑',
                                current: dbService.todayTotalFat.toStringAsFixed(0),
                                target: '$targetFat g',
                                color: AppColors.fatColor,
                                progress: (dbService.todayTotalFat / targetFat).clamp(0.0, 1.0),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),

                        // Interactive Water Tracker Row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('💧', style: TextStyle(fontSize: 24)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Daily Water Intake',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  Text(
                                    '${prefService.waterGlasses} / ${prefService.waterTargetGlasses} glasses (${prefService.waterGlasses * 250} ml)',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: (prefService.waterGlasses / prefService.waterTargetGlasses).clamp(0.0, 1.0),
                                      minHeight: 6,
                                      backgroundColor: Colors.blue.withValues(alpha: 0.15),
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton.filledTonal(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: () => prefService.decrementWater(),
                            ),
                            IconButton.filled(
                              visualDensity: VisualDensity.compact,
                              style: IconButton.styleFrom(backgroundColor: Colors.blue),
                              icon: const Icon(Icons.add, size: 18, color: Colors.white),
                              onPressed: () => prefService.incrementWater(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Today's Insight Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Today\'s Nutrition Insight',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryDark),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _generateInsight(
                                consumedCalories,
                                calorieGoal,
                                dbService.todayTotalProtein,
                                prefService.waterGlasses,
                                prefService.waterTargetGlasses,
                              ),
                              style: const TextStyle(fontSize: 13, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3 Quick Actions: Add Meal, AI Scan, Search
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
                        icon: const Icon(Icons.add, color: Colors.white, size: 18),
                        label: const Text('Add Meal', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: AppColors.secondary,
                        ),
                        onPressed: () => _openAiScanner(context),
                        icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                        label: const Text('AI Scan', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: AppColors.primary),
                        ),
                        onPressed: onNavigateToSearch,
                        icon: const Icon(Icons.search, color: AppColors.primary, size: 18),
                        label: const Text('Search', style: TextStyle(color: AppColors.primary)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Today's Meals by Category Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Today\'s Meals by Category',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: onNavigateToDiary,
                      child: const Text('View Diary', style: TextStyle(color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 4 Category Summary Cards (Breakfast, Lunch, Dinner, Snack)
                _buildMealCategoryCard(
                  context: context,
                  category: 'Breakfast',
                  emoji: '🍳',
                  meals: todayMeals.where((m) => m.category == 'Breakfast').toList(),
                ),
                const SizedBox(height: 8),
                _buildMealCategoryCard(
                  context: context,
                  category: 'Lunch',
                  emoji: '🍗',
                  meals: todayMeals.where((m) => m.category == 'Lunch').toList(),
                ),
                const SizedBox(height: 8),
                _buildMealCategoryCard(
                  context: context,
                  category: 'Dinner',
                  emoji: '🍚',
                  meals: todayMeals.where((m) => m.category == 'Dinner').toList(),
                ),
                const SizedBox(height: 8),
                _buildMealCategoryCard(
                  context: context,
                  category: 'Snack',
                  emoji: '🍎',
                  meals: todayMeals.where((m) => m.category == 'Snack').toList(),
                ),
                const SizedBox(height: 24),

                // Analytics & Insights Quick Overview Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.insights_rounded, color: AppColors.primary, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Analytics & Insights',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: onNavigateToAnalytics,
                              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                              label: const Text('Full View'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Track your 7-day caloric balance, weekly macronutrient split, and personalized nutrition recommendations.',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.3),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Today vs Goal', style: TextStyle(fontSize: 11, color: AppColors.primaryDark, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text('$consumedCalories / $calorieGoal kcal', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.waterBlue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Hydration Status', style: TextStyle(fontSize: 11, color: AppColors.waterBlue, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text('${prefService.waterGlasses} of ${prefService.waterTargetGlasses} glasses', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.waterBlue)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            icon: const Icon(Icons.bar_chart_rounded, size: 18),
                            label: const Text('Open Detailed Analytics & Charts', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: onNavigateToAnalytics,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Recent Logged Meals List
                if (todayMeals.isNotEmpty) ...[
                  const Text(
                    'Recent Entries',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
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
                ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildMacroProgressTile({
    required String label,
    required String emoji,
    required String current,
    required String target,
    required Color color,
    required double progress,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$current g',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            'of $target',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealCategoryCard({
    required BuildContext context,
    required String category,
    required String emoji,
    required List<MealItem> meals,
  }) {
    final totalCals = meals.fold<int>(0, (sum, m) => sum + m.calories);
    final foodNames = meals.map((m) => m.name).join(', ');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '$totalCals kcal',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: totalCals > 0 ? AppColors.primaryDark : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meals.isEmpty
                        ? 'No meals logged yet'
                        : foodNames,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: meals.isEmpty ? Colors.grey : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
              tooltip: 'Log $category',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MealFormScreen(initialCategory: category),
                  ),
                );
              },
            ),
          ],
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
