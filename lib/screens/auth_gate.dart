// PURPOSE:  Decides: login screen or app.
// USES:     StreamBuilder.
// STRATEGY: Listen to the login state, so screens switch by themselves.
// DOES:     Shows the app if signed in, otherwise the login screen.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'main_navigation_screen.dart';

/// Decides which screen to show from the live auth state.
///
/// A StreamBuilder listens to [AuthService.authStateChanges] (which mirrors
/// FirebaseAuth.authStateChanges). Logging in, registering or logging out emits a
/// new value and this widget swaps between the login screen and the app — no
/// manual navigation needed. On restart, the persisted session is emitted as the
/// initial value, giving auto-login for returning users.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return StreamBuilder<String?>(
      stream: authService.authStateChanges,
      initialData: authService.currentUserId,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const AuthScreen();
        }
        final userId = snapshot.data;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: userId != null
              ? const MainNavigationScreen(key: ValueKey('main'))
              : const AuthScreen(key: ValueKey('auth')),
        );
      },
    );
  }
}
