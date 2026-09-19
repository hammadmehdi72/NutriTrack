import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class AuthService extends ChangeNotifier {
  FirebaseAuth? _firebaseAuth;
  bool _isFirebaseAvailable = false;
  bool _isLoading = false;
  String? _currentUserUid;
  String? _currentUserEmail;
  String? _currentUserName;
  bool _rememberMe = false;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUserUid != null;
  String? get currentUserId => _currentUserUid;
  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserName => _currentUserName ?? 'Health Enthusiast';
  bool get rememberMe => _rememberMe;
  bool get isFirebaseAvailable => _isFirebaseAvailable;

  final StreamController<String?> _authStreamController = StreamController<String?>.broadcast();
  Stream<String?> get authStateChanges => _authStreamController.stream;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool(AppConstants.prefKeyRememberMe) ?? false;
    final savedEmail = prefs.getString(AppConstants.prefKeyCurrentUserEmail);
    final savedUid = prefs.getString(AppConstants.prefKeyCurrentUserId);
    final savedName = prefs.getString(AppConstants.prefKeyUserName);

    try {
      if (Firebase.apps.isNotEmpty) {
        _firebaseAuth = FirebaseAuth.instance;
        _isFirebaseAvailable = true;
        _firebaseAuth!.authStateChanges().listen((User? user) {
          if (user != null) {
            _currentUserUid = user.uid;
            _currentUserEmail = user.email;
            _currentUserName = user.displayName ?? _currentUserName;
          } else if (!_rememberMe) {
            _currentUserUid = null;
            _currentUserEmail = null;
          }
          _authStreamController.add(_currentUserUid);
          notifyListeners();
        });
      }
    } catch (e) {
      debugPrint('Firebase not configured: $e. Operating in local-first mode.');
      _isFirebaseAvailable = false;
    }

    // Restore saved session if rememberMe is on
    if (_rememberMe && savedUid != null && savedEmail != null) {
      _currentUserUid = savedUid;
      _currentUserEmail = savedEmail;
      _currentUserName = savedName ?? 'Health Enthusiast';
      _authStreamController.add(_currentUserUid);
      notifyListeners();
    }
  }

  Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefKeySavedEmail);
  }

  Future<void> registerWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_isFirebaseAvailable && _firebaseAuth != null) {
        final credential = await _firebaseAuth!.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await credential.user?.updateDisplayName(displayName.trim());
        _currentUserUid = credential.user?.uid;
        _currentUserEmail = credential.user?.email;
        _currentUserName = displayName.trim();
      } else {
        // Fallback local mode
        await Future.delayed(const Duration(milliseconds: 600));
        _currentUserUid = 'local_${DateTime.now().millisecondsSinceEpoch}';
        _currentUserEmail = email.trim();
        _currentUserName = displayName.trim();
      }

      await _persistSession();
      _authStreamController.add(_currentUserUid);
    } on FirebaseAuthException catch (e) {
      throw _parseFirebaseError(e);
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _isLoading = true;
    _rememberMe = rememberMe;
    notifyListeners();

    try {
      if (_isFirebaseAvailable && _firebaseAuth != null) {
        final credential = await _firebaseAuth!.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        _currentUserUid = credential.user?.uid;
        _currentUserEmail = credential.user?.email;
        _currentUserName = credential.user?.displayName ?? 'Health Enthusiast';
      } else {
        // Fallback local mode
        await Future.delayed(const Duration(milliseconds: 600));
        _currentUserUid = 'local_${email.hashCode.abs()}';
        _currentUserEmail = email.trim();
        _currentUserName = email.split('@').first;
      }

      await _persistSession();
      _authStreamController.add(_currentUserUid);
    } on FirebaseAuthException catch (e) {
      throw _parseFirebaseError(e);
    } catch (e) {
      throw Exception('Sign in failed: ${e.toString()}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_isFirebaseAvailable && _firebaseAuth != null) {
        await _firebaseAuth!.sendPasswordResetEmail(email: email.trim());
      } else {
        await Future.delayed(const Duration(milliseconds: 600));
      }
    } on FirebaseAuthException catch (e) {
      throw _parseFirebaseError(e);
    } catch (e) {
      throw Exception('Failed to send reset email: ');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_isFirebaseAvailable && _firebaseAuth != null) {
        await _firebaseAuth!.signOut();
      }
      final prefs = await SharedPreferences.getInstance();
      if (!_rememberMe) {
        await prefs.remove(AppConstants.prefKeySavedEmail);
      }
      await prefs.remove(AppConstants.prefKeyCurrentUserId);
      await prefs.remove(AppConstants.prefKeyCurrentUserEmail);

      _currentUserUid = null;
      _currentUserEmail = null;
      _authStreamController.add(null);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefKeyRememberMe, _rememberMe);
    if (_rememberMe && _currentUserEmail != null) {
      await prefs.setString(AppConstants.prefKeySavedEmail, _currentUserEmail!);
      await prefs.setString(AppConstants.prefKeyCurrentUserEmail, _currentUserEmail!);
      await prefs.setString(AppConstants.prefKeyCurrentUserId, _currentUserUid ?? '');
      await prefs.setString(AppConstants.prefKeyUserName, _currentUserName ?? 'Health Enthusiast');
    }
  }

  String _parseFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email. Please check or register.';
      case 'wrong-password':
        return 'Wrong password provided for this account.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'The password provided is too weak. Must be at least 6 characters.';
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again in a few minutes.';
      case 'network-request-failed':
        return 'Network connection error. Check your internet connection.';
      default:
        return e.message ?? 'An authentication error occurred. Please try again.';
    }
  }
}
