import 'package:campusly/providers/auth_provider.dart';
import 'package:campusly/screens/auth/login_screen.dart';
import 'package:campusly/screens/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _biometricChecked = false;
  bool _biometricPassed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_biometricChecked) {
      _checkBiometric();
    }
  }

  Future<void> _checkBiometric() async {
    final auth = context.read<AuthProvider>();

    // Wait until authentication state has been restored.
    if (auth.isCheckingAuth) {
      return;
    }

    // No saved login session.
    if (!auth.isAuthenticated) {
      if (mounted) {
        setState(() {
          _biometricChecked = true;
        });
      }
      return;
    }

    // Biometric login is not enabled.
    if (!auth.biometricEnabled) {
      if (mounted) {
        setState(() {
          _biometricChecked = true;
          _biometricPassed = true;
        });
      }
      return;
    }

    // Ask for fingerprint / Face ID.
    final success = await auth.authenticateWithBiometrics();

    if (!mounted) return;

    setState(() {
      _biometricChecked = true;
      _biometricPassed = success;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        // AuthProvider is still restoring the session.
        if (auth.isCheckingAuth) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // No authenticated session.
        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        // Biometric check is still running.
        if (!_biometricChecked) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Biometric is enabled but authentication failed/cancelled.
        if (auth.biometricEnabled && !_biometricPassed) {
          return const LoginScreen();
        }

        // Everything is okay.
        return const HomeScreen();
      },
    );
  }
}
