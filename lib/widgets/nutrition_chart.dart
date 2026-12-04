// PURPOSE:  The two charts.
// USES:     fl_chart.
// STRATEGY: Take numbers in and draw them.
// DOES:     Macro donut and weekly calorie bars.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/constants.dart';

class MacronutrientPieChart extends StatelessWidget {
  final double protein;
  final double carbs;
  final double fat;

  const MacronutrientPieChart({
    super.key,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    final total = protein + carbs + fat;
    final bool isEmpty = total <= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily Macronutrients',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: isEmpty
                  ? const Center(
                      child: Text(
                        'No meals logged yet today',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              PieChart(
                                PieChartData(
                                  sectionsSpace: 3,
                                  centerSpaceRadius: 38,
                                  sections: [
                                    for (final (value, color) in [
                                      (protein, AppColors.proteinColor),
                                      (carbs, AppColors.carbsColor),
                                      (fat, AppColors.fatColor),
                                    ])
                                      if (value > 0) _section(value, total, color),
                                  ],
                                ),
                              ),
                              // Total grams in the middle of the donut
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${total.round()}g',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    'total',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLegendItem('Protein', '${protein.toStringAsFixed(1)}g', AppColors.proteinColor),
                              const SizedBox(height: 8),
                              _buildLegendItem('Carbs', '${carbs.toStringAsFixed(1)}g', AppColors.carbsColor),
                              const SizedBox(height: 8),
                              _buildLegendItem('Fat', '${fat.toStringAsFixed(1)}g', AppColors.fatColor),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  /// One donut slice. Labels are hidden on slices too thin to fit them, and on
  /// a single full ring (the centre total already says it all).
  PieChartSectionData _section(double value, double total, Color color) {
    final share = value / total;
    final showLabel = share >= 0.1 && share < 0.999;
    return PieChartSectionData(
      value: value,
      color: color,
      radius: 30,
      title: showLabel ? '${(share * 100).round()}%' : '',
      titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
    );
  }

}

class WeeklyCalorieBarChart extends StatelessWidget {
  final List<double> weeklyCalories;
  final int targetCalories;

  const WeeklyCalorieBarChart({
    super.key,
    required this.weeklyCalories,
    required this.targetCalories,
  });

  @override
  Widget build(BuildContext context) {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final maxCal = weeklyCalories.fold(targetCalories.toDouble(), (max, c) => c > max ? c : max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Weekly Calorie Intake',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Goal: $targetCalories kcal',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  maxY: (maxCal * 1.15).ceilToDouble(),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < days.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                days[idx],
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(weeklyCalories.length, (index) {
                    final value = weeklyCalories[index];
                    final isOver = value > targetCalories;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: value,
                          color: isOver ? AppColors.accent : AppColors.primary,
                          width: 16,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: maxCal * 1.15,
                            color: Colors.grey.withValues(alpha: 0.1),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
