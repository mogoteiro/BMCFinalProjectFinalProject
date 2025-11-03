import 'package:ecommerce_app/screens/home_screen.dart';
import 'package:ecommerce_app/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      
      builder: (context, snapshot) {
        // Debug: log snapshot state to console so we can verify auth events.
        // ignore: avoid_print
        print('AuthWrapper: connection=${snapshot.connectionState}, hasData=${snapshot.hasData}, user=${FirebaseAuth.instance.currentUser?.uid}');

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomeScreen(); 
        }
        return const LoginScreen(); 
      },
    );
  }
}
