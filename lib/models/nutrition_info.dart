// PURPOSE:  Describes one food from the online food database.
// USES:     Plain Dart.
// STRATEGY: Read the API's JSON safely, using defaults when a value is missing.
// DOES:     Turns Open Food Facts JSON into a typed object.

class NutritionInfo {
  final String code;
  final String productName;
  final String brands;
  final int calories100g;
  final double protein100g;
  final double carbs100g;
  final double fat100g;
  final String? imageUrl;
  final String ingredientsText;
  final String servingSize;

  NutritionInfo({
    required this.code,
    required this.productName,
    required this.brands,
    required this.calories100g,
    required this.protein100g,
    required this.carbs100g,
    required this.fat100g,
    this.imageUrl,
    this.ingredientsText = '',
    this.servingSize = '100g',
  });

  int get calories => calories100g;
  double get protein => protein100g;
  double get carbs => carbs100g;
  double get fat => fat100g;

  factory NutritionInfo.fromJson(Map<String, dynamic> json) {
    final nutriments = json['nutriments'] as Map<String, dynamic>? ?? {};

    int parseCalories() {
      final kcal = nutriments['energy-kcal_100g'];
      if (kcal != null && kcal is num) return kcal.toInt();
      final energyKj = nutriments['energy_100g'];
      if (energyKj != null && energyKj is num) return (energyKj / 4.184).round();
      return 0;
    }

    double parseNutrient(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return NutritionInfo(
      code: json['code']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? 'Unnamed Food Item',
      brands: json['brands']?.toString() ?? 'Unknown Brand',
      calories100g: parseCalories(),
      protein100g: parseNutrient(nutriments['proteins_100g']),
      carbs100g: parseNutrient(nutriments['carbohydrates_100g']),
      fat100g: parseNutrient(nutriments['fat_100g']),
      // Prefer the small thumbnail: the full-size photo is slow to load in a list.
      imageUrl: json['image_front_small_url'] ??
          json['image_small_url'] ??
          json['image_front_url'] ??
          json['image_url'],
      ingredientsText: json['ingredients_text']?.toString() ?? 'No ingredients listed',
      servingSize: json['serving_size']?.toString() ?? '100g',
    );
  }
}
