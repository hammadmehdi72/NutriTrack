import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_item.dart';
import '../utils/constants.dart';

enum SyncStatus { synced, syncing, offline }

class DatabaseService extends ChangeNotifier {
  FirebaseFirestore? _firestore;
  bool _isFirestoreAvailable = false;
  String? _currentUserId;

  List<MealItem> _meals = [];
  List<Map<String, dynamic>> _offlineQueue = [];
  SyncStatus _syncStatus = SyncStatus.synced;
  bool _isLoading = false;

  List<MealItem> get meals => List.unmodifiable(_meals);
  SyncStatus get syncStatus => _syncStatus;
  bool get isLoading => _isLoading;
  int get pendingQueueCount => _offlineQueue.length;

  Future<void> initialize(String? userId) async {
    _currentUserId = userId;
    try {
      if (Firebase.apps.isNotEmpty) {
        _firestore = FirebaseFirestore.instance;
        _firestore!.settings = const Settings(persistenceEnabled: true);
        _isFirestoreAvailable = true;
      }
    } catch (e) {
      debugPrint('Firestore unavailable: $e. Utilizing offline-first local database.');
      _isFirestoreAvailable = false;
    }

    await _loadLocalMeals();
    await _loadOfflineQueue();

    if (_currentUserId != null) {
      await syncData();
    }
  }

  void updateUserId(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _loadLocalMeals();
      if (_currentUserId != null) {
        syncData();
      }
    }
  }

  Future<void> _loadLocalMeals() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${AppConstants.prefKeyLocalMeals}_${_currentUserId ?? "guest"}';
      final jsonStr = prefs.getString(key);

      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> list = json.decode(jsonStr);
        _meals = list.map((item) => MealItem.fromMap(item as Map<String, dynamic>)).toList();
      } else {
        // Seed some starter data if first run
        _meals = _getStarterMeals();
        await _saveLocalMeals();
      }
    } catch (e) {
      debugPrint('Error reading local meals: $e');
      _meals = _getStarterMeals();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveLocalMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${AppConstants.prefKeyLocalMeals}_${_currentUserId ?? "guest"}';
    final jsonStr = json.encode(_meals.map((m) => m.toMap()).toList());
    await prefs.setString(key, jsonStr);
  }

  Future<void> _loadOfflineQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${AppConstants.prefKeyOfflineQueue}_${_currentUserId ?? "guest"}';
    final jsonStr = prefs.getString(key);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      final List<dynamic> list = json.decode(jsonStr);
      _offlineQueue = list.map((item) => Map<String, dynamic>.from(item)).toList();
      if (_offlineQueue.isNotEmpty) {
        _syncStatus = SyncStatus.offline;
      }
    }
  }

  Future<void> _saveOfflineQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${AppConstants.prefKeyOfflineQueue}_${_currentUserId ?? "guest"}';
    final jsonStr = json.encode(_offlineQueue);
    await prefs.setString(key, jsonStr);
    _syncStatus = _offlineQueue.isNotEmpty ? SyncStatus.offline : SyncStatus.synced;
    notifyListeners();
  }

  Future<void> addMeal(MealItem meal) async {
    _meals.insert(0, meal);
    await _saveLocalMeals();
    notifyListeners();

    if (_isFirestoreAvailable && _firestore != null && _currentUserId != null) {
      try {
        _syncStatus = SyncStatus.syncing;
        notifyListeners();
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('meals')
            .doc(meal.id)
            .set(meal.toMap());
        _syncStatus = SyncStatus.synced;
      } catch (e) {
        debugPrint('Firestore write failed, enqueueing: ');
        _offlineQueue.add({'action': 'create', 'meal': meal.toMap()});
        await _saveOfflineQueue();
      }
    } else {
      _offlineQueue.add({'action': 'create', 'meal': meal.toMap()});
      await _saveOfflineQueue();
    }
    notifyListeners();
  }

  Future<void> updateMeal(MealItem updatedMeal) async {
    final index = _meals.indexWhere((m) => m.id == updatedMeal.id);
    if (index != -1) {
      _meals[index] = updatedMeal;
      await _saveLocalMeals();
      notifyListeners();

      if (_isFirestoreAvailable && _firestore != null && _currentUserId != null) {
        try {
          _syncStatus = SyncStatus.syncing;
          notifyListeners();
          await _firestore!
              .collection('users')
              .doc(_currentUserId)
              .collection('meals')
              .doc(updatedMeal.id)
              .update(updatedMeal.toMap());
          _syncStatus = SyncStatus.synced;
        } catch (e) {
          _offlineQueue.add({'action': 'update', 'meal': updatedMeal.toMap()});
          await _saveOfflineQueue();
        }
      } else {
        _offlineQueue.add({'action': 'update', 'meal': updatedMeal.toMap()});
        await _saveOfflineQueue();
      }
      notifyListeners();
    }
  }

  Future<void> deleteMeal(String mealId) async {
    _meals.removeWhere((m) => m.id == mealId);
    await _saveLocalMeals();
    notifyListeners();

    if (_isFirestoreAvailable && _firestore != null && _currentUserId != null) {
      try {
        _syncStatus = SyncStatus.syncing;
        notifyListeners();
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('meals')
            .doc(mealId)
            .delete();
        _syncStatus = SyncStatus.synced;
      } catch (e) {
        _offlineQueue.add({'action': 'delete', 'mealId': mealId});
        await _saveOfflineQueue();
      }
    } else {
      _offlineQueue.add({'action': 'delete', 'mealId': mealId});
      await _saveOfflineQueue();
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(String mealId) async {
    final index = _meals.indexWhere((m) => m.id == mealId);
    if (index != -1) {
      final meal = _meals[index];
      await updateMeal(meal.copyWith(isFavorite: !meal.isFavorite));
    }
  }

  Future<void> syncData() async {
    if (!_isFirestoreAvailable || _firestore == null || _currentUserId == null) {
      _syncStatus = _offlineQueue.isNotEmpty ? SyncStatus.offline : SyncStatus.synced;
      notifyListeners();
      return;
    }

    _syncStatus = SyncStatus.syncing;
    notifyListeners();

    try {
      // 1. Process queued offline mutations
      final queueCopy = List<Map<String, dynamic>>.from(_offlineQueue);
      for (final item in queueCopy) {
        final action = item['action'];
        final mealRef = _firestore!.collection('users').doc(_currentUserId).collection('meals');

        if (action == 'create' || action == 'update') {
          final mealMap = Map<String, dynamic>.from(item['meal']);
          await mealRef.doc(mealMap['id']).set(mealMap);
        } else if (action == 'delete') {
          final mealId = item['mealId'] as String;
          await mealRef.doc(mealId).delete();
        }
        _offlineQueue.remove(item);
      }
      await _saveOfflineQueue();

      // 2. Fetch remote documents from Firestore
      final snapshot = await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('meals')
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _meals = snapshot.docs.map((doc) => MealItem.fromMap(doc.data())).toList();
        await _saveLocalMeals();
      }

      _syncStatus = SyncStatus.synced;
    } catch (e) {
      debugPrint('Sync failed: ');
      _syncStatus = SyncStatus.offline;
    } finally {
      notifyListeners();
    }
  }

  // Statistics & Filtering Helpers
  int get todayTotalCalories {
    final now = DateTime.now();
    return _meals
        .where((m) => m.createdAt.year == now.year && m.createdAt.month == now.month && m.createdAt.day == now.day)
        .fold(0, (acc, m) => acc + m.calories);
  }

  double get todayTotalProtein {
    final now = DateTime.now();
    return _meals
        .where((m) => m.createdAt.year == now.year && m.createdAt.month == now.month && m.createdAt.day == now.day)
        .fold(0.0, (acc, m) => acc + m.protein);
  }

  double get todayTotalCarbs {
    final now = DateTime.now();
    return _meals
        .where((m) => m.createdAt.year == now.year && m.createdAt.month == now.month && m.createdAt.day == now.day)
        .fold(0.0, (acc, m) => acc + m.carbs);
  }

  double get todayTotalFat {
    final now = DateTime.now();
    return _meals
        .where((m) => m.createdAt.year == now.year && m.createdAt.month == now.month && m.createdAt.day == now.day)
        .fold(0.0, (acc, m) => acc + m.fat);
  }

  List<double> getWeeklyCalories() {
    final now = DateTime.now();
    final list = List<double>.filled(7, 0.0);
    for (int i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      final caloriesOnDay = _meals
          .where((m) => m.createdAt.year == day.year && m.createdAt.month == day.month && m.createdAt.day == day.day)
          .fold(0, (acc, m) => acc + m.calories);
      list[i] = caloriesOnDay.toDouble();
    }
    return list;
  }

  List<MealItem> _getStarterMeals() {
    final now = DateTime.now();
    return [
      MealItem(
        id: 'starter-1',
        userId: _currentUserId ?? 'demo',
        name: 'Avocado Toast with Poached Egg',
        calories: 380,
        protein: 16.0,
        carbs: 32.0,
        fat: 20.0,
        category: 'Breakfast',
        imageUrl: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=600&q=80',
        notes: 'Whole wheat sourdough with chili flakes and microgreens',
        isFavorite: true,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      MealItem(
        id: 'starter-2',
        userId: _currentUserId ?? 'demo',
        name: 'Grilled Salmon Bowl & Quinoa',
        calories: 620,
        protein: 42.0,
        carbs: 48.0,
        fat: 22.0,
        category: 'Lunch',
        imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=600&q=80',
        notes: 'Steamed broccoli, quinoa, edamame, and olive oil drizzle',
        isFavorite: true,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      MealItem(
        id: 'starter-3',
        userId: _currentUserId ?? 'demo',
        name: 'Organic Greek Yogurt Parfait',
        calories: 210,
        protein: 18.0,
        carbs: 24.0,
        fat: 3.0,
        category: 'Snack',
        imageUrl: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=600&q=80',
        notes: 'Organic fresh berries, honey drizzle, and chia seeds',
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      MealItem(
        id: 'starter-4',
        userId: _currentUserId ?? 'demo',
        name: 'Grilled Herb Chicken Salad',
        calories: 450,
        protein: 38.0,
        carbs: 18.0,
        fat: 14.0,
        category: 'Dinner',
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
        notes: 'Mixed greens, cherry tomatoes, cucumbers, balsamic vinaigrette',
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
      ),
      MealItem(
        id: 'starter-5',
        userId: _currentUserId ?? 'demo',
        name: 'Superfood Acai Berry Bowl',
        calories: 320,
        protein: 8.0,
        carbs: 52.0,
        fat: 9.0,
        category: 'Breakfast',
        imageUrl: 'https://images.unsplash.com/photo-1590301157890-4810ed352733?auto=format&fit=crop&w=600&q=80',
        notes: 'Topped with sliced bananas, coconut flakes, and granola',
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }
}
