// PURPOSE:  Describes one meal.
// USES:     Plain Dart.
// STRATEGY: One shared shape for a meal, so phone storage and Firestore use the same fields.
// DOES:     Holds name, calories, macros, photo and date, and converts to and from a map/JSON.

import 'dart:convert';

class MealItem {
  final String id;
  final String userId;
  final String name;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String category; // Breakfast, Lunch, Dinner, Snack
  final String? imageUrl;
  final String? localImagePath;
  final String notes;
  final bool isFavorite;
  final DateTime createdAt;

  MealItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.calories,
    this.protein = 0.0,
    this.carbs = 0.0,
    this.fat = 0.0,
    required this.category,
    this.imageUrl,
    this.localImagePath,
    this.notes = '',
    this.isFavorite = false,
    required this.createdAt,
  });

  MealItem copyWith({
    String? id,
    String? userId,
    String? name,
    int? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? category,
    String? imageUrl,
    String? localImagePath,
    String? notes,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return MealItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'category': category,
      'imageUrl': imageUrl,
      'localImagePath': localImagePath,
      'notes': notes,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MealItem.fromMap(Map<String, dynamic> map) {
    return MealItem(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      calories: (map['calories'] as num?)?.toInt() ?? 0,
      protein: (map['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (map['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (map['fat'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] ?? 'Breakfast',
      imageUrl: map['imageUrl'],
      localImagePath: map['localImagePath'],
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory MealItem.fromJson(String source) => MealItem.fromMap(json.decode(source));
}
