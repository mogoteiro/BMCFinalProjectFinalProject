import 'package:ecommerce_app/screens/home_screen.dart';
import 'package:ecommerce_app/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// AuthWrapper listens to Firebase Auth state and shows the appropriate
/// screen. It includes a small timeout fallback so the app doesn't stay
/// indefinitely on a waiting spinner if the auth stream is delayed.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _timedOut = false;
  late final Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = FirebaseAuth.instance.authStateChanges();

    // If the auth stream doesn't resolve quickly, allow the UI to fall
    // back to the LoginScreen so the user isn't blocked on a spinner.
    Future.delayed(const Duration(seconds: 2)).then((_) {
      if (mounted) {
        setState(() {
          _timedOut = true;
        });
        // Ensure splash screen is removed
        FlutterNativeSplash.remove();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        // Use debugPrint for diagnostics (avoids lint warnings)
        debugPrint('AuthWrapper: connection=${snapshot.connectionState}, hasData=${snapshot.hasData}, user=${FirebaseAuth.instance.currentUser?.uid}');

        if (snapshot.connectionState == ConnectionState.waiting && !_timedOut) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // If we've timed out waiting for the auth state, show Login so the
        // user can proceed. The stream will continue and update the UI
        // automatically if/when the auth state changes.
        return const LoginScreen();
      },
    );
  }
}
