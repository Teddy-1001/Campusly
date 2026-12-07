import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Check whether the device supports biometric authentication.
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();

      return canCheck && isSupported;
    } catch (_) {
      return false;
    }
  }

  /// Get the biometrics available on this device.
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  /// Ask the user to authenticate.
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Use your fingerprint or Face ID to access Campusly',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
