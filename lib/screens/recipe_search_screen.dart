// PURPOSE:  Search the food database.
// USES:     ApiService.
// STRATEGY: Show loading, results or an error depending on the service state.
// DOES:     Searches foods and adds one to the diary.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/meal_item.dart';
import '../models/nutrition_info.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/sync_status_chip.dart';

class RecipeSearchScreen extends StatefulWidget {
  const RecipeSearchScreen({super.key});

  @override
  State<RecipeSearchScreen> createState() => _RecipeSearchScreenState();
}

class _RecipeSearchScreenState extends State<RecipeSearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      Provider.of<ApiService>(context, listen: false).searchFoods(query);
    }
  }

  void _showAddDialog(BuildContext context, NutritionInfo item) {
    int servingGrams = 100;
    String selectedCategory = 'Snack';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final calculatedCalories = ((item.calories100g * servingGrams) / 100).round();
          final calculatedProtein = ((item.protein100g * servingGrams) / 100);
          final calculatedCarbs = ((item.carbs100g * servingGrams) / 100);
          final calculatedFat = ((item.fat100g * servingGrams) / 100);

          return AlertDialog(
            title: Text('Log ${item.productName}', style: const TextStyle(fontSize: 16)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Brand: ${item.brands}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 12),
                const Text('Meal Category:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  items: AppConstants.mealCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v ?? 'Snack'),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.all(10)),
                ),
                const SizedBox(height: 12),
                const Text('Serving Size (grams):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextFormField(
                  initialValue: '$servingGrams',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(isDense: true, suffixText: 'g', contentPadding: EdgeInsets.all(10)),
                  onChanged: (val) {
                    final parsed = int.tryParse(val);
                    if (parsed != null && parsed > 0) {
                      setDialogState(() => servingGrams = parsed);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Calculated Energy:', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        '$calculatedCalories kcal',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final authService = Provider.of<AuthService>(context, listen: false);
                  final dbService = Provider.of<DatabaseService>(context, listen: false);

                  final newMeal = MealItem(
                    id: const Uuid().v4(),
                    userId: authService.currentUserId ?? 'guest',
                    name: item.productName,
                    calories: calculatedCalories,
                    protein: calculatedProtein,
                    carbs: calculatedCarbs,
                    fat: calculatedFat,
                    category: selectedCategory,
                    imageUrl: item.imageUrl,
                    notes: 'Added from Open Food Facts database (${item.brands})',
                    createdAt: DateTime.now(),
                  );

                  dbService.addMeal(newMeal);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added "${item.productName}" to your diary!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                child: const Text('Add to Diary'),
              ),
            ],
          );
 },
 ),
 );
 }

 @override
 Widget build(BuildContext context) {
 final apiService = Provider.of<ApiService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Database'),
        actions: const [SyncStatusChip()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
 Padding(
 padding: const EdgeInsets.all(16.0),
 child: Row(
 children: [
 Expanded(
 child: TextField(
 controller: _searchController,
 textInputAction: TextInputAction.search,
 onSubmitted: (_) => _performSearch(),
 decoration: InputDecoration(
 hintText: 'Search foods, e.g. oatmeal',
 prefixIcon: const Icon(Icons.search),
 suffixIcon: _searchController.text.isNotEmpty
 ? IconButton(
 icon: const Icon(Icons.clear),
 onPressed: () {
 _searchController.clear();
 apiService.clearResults();
 },
 )
 : null,
 ),
 ),
 ),
 const SizedBox(width: 8),
 ElevatedButton(
 style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
 onPressed: _performSearch,
 child: const Text('Search'),
 ),
 ],
 ),
 ),
 if (apiService.errorMessage != null)
 Container(
 margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
 padding: const EdgeInsets.all(12),
 decoration: BoxDecoration(
 color: Colors.amber.shade100,
 borderRadius: BorderRadius.circular(10),
 border: Border.all(color: Colors.amber.shade400),
 ),
 child: Row(
 children: [
 const Icon(Icons.wifi_off_outlined, color: Colors.orange),
 const SizedBox(width: 10),
 Expanded(
 child: Text(
 apiService.errorMessage!,
 style: const TextStyle(fontSize: 12, color: Colors.black87),
 ),
 ),
 TextButton(
 onPressed: _performSearch,
 child: const Text('Retry'),
 ),
 ],
 ),
 ),
 Expanded(
 child: apiService.isLoading
 ? const Center(
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 CircularProgressIndicator(),
 SizedBox(height: 16),
 Text('Querying Open Food Facts API...'),
 ],
 ),
 )
 : apiService.searchResults.isEmpty
 ? Center(
 child: SingleChildScrollView(
 padding: const EdgeInsets.all(32.0),
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 Icon(Icons.manage_search_rounded, size: 64, color: Colors.grey.shade400),
 const SizedBox(height: 16),
 const Text(
 'Search Global Food Database',
 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
 ),
 const SizedBox(height: 8),
 Text(
 'Connects via REST API to search over 100,000+ foods, ingredients, and verified nutrition facts.',
 textAlign: TextAlign.center,
 style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
 ),
 ],
 ),
 ),
 )
 : ListView.builder(
 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
 itemCount: apiService.searchResults.length,
 itemBuilder: (ctx, index) {
 final item = apiService.searchResults[index];
 return Card(
 margin: const EdgeInsets.only(bottom: 12),
 child: Padding(
 padding: const EdgeInsets.all(12.0),
 child: Row(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 ClipRRect(
 borderRadius: BorderRadius.circular(10),
 child: SizedBox(
 width: 64,
 height: 64,
 child: item.imageUrl != null
 ? Image.network(
 item.imageUrl!,
 fit: BoxFit.cover,
 cacheWidth: 192,
 // Placeholder while the thumbnail downloads
 loadingBuilder: (c, child, progress) => progress == null
 ? child
 : Container(
 color: Colors.grey.shade200,
 alignment: Alignment.center,
 child: const SizedBox(
 width: 18,
 height: 18,
 child: CircularProgressIndicator(strokeWidth: 2),
 ),
 ),
 errorBuilder: (c, e, s) => Container(
 color: Colors.grey.shade200,
 child: const Icon(Icons.fastfood, color: Colors.grey),
 ),
 )
 : Container(
 color: Colors.grey.shade200,
 child: const Icon(Icons.fastfood, color: Colors.grey),
 ),
 ),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text(
 item.productName,
 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 ),
 Text(
 item.brands,
 style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
 ),
 const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${item.calories100g} kcal / 100g',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'P:${item.protein100g.toStringAsFixed(1)}g C:${item.carbs100g.toStringAsFixed(1)}g',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
 ],
 ),
 ),
 IconButton.filledTonal(
 icon: const Icon(Icons.add, size: 20),
 tooltip: 'Log this food',
 onPressed: () => _showAddDialog(context, item),
 ),
 ],
 ),
 ),
              );
            },
          ),
        ),
      ],
    ),
  ),
),
);
}
}
