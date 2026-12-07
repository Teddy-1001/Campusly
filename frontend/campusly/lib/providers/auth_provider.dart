import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/biometric_service.dart';

class AuthProvider extends ChangeNotifier {
  final FlutterSecureStorage _storage =
  const FlutterSecureStorage();

  final BiometricService _biometricService =
  BiometricService();

  UserModel? _user;
  String? _token;

  bool _isLoading = false;
  bool _isCheckingAuth = true;

  bool _biometricEnabled = false;
  bool _canUseBiometrics = false;

  UserModel? get user => _user;

  String? get token => _token;

  bool get isLoading => _isLoading;

  bool get isCheckingAuth => _isCheckingAuth;

  bool get isAuthenticated =>
      _token != null && _user != null;

  bool get biometricEnabled => _biometricEnabled;

  bool get canUseBiometrics => _canUseBiometrics;

  // =========================================================
  // LOGIN
  // =========================================================

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(
        email: email,
        password: password,
      );

      final receivedToken = response['token'];
      final userData = response['user'];

      if (receivedToken == null || userData == null) {
        throw Exception('Invalid server response');
      }

      _token = receivedToken;
      _user = UserModel.fromJson(userData);

      // Save authentication session securely
      await _storage.write(
        key: 'auth_token',
        value: _token,
      );

      await _storage.write(
        key: 'auth_user',
        value: jsonEncode(_user!.toJson()),
      );
    } catch (error) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =========================================================
  // CHECK EXISTING LOGIN
  // =========================================================

  Future<void> checkAuthStatus() async {
    try {
      final savedToken = await _storage.read(
        key: 'auth_token',
      );

      final savedUser = await _storage.read(
        key: 'auth_user',
      );

      final savedBiometric = await _storage.read(
        key: 'biometric_enabled',
      );

      _biometricEnabled = savedBiometric == 'true';

      // Check whether this device supports biometrics
      _canUseBiometrics =
      await _biometricService.isAvailable();

      if (savedToken != null && savedUser != null) {
        _token = savedToken;

        _user = UserModel.fromJson(
          jsonDecode(savedUser),
        );
      }
    } catch (error) {
      debugPrint(
        'Authentication restore error: $error',
      );

      await logout();
    } finally {
      _isCheckingAuth = false;
      notifyListeners();
    }
  }

  // =========================================================
  // ENABLE BIOMETRIC LOGIN
  // =========================================================

  Future<bool> enableBiometricLogin() async {
    if (!_canUseBiometrics) {
      return false;
    }

    final authenticated =
    await _biometricService.authenticate();

    if (!authenticated) {
      return false;
    }

    await _storage.write(
      key: 'biometric_enabled',
      value: 'true',
    );

    _biometricEnabled = true;

    notifyListeners();

    return true;
  }

  // =========================================================
  // DISABLE BIOMETRIC LOGIN
  // =========================================================

  Future<void> disableBiometricLogin() async {
    await _storage.write(
      key: 'biometric_enabled',
      value: 'false',
    );

    _biometricEnabled = false;

    notifyListeners();
  }

  // =========================================================
  // BIOMETRIC AUTHENTICATION
  // =========================================================

  Future<bool> authenticateWithBiometrics() async {
    if (!_biometricEnabled) {
      return false;
    }

    if (!_canUseBiometrics) {
      return false;
    }

    return await _biometricService.authenticate();
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> logout() async {
    await _storage.delete(
      key: 'auth_token',
    );

    await _storage.delete(
      key: 'auth_user',
    );

    // Disable biometric login when the user logs out.
    await _storage.delete(
      key: 'biometric_enabled',
    );

    _token = null;
    _user = null;
    _biometricEnabled = false;

    notifyListeners();
  }
}