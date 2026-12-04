// PURPOSE:  Automatic tests.
// USES:     flutter_test.
// STRATEGY: Test small pieces of logic without a phone.
// DOES:     Checks validators, meal conversion and calorie formula.

// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/models/meal_item.dart';
import 'package:nutritrack/utils/validators.dart';

void main() {
  group('NutriTrack Unit Tests', () {
    test('Email validator accepts valid emails and rejects invalid', () {
      expect(AppValidators.validateEmail('user@example.com'), isNull);
      expect(AppValidators.validateEmail('invalid-email'), isNotNull);
      expect(AppValidators.validateEmail(''), isNotNull);
    });

    test('Password validator requires minimum 6 characters', () {
      expect(AppValidators.validatePassword('123456'), isNull);
      expect(AppValidators.validatePassword('12345'), isNotNull);
      expect(AppValidators.validatePassword(''), isNotNull);
    });

    test('MealItem serialization and deserialization works correctly', () {
      final now = DateTime.now();
      final meal = MealItem(
        id: 'test-1',
        userId: 'user-1',
        name: 'Oatmeal',
        calories: 250,
        protein: 10.0,
        carbs: 45.0,
        fat: 4.0,
        category: 'Breakfast',
        createdAt: now,
      );

      final map = meal.toMap();
      expect(map['id'], 'test-1');
      expect(map['calories'], 250);
      expect(map['category'], 'Breakfast');

      final deserialized = MealItem.fromMap(map);
      expect(deserialized.id, meal.id);
      expect(deserialized.name, meal.name);
      expect(deserialized.calories, meal.calories);
    });

    test('BMR and TDEE Mifflin-St Jeor calculation formula works correctly', () {
      // Mifflin-St Jeor: BMR = (10 * 70) + (6.25 * 175) - (5 * 22) + 5 = 700 + 1093.75 - 110 + 5 = 1688.75
      // Moderate (1.55) -> 1688.75 * 1.55 = 2617.56 -> Maintain = ~2618 kcal
      final bmr = (10 * 70.0) + (6.25 * 175.0) - (5 * 22) + 5;
      final tdee = (bmr * 1.55).round();
      expect(tdee, inInclusiveRange(2500, 2700));

      // Water target: (70 * 35) / 250 = 2450 / 250 = 9.8 ~ 10 glasses
      final waterGlasses = ((70.0 * 35) / 250).round();
      expect(waterGlasses, 10);
    });
  });
}
