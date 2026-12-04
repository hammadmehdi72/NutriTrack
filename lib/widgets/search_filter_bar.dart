// PURPOSE:  Search box, filter chips and sort button.
// USES:     Flutter widgets.
// STRATEGY: It only reports what the user chose; the diary screen does the filtering.
// DOES:     Search, category, favourites, sort and reset.

import 'package:flutter/material.dart';
import '../utils/constants.dart';

class SearchFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final bool showFavoritesOnly;
  final VoidCallback onToggleFavorites;
  final String selectedSort;
  final ValueChanged<String> onSortChanged;
  final int activeFilterCount;
  final VoidCallback onResetFilters;

  const SearchFilterBar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.showFavoritesOnly,
    required this.onToggleFavorites,
    required this.selectedSort,
    required this.onSortChanged,
    required this.activeFilterCount,
    required this.onResetFilters,
  });

  void _showSortDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Sort Meals By', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const Divider(),
              _buildSortOption(ctx, 'Newest First', 'newest'),
              _buildSortOption(ctx, 'Oldest First', 'oldest'),
              _buildSortOption(ctx, 'Calories (High to Low)', 'cal_desc'),
              _buildSortOption(ctx, 'Calories (Low to High)', 'cal_asc'),
              _buildSortOption(ctx, 'Name (A-Z)', 'alpha'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(BuildContext context, String title, String value) {
    final isSelected = selectedSort == value;
    return ListTile(
      title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: () {
        onSortChanged(value);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search text input row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search meals by name...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: onClearSearch,
                          )
                        : null,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: activeFilterCount > 0,
                label: Text('$activeFilterCount'),
                child: IconButton.filledTonal(
                  icon: const Icon(Icons.sort),
                  onPressed: () => _showSortDialog(context),
                  tooltip: 'Sort Options',
                ),
              ),
              if (activeFilterCount > 0)
                IconButton(
                  icon: const Icon(Icons.filter_alt_off, color: Colors.redAccent),
                  onPressed: onResetFilters,
                  tooltip: 'Reset Filters',
                ),
            ],
          ),
        ),
        // Filter Chips (Categories & Favorites)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: selectedCategory == 'All' && !showFavoritesOnly,
                onSelected: (_) => onCategorySelected('All'),
              ),
              const SizedBox(width: 8),
              ...AppConstants.mealCategories.map((cat) {
                final isSelected = selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) => onCategorySelected(cat),
                  ),
                );
              }),
              FilterChip(
                avatar: Icon(
                  showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
                  size: 16,
                  color: showFavoritesOnly ? Colors.red : null,
                ),
                label: const Text('Favorites'),
                selected: showFavoritesOnly,
                onSelected: (_) => onToggleFavorites(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
