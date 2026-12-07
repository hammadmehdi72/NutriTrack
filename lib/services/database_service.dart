// PURPOSE:  Saves and loads meals.
// USES:     Cloud Firestore, shared_preferences, connectivity_plus.
// STRATEGY: Offline-first: save on the phone first, send to the cloud after, queue it if that fails.
// DOES:     Add, read, edit, delete meals, auto-sync when internet returns, and work out totals.

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_item.dart';
import '../utils/constants.dart';

enum SyncStatus { synced, syncing, offline }

/// Offline-first meal repository.
///
/// Every write goes to local storage (shared_preferences) first so the UI updates
/// instantly and nothing is lost offline. The same write is then sent to Cloud
/// Firestore at users/{uid}/meals/{mealId}. If that fails (no internet,
/// permission-denied, ...) the operation is queued and replayed by [syncData].
/// A Firestore snapshots() listener keeps the list in real-time sync, and
/// [mealsStream] exposes the list to StreamBuilder widgets.
/// A connectivity listener replays the queue automatically as soon as the
/// device comes back online.
class DatabaseService extends ChangeNotifier {
  FirebaseFirestore? _firestore;
  bool _isFirestoreAvailable = false;
  String? _currentUserId;

  List<MealItem> _meals = [];
  List<Map<String, dynamic>> _offlineQueue = [];
  SyncStatus _syncStatus = SyncStatus.synced;
  bool _isLoading = false;
  String? _lastError;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _remoteSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isOnline = true;
  bool _isSyncing = false;
  final StreamController<List<MealItem>> _mealsController =
      StreamController<List<MealItem>>.broadcast();

  /// Set from main.dart so deleting a meal also deletes its photo (cascading delete).
  Future<void> Function(String? imageUrl)? imageDeleter;

  /// Called after a successful cloud sync (login, reconnect) so other services
  /// (e.g. settings) can push/pull their data too.
  Future<void> Function()? onSynced;

  List<MealItem> get meals => List.unmodifiable(_meals);
  Stream<List<MealItem>> get mealsStream => _mealsController.stream;
  SyncStatus get syncStatus => _syncStatus;
  bool get isLoading => _isLoading;
  bool get isCloudAvailable => _isFirestoreAvailable;
  int get pendingQueueCount => _offlineQueue.length;
  String? get lastError => _lastError;
  bool get isOnline => _isOnline;

  @override
  void notifyListeners() {
    if (!_mealsController.isClosed) {
      _mealsController.add(List.unmodifiable(_meals));
    }
    super.notifyListeners();
  }

  CollectionReference<Map<String, dynamic>> _mealsRef() =>
      _firestore!.collection('users').doc(_currentUserId).collection('meals');

  bool get _canUseCloud =>
      _isFirestoreAvailable && _firestore != null && _currentUserId != null;

  // Start up: connect to Firestore, load saved meals, watch the network.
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
    await _startConnectivityWatch();

    if (_currentUserId != null) {
      await syncData();
    }
  }

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  // When internet comes back, send everything that was waiting.
  /// Watches the network. Going offline flips the sync indicator; coming back
  /// online replays the offline queue and re-attaches the live listener.
  Future<void> _startConnectivityWatch() async {
    try {
      final connectivity = Connectivity();
      _isOnline = _hasNetwork(await connectivity.checkConnectivity());
      _connectivitySub = connectivity.onConnectivityChanged.listen((results) {
        final wasOnline = _isOnline;
        _isOnline = _hasNetwork(results);
        if (!_isOnline) {
          _syncStatus = SyncStatus.offline;
          notifyListeners();
        } else if (!wasOnline && _currentUserId != null) {
          syncData();
        }
      });
    } catch (e) {
      debugPrint('Connectivity monitoring unavailable: $e');
    }
  }

  // A different user logged in: load that user's data.
  Future<void> updateUserId(String? userId) async {
    if (_currentUserId == userId) return;
    await _remoteSub?.cancel();
    _remoteSub = null;
    _currentUserId = userId;
    await _loadLocalMeals();
    await _loadOfflineQueue();
    if (_currentUserId != null) {
      await syncData();
    }
  }

  String _localKey(String base) => '${base}_${_currentUserId ?? "guest"}';

  // Read meals saved on the phone.
  Future<void> _loadLocalMeals() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_localKey(AppConstants.prefKeyLocalMeals));

      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> list = json.decode(jsonStr);
        _meals = list.map((item) => MealItem.fromMap(item as Map<String, dynamic>)).toList();
      } else {
        // Seed starter data on first run so the demo has content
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
    final jsonStr = json.encode(_meals.map((m) => m.toMap()).toList());
    await prefs.setString(_localKey(AppConstants.prefKeyLocalMeals), jsonStr);
  }

  Future<void> _loadOfflineQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_localKey(AppConstants.prefKeyOfflineQueue));
    _offlineQueue = [];
    if (jsonStr != null && jsonStr.isNotEmpty) {
      final List<dynamic> list = json.decode(jsonStr);
      _offlineQueue = list.map((item) => Map<String, dynamic>.from(item)).toList();
    }
    _syncStatus = _offlineQueue.isNotEmpty ? SyncStatus.offline : SyncStatus.synced;
    notifyListeners();
  }

  Future<void> _saveOfflineQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localKey(AppConstants.prefKeyOfflineQueue), json.encode(_offlineQueue));
    _syncStatus = _offlineQueue.isNotEmpty ? SyncStatus.offline : SyncStatus.synced;
    notifyListeners();
  }

  // Put a change in the waiting line (offline queue).
  Future<void> _enqueue(Map<String, dynamic> op) async {
    _offlineQueue.add(op);
    await _saveOfflineQueue();
  }

  // Try to write to the cloud; if it fails, queue it for later.
  /// Runs a Firestore write; on failure records a friendly error and queues the op.
  Future<void> _cloudWrite(Future<void> Function() write, Map<String, dynamic> queuedOp) async {
    // Known to be offline: queue straight away instead of waiting for a timeout.
    if (!_canUseCloud || !_isOnline) {
      await _enqueue(queuedOp);
      return;
    }
    try {
      _syncStatus = SyncStatus.syncing;
      notifyListeners();
      await write().timeout(AppConstants.apiTimeout);
      _lastError = null;
      _syncStatus = _offlineQueue.isEmpty ? SyncStatus.synced : SyncStatus.offline;
    } on FirebaseException catch (e) {
      _lastError = firestoreErrorMessage(e);
      debugPrint('Firestore write failed [${e.code}], queued: ${e.message}');
      await _enqueue(queuedOp);
    } on TimeoutException {
      _lastError = 'Cloud save timed out. Saved on this device and will sync later.';
      await _enqueue(queuedOp);
    } catch (e) {
      _lastError = 'Could not reach the cloud. Saved on this device and will sync later.';
      debugPrint('Firestore write failed, queued: $e');
      await _enqueue(queuedOp);
    }
    notifyListeners();
  }

  // Turn Firebase error codes into friendly sentences.
  /// Maps Firestore error codes to user-friendly messages.
  static String firestoreErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied: you can only access your own data.';
      case 'unavailable':
        return 'Cloud is unavailable (offline). Changes will sync when you are back online.';
      case 'unauthenticated':
        return 'Your session expired. Please log in again.';
      case 'not-found':
        return 'That record no longer exists in the cloud.';
      case 'deadline-exceeded':
        return 'The cloud took too long to respond. Will retry automatically.';
      default:
        return 'Cloud error (${e.code}). Your data is safe on this device.';
    }
  }

  // ── CRUD ───────────────────────────────────────────────────────────────────
  // Each operation saves locally and returns at once; the cloud write runs in
  // the background (unawaited) and queues itself if it fails, so the UI never
  // waits on the network.

  // CREATE: save locally first, then to the cloud in the background.
  Future<void> addMeal(MealItem meal) async {
    _meals.insert(0, meal);
    await _saveLocalMeals();
    notifyListeners();
    unawaited(_cloudWrite(
      () => _mealsRef().doc(meal.id).set(meal.toMap()),
      {'action': 'create', 'meal': meal.toMap()},
    ));
  }

  // UPDATE: change locally, then in the cloud.
  Future<void> updateMeal(MealItem updatedMeal) async {
    final index = _meals.indexWhere((m) => m.id == updatedMeal.id);
    if (index == -1) return;
    _meals[index] = updatedMeal;
    await _saveLocalMeals();
    notifyListeners();
    // set() instead of update() so editing a meal that only exists locally
    // (e.g. created offline) still works.
    unawaited(_cloudWrite(
      () => _mealsRef().doc(updatedMeal.id).set(updatedMeal.toMap()),
      {'action': 'update', 'meal': updatedMeal.toMap()},
    ));
  }

  // DELETE: remove the meal and its photo.
  Future<void> deleteMeal(String mealId) async {
    final index = _meals.indexWhere((m) => m.id == mealId);
    if (index == -1) return;
    final removed = _meals.removeAt(index);
    await _saveLocalMeals();
    notifyListeners();

    // Cascading delete: remove the meal photo from Firebase Storage too
    if (imageDeleter != null) {
      try {
        await imageDeleter!(removed.imageUrl);
      } catch (e) {
        debugPrint('Image delete failed for meal $mealId: $e');
      }
    }

    unawaited(_cloudWrite(
      () => _mealsRef().doc(mealId).delete(),
      {'action': 'delete', 'mealId': mealId},
    ));
  }

  Future<void> toggleFavorite(String mealId) async {
    final index = _meals.indexWhere((m) => m.id == mealId);
    if (index != -1) {
      final meal = _meals[index];
      await updateMeal(meal.copyWith(isFavorite: !meal.isFavorite));
    }
  }

  // ── Sync ───────────────────────────────────────────────────────────────────

  // Send queued changes, then start listening for live updates.
  /// Replays queued offline operations, then attaches the real-time listener.
  Future<void> syncData() async {
    if (!_canUseCloud) {
      _syncStatus = _offlineQueue.isNotEmpty ? SyncStatus.offline : SyncStatus.synced;
      notifyListeners();
      return;
    }
    // Connectivity events can fire several times in a row; run one sync at a time.
    if (_isSyncing) return;
    _isSyncing = true;

    _syncStatus = SyncStatus.syncing;
    notifyListeners();

    try {
      final queueCopy = List<Map<String, dynamic>>.from(_offlineQueue);
      for (final item in queueCopy) {
        final action = item['action'];
        if (action == 'create' || action == 'update') {
          final mealMap = Map<String, dynamic>.from(item['meal']);
          await _mealsRef().doc(mealMap['id']).set(mealMap).timeout(AppConstants.apiTimeout);
        } else if (action == 'delete') {
          await _mealsRef().doc(item['mealId'] as String).delete().timeout(AppConstants.apiTimeout);
        }
        _offlineQueue.remove(item);
        await _saveOfflineQueue();
      }
      _lastError = null;
      _listenToRemote();
      _syncStatus = SyncStatus.synced;
      final cb = onSynced;
      if (cb != null) unawaited(cb());
    } on FirebaseException catch (e) {
      _lastError = firestoreErrorMessage(e);
      _syncStatus = SyncStatus.offline;
    } catch (e) {
      debugPrint('Sync failed: $e');
      _lastError = 'Sync failed. Will retry when the connection is back.';
      _syncStatus = SyncStatus.offline;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // READ (live): Firestore tells us whenever data changes.
  /// Real-time Firestore listener: any change in the cloud (including from
  /// another device) updates the list and local cache immediately.
  void _listenToRemote() {
    _remoteSub?.cancel();
    _remoteSub = _mealsRef()
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) async {
      // Don't overwrite local changes that are still waiting to be uploaded
      if (_offlineQueue.isNotEmpty) return;
      final remote = snapshot.docs.map((doc) => MealItem.fromMap(doc.data())).toList();
      final onlyStarterLocal = _meals.every((m) => m.id.startsWith('starter-'));
      if (remote.isEmpty && onlyStarterLocal) return; // keep demo data for a brand-new user
      _meals = remote;
      _syncStatus = snapshot.metadata.hasPendingWrites ? SyncStatus.syncing : SyncStatus.synced;
      await _saveLocalMeals();
      notifyListeners();
    }, onError: (Object e) {
      _lastError = e is FirebaseException ? firestoreErrorMessage(e) : 'Live sync error: $e';
      _syncStatus = SyncStatus.offline;
      notifyListeners();
    });
  }

  // Save profile details to the user's document.
  /// Saves profile fields to users/{uid} (name, email, photoUrl, settings).
  /// Saves profile/settings fields to users/{uid}. Returns true only when the
  /// cloud confirmed the write, so callers can retry later if it was offline.
  Future<bool> saveUserProfile(Map<String, dynamic> data) async {
    if (!_canUseCloud) return false;
    try {
      await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .set({...data, 'updatedAt': DateTime.now().toIso8601String()}, SetOptions(merge: true))
          .timeout(AppConstants.apiTimeout);
      return true;
    } on FirebaseException catch (e) {
      _lastError = firestoreErrorMessage(e);
      notifyListeners();
    } catch (e) {
      debugPrint('Profile save failed: $e');
    }
    return false;
  }

  /// Reads users/{uid} (profile + settings). Null when offline or missing.
  Future<Map<String, dynamic>?> loadUserProfile() async {
    if (!_canUseCloud) return null;
    try {
      final doc = await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .get()
          .timeout(AppConstants.apiTimeout);
      return doc.data();
    } catch (e) {
      debugPrint('Profile load failed: $e');
      return null;
    }
  }

  // ── Statistics helpers ────────────────────────────────────────────────────

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Iterable<MealItem> get _todayMeals {
    final now = DateTime.now();
    return _meals.where((m) => _isSameDay(m.createdAt, now));
  }

  int get todayTotalCalories => _todayMeals.fold(0, (acc, m) => acc + m.calories);
  double get todayTotalProtein => _todayMeals.fold(0.0, (acc, m) => acc + m.protein);
  double get todayTotalCarbs => _todayMeals.fold(0.0, (acc, m) => acc + m.carbs);
  double get todayTotalFat => _todayMeals.fold(0.0, (acc, m) => acc + m.fat);

  // Total calories for each of the last 7 days (for the chart).
  List<double> getWeeklyCalories() {
    final now = DateTime.now();
    final list = List<double>.filled(7, 0.0);
    for (int i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      list[i] = _meals
          .where((m) => _isSameDay(m.createdAt, day))
          .fold(0, (acc, m) => acc + m.calories)
          .toDouble();
    }
    return list;
  }

  @override
  void dispose() {
    _remoteSub?.cancel();
    _connectivitySub?.cancel();
    _mealsController.close();
    super.dispose();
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
