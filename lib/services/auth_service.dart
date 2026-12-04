// PURPOSE:  Everything about accounts.
// USES:     Firebase Authentication, shared_preferences, crypto.
// STRATEGY: Use Firebase. If Firebase is not configured, fall back to local accounts with hashed passwords.
// DOES:     Register, log in, log out, reset password, change name/email, remember the session.

import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Handles registration, login, password reset, session persistence and logout.
///
/// Primary path: Firebase Authentication.
/// Fallback path (only when Firebase is not configured): a local account store in
/// shared_preferences with SHA-256 salted password hashes, so wrong passwords and
/// unknown emails are still rejected exactly like Firebase would.
class AuthService extends ChangeNotifier {
  FirebaseAuth? _firebaseAuth;
  bool _isFirebaseAvailable = false;
  bool _isLoading = false;
  String? _currentUserUid;
  String? _currentUserEmail;
  String? _currentUserName;
  bool _rememberMe = false;

  StreamSubscription<User?>? _firebaseAuthSub;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUserUid != null;
  String? get currentUserId => _currentUserUid;
  String? get currentUserEmail => _currentUserEmail;
  String get currentUserName =>
      (_currentUserName != null && _currentUserName!.trim().isNotEmpty)
          ? _currentUserName!
          : AppConstants.defaultDisplayName;
  bool get rememberMe => _rememberMe;
  bool get isFirebaseAvailable => _isFirebaseAvailable;

  /// Auth state stream consumed by the AuthGate StreamBuilder.
  final StreamController<String?> _authStreamController = StreamController<String?>.broadcast();
  Stream<String?> get authStateChanges => _authStreamController.stream;

  // On app start: restore the signed-in user if there is one.
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool(AppConstants.prefKeyRememberMe) ?? false;

    try {
      if (Firebase.apps.isNotEmpty) {
        _firebaseAuth = FirebaseAuth.instance;
        _isFirebaseAvailable = true;
      }
    } catch (e) {
      debugPrint('Firebase Auth not configured: $e. Operating in local-first mode.');
      _isFirebaseAvailable = false;
    }

    if (_isFirebaseAvailable && _firebaseAuth != null) {
      // Firebase persists its own session across restarts, so a returning user
      // is logged in automatically until they tap Log Out. "Remember me" only
      // controls whether the email is pre-filled on the login screen.
      final existing = _firebaseAuth!.currentUser;
      if (existing != null) {
        _setUser(existing.uid, existing.email, existing.displayName);
      }

      _firebaseAuthSub = _firebaseAuth!.authStateChanges().listen((User? user) {
        if (user != null) {
          _setUser(user.uid, user.email, user.displayName ?? _currentUserName);
        } else {
          _clearUser();
        }
        _authStreamController.add(_currentUserUid);
        notifyListeners();
      });
    } else {
      // Local mode: restore the saved session until the user logs out.
      final savedUid = prefs.getString(AppConstants.prefKeyCurrentUserId);
      final savedEmail = prefs.getString(AppConstants.prefKeyCurrentUserEmail);
      final savedName = prefs.getString(AppConstants.prefKeyUserName);
      if (savedUid != null && savedUid.isNotEmpty && savedEmail != null) {
        _setUser(savedUid, savedEmail, savedName);
      }
    }

    _authStreamController.add(_currentUserUid);
    notifyListeners();
  }

  void _setUser(String uid, String? email, String? name) {
    _currentUserUid = uid;
    _currentUserEmail = email;
    _currentUserName = name;
  }

  void _clearUser() {
    _currentUserUid = null;
    _currentUserEmail = null;
    _currentUserName = null;
  }

  Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefKeySavedEmail);
  }

  // Create a new account.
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
        _setUser(credential.user!.uid, credential.user!.email, displayName.trim());
      } else {
        final uid = await _localRegister(email.trim(), password, displayName.trim());
        _setUser(uid, email.trim(), displayName.trim());
      }

      await _persistSession();
      _authStreamController.add(_currentUserUid);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_parseFirebaseError(e));
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure('Registration failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Log in with email and password.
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
        _setUser(credential.user!.uid, credential.user!.email, credential.user!.displayName);
      } else {
        final account = await _localSignIn(email.trim(), password);
        _setUser(account['uid'] as String, email.trim(), account['name'] as String?);
      }

      await _persistSession();
      _authStreamController.add(_currentUserUid);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_parseFirebaseError(e));
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure('Sign in failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Ask Firebase to email a password reset link.
  Future<void> sendPasswordResetEmail(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_isFirebaseAvailable && _firebaseAuth != null) {
        await _firebaseAuth!.sendPasswordResetEmail(email: email.trim());
      } else {
        throw const AuthFailure(
            'Password reset emails need Firebase. The app is running in offline local mode.');
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_parseFirebaseError(e));
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure('Failed to send reset email: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the display name in Firebase Auth (or the local account) and locally.
  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    try {
      if (_isFirebaseAvailable && _firebaseAuth?.currentUser != null) {
        await _firebaseAuth!.currentUser!.updateDisplayName(trimmed);
      } else if (_currentUserEmail != null) {
        final accounts = await _readLocalAccounts();
        final key = _currentUserEmail!.toLowerCase();
        if (accounts[key] != null) {
          (accounts[key] as Map<String, dynamic>)['name'] = trimmed;
          await _writeLocalAccounts(accounts);
        }
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_parseFirebaseError(e));
    }
    _currentUserName = trimmed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefKeyUserName, trimmed);
    notifyListeners();
  }

  /// Changes the account email. With Firebase a verification link is sent to the
  /// new address and the change is applied once the user clicks it.
  /// Returns a message describing what happened.
  Future<String> updateEmail(String newEmail) async {
    final trimmed = newEmail.trim();
    try {
      if (_isFirebaseAvailable && _firebaseAuth?.currentUser != null) {
        await _firebaseAuth!.currentUser!.verifyBeforeUpdateEmail(trimmed);
        return 'Verification link sent to $trimmed. Your email changes after you confirm it.';
      }
      if (_currentUserEmail == null) throw const AuthFailure('No user is signed in.');
      final accounts = await _readLocalAccounts();
      final oldKey = _currentUserEmail!.toLowerCase();
      final newKey = trimmed.toLowerCase();
      if (accounts.containsKey(newKey)) {
        throw const AuthFailure('An account already exists for that email.');
      }
      final account = accounts.remove(oldKey);
      if (account != null) accounts[newKey] = account;
      await _writeLocalAccounts(accounts);
      _currentUserEmail = trimmed;
      await _persistSession();
      notifyListeners();
      return 'Email updated to $trimmed.';
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_parseFirebaseError(e));
    }
  }

  // Log out and clear the saved session.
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

      _clearUser();
      _authStreamController.add(null);
    } catch (e) {
      debugPrint('Sign out error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Remember the session; keep the email only if Remember Me is ticked.
  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefKeyRememberMe, _rememberMe);
    if (_currentUserName != null) {
      await prefs.setString(AppConstants.prefKeyUserName, _currentUserName!);
    }
    if (_currentUserEmail != null) {
      // Session (cleared on logout) is always kept so the user stays signed in.
      await prefs.setString(AppConstants.prefKeyCurrentUserEmail, _currentUserEmail!);
      await prefs.setString(AppConstants.prefKeyCurrentUserId, _currentUserUid ?? '');
      // "Remember me" decides whether the email is pre-filled next time.
      if (_rememberMe) {
        await prefs.setString(AppConstants.prefKeySavedEmail, _currentUserEmail!);
      } else {
        await prefs.remove(AppConstants.prefKeySavedEmail);
      }
    }
  }

  // ── Local fallback account store ───────────────────────────────────────────

  // Offline fallback only: never store the real password, store its hash.
  String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<Map<String, dynamic>> _readLocalAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefKeyLocalAccounts);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(json.decode(raw) as Map);
  }

  Future<void> _writeLocalAccounts(Map<String, dynamic> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefKeyLocalAccounts, json.encode(accounts));
  }

  Future<String> _localRegister(String email, String password, String name) async {
    if (password.length < 6) {
      throw const AuthFailure('The password provided is too weak. Must be at least 6 characters.');
    }
    final accounts = await _readLocalAccounts();
    final key = email.toLowerCase();
    if (accounts.containsKey(key)) {
      throw const AuthFailure('An account already exists for that email.');
    }
    final uid = 'local_${DateTime.now().millisecondsSinceEpoch}';
    accounts[key] = {
      'uid': uid,
      'name': name,
      'hash': _hashPassword(password, uid),
    };
    await _writeLocalAccounts(accounts);
    return uid;
  }

  Future<Map<String, dynamic>> _localSignIn(String email, String password) async {
    final accounts = await _readLocalAccounts();
    final raw = accounts[email.toLowerCase()];
    if (raw == null) {
      throw const AuthFailure('No user found for that email. Please check or register.');
    }
    final account = Map<String, dynamic>.from(raw as Map);
    if (account['hash'] != _hashPassword(password, account['uid'] as String)) {
      throw const AuthFailure('Wrong password provided for this account.');
    }
    return account;
  }

  // Turn Firebase error codes into friendly sentences.
  String _parseFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email. Please check or register.';
      case 'wrong-password':
        return 'Wrong password provided for this account.';
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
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
      case 'requires-recent-login':
        return 'For security, please log out and log in again before changing this.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase.';
      default:
        return e.message ?? 'An authentication error occurred. Please try again.';
    }
  }

  @override
  void dispose() {
    _firebaseAuthSub?.cancel();
    _authStreamController.close();
    super.dispose();
  }
}

/// User-facing authentication error. toString() returns only the message so the
/// UI can show it directly.
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}
