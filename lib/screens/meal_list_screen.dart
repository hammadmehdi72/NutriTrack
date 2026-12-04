// PURPOSE:  The meal diary.
// USES:     StreamBuilder, ListView.
// STRATEGY: Listen to the live meal list, then apply search, filters and sort.
// DOES:     Shows meals; lets you search, filter, sort, edit and delete.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal_item.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/sync_status_chip.dart';
import 'meal_form_screen.dart';

class MealListScreen extends StatefulWidget {
  const MealListScreen({super.key});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _showFavoritesOnly = false;
  String _selectedSort = 'newest';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // Wait a moment after typing before searching (debounce).
  /// Debounced search: waits until the user pauses typing before filtering.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: AppConstants.searchDebounceMs), () {
      if (mounted) setState(() => _searchQuery = value);
    });
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedCategory != 'All') count++;
    if (_showFavoritesOnly) count++;
    if (_selectedSort != 'newest') count++;
    return count;
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'All';
      _showFavoritesOnly = false;
      _selectedSort = 'newest';
      _debounce?.cancel();
      _searchController.clear();
      _searchQuery = '';
    });
  }

  // Apply search, category and favourite filters, then sort.
  List<MealItem> _filterAndSortMeals(List<MealItem> rawMeals) {
    var list = rawMeals.where((meal) {
      // 1. Text Search Filter
      if (_searchQuery.isNotEmpty) {
        final matchesName = meal.name.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesNotes = meal.notes.toLowerCase().contains(_searchQuery.toLowerCase());
        if (!matchesName && !matchesNotes) return false;
      }

      // 2. Category Filter
      if (_selectedCategory != 'All' && meal.category != _selectedCategory) {
        return false;
      }

      // 3. Favorites Filter
      if (_showFavoritesOnly && !meal.isFavorite) {
        return false;
      }

      return true;
    }).toList();

    // Sorting
    switch (_selectedSort) {
      case 'oldest':
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'cal_desc':
        list.sort((a, b) => b.calories.compareTo(a.calories));
        break;
      case 'cal_asc':
        list.sort((a, b) => a.calories.compareTo(b.calories));
        break;
      case 'alpha':
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'newest':
      default:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return list;
  }

  // Always ask before deleting.
  void _confirmDelete(BuildContext context, DatabaseService dbService, String mealId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Are you sure you want to delete this meal record?'),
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
                const SnackBar(content: Text('Meal deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Diary'),
        actions: const [SyncStatusChip()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
          // Search & Filter controls
          SearchFilterBar(
            searchController: _searchController,
            onSearchChanged: _onSearchChanged,
            onClearSearch: () => setState(() {
              _debounce?.cancel();
              _searchController.clear();
              _searchQuery = '';
            }),
            selectedCategory: _selectedCategory,
            onCategorySelected: (cat) => setState(() => _selectedCategory = cat),
            showFavoritesOnly: _showFavoritesOnly,
            onToggleFavorites: () => setState(() => _showFavoritesOnly = !_showFavoritesOnly),
            selectedSort: _selectedSort,
            onSortChanged: (sort) => setState(() => _selectedSort = sort),
            activeFilterCount: _activeFilterCount,
            onResetFilters: _resetFilters,
          ),

          // Real-time meal list: StreamBuilder listens to DatabaseService.mealsStream,
          // which emits on every local change and every Firestore snapshot.
          Expanded(
            child: StreamBuilder<List<MealItem>>(
              stream: dbService.mealsStream,
              initialData: dbService.meals,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Could not load meals: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final displayedMeals = _filterAndSortMeals(snapshot.data!);
                return Column(
                  children: [
                      // Count bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${displayedMeals.length} ${displayedMeals.length == 1 ? 'meal' : 'meals'} found',
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                            ),
                            if (dbService.syncStatus == SyncStatus.syncing)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                          ],
                        ),
                      ),

                      // Meals List
                      Expanded(
                        child: displayedMeals.isEmpty
                            ? _buildEmptyState(context)
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 80, top: 4),
                                itemCount: displayedMeals.length,
                                itemBuilder: (ctx, index) {
                                  final meal = displayedMeals[index];
                                  return MealCard(
                                    meal: meal,
                                    onEdit: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => MealFormScreen(existingMeal: meal)),
                                      );
                                    },
                                    onDelete: () => _confirmDelete(context, dbService, meal.id),
                                    onFavoriteToggle: () => dbService.toggleFavorite(meal.id),
                                  );
                                },
                              ),
                      ),
                  ],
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

  Widget _buildEmptyState(BuildContext context) {
    final hasFilters = _activeFilterCount > 0 || _searchQuery.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasFilters ? Icons.search_off_rounded : Icons.dining_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              hasFilters ? 'No Matching Meals' : 'Your Diary is Empty',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try adjusting your search terms or clearing your active filters.'
                  : 'Start tracking your nutrition by logging your breakfast, lunch, dinner, or snacks.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            if (hasFilters)
              OutlinedButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset All Filters'),
              )
            else
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MealFormScreen()),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Log First Meal'),
              ),
          ],
        ),
      ),
    );
  }
}
