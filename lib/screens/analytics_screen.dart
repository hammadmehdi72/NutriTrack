import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../services/preference_service.dart';
import '../utils/constants.dart';
import '../widgets/nutrition_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedTimeframe = '7d';

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);
    final prefService = Provider.of<PreferenceService>(context);

    final calorieGoal = prefService.dailyCalorieGoal;
    final weeklyCals = dbService.getWeeklyCalories();
    final nonZeroDays = weeklyCals.where((c) => c > 0).toList();
    final avgCalories = nonZeroDays.isNotEmpty
        ? (nonZeroDays.reduce((a, b) => a + b) / nonZeroDays.length).round()
        : dbService.todayTotalCalories;

    final adherence = calorieGoal > 0 ? ((avgCalories / calorieGoal) * 100).round() : 100;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Page Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Analytics & Insights',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Track trends, macronutrients & daily pacing',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        segments: const [
                          ButtonSegment(value: 'today', label: Text('Today', style: TextStyle(fontSize: 12))),
                          ButtonSegment(value: '7d', label: Text('7 Days', style: TextStyle(fontSize: 12))),
                        ],
                        selected: {_selectedTimeframe},
                        onSelectionChanged: (val) {
                          setState(() => _selectedTimeframe = val.first);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 4 Top KPI Summary Cards in Responsive Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 640;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildKpiCard(
                            width: isWide ? (constraints.maxWidth - 36) / 4 : (constraints.maxWidth - 12) / 2,
                            title: 'Daily Avg Intake',
                            value: '$avgCalories kcal',
                            subtitle: 'Goal: $calorieGoal kcal',
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.accent,
                          ),
                          _buildKpiCard(
                            width: isWide ? (constraints.maxWidth - 36) / 4 : (constraints.maxWidth - 12) / 2,
                            title: 'Calorie Adherence',
                            value: '$adherence%',
                            subtitle: adherence <= 105 && adherence >= 85 ? 'On Target' : 'Pacing Adjustment',
                            icon: Icons.track_changes_rounded,
                            color: AppColors.primary,
                          ),
                          _buildKpiCard(
                            width: isWide ? (constraints.maxWidth - 36) / 4 : (constraints.maxWidth - 12) / 2,
                            title: 'Hydration Target',
                            value: '${prefService.waterGlasses} / ${prefService.waterTargetGlasses}',
                            subtitle: '${prefService.waterGlasses * 250} ml drank today',
                            icon: Icons.water_drop_rounded,
                            color: AppColors.waterBlue,
                          ),
                          _buildKpiCard(
                            width: isWide ? (constraints.maxWidth - 36) / 4 : (constraints.maxWidth - 12) / 2,
                            title: 'Weekly Logging',
                            value: '${nonZeroDays.length} / 7 Days',
                            subtitle: 'Active Streak',
                            icon: Icons.calendar_today_rounded,
                            color: AppColors.success,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Chart 1: Macronutrient Distribution
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Macronutrient Distribution',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Daily Balance',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          MacronutrientPieChart(
                            protein: dbService.todayTotalProtein,
                            carbs: dbService.todayTotalCarbs,
                            fat: dbService.todayTotalFat,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Chart 2: 7-Day Caloric Intake vs Target
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Weekly Calorie Pacing',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Baseline: $calorieGoal kcal',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          WeeklyCalorieBarChart(
                            weeklyCalories: weeklyCals,
                            targetCalories: calorieGoal,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nutrition Intelligence Recommendations Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'NutriTrack Smart Insights',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primaryDark),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildInsightBullet(
                          'Protein Target:',
                          dbService.todayTotalProtein >= 80
                              ? 'Excellent protein intake today! Supports muscle recovery and satiety.'
                              : 'Try adding eggs, Greek yogurt, or lean chicken to hit your optimal protein target.',
                        ),
                        const SizedBox(height: 6),
                        _buildInsightBullet(
                          'Hydration:',
                          prefService.waterGlasses >= prefService.waterTargetGlasses
                              ? 'Daily water goal achieved! Great job keeping your body well hydrated.'
                              : 'You are ${prefService.waterTargetGlasses - prefService.waterGlasses} glasses away from your optimal hydration goal today.',
                        ),
                        const SizedBox(height: 6),
                        _buildInsightBullet(
                          'Energy Balance:',
                          avgCalories > calorieGoal + 200
                              ? 'Slightly above maintenance target. Incorporate a brisk 20-minute walk.'
                              : 'Balanced energy intake consistent with your long-term wellness target.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required double width,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightBullet(String prefix, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppColors.textPrimaryLight,
                height: 1.35,
              ),
              children: [
                TextSpan(text: '$prefix ', style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
