import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricAuthStatus {
  authenticated,
  cancelled,
  notEnrolled,
  notAvailable,
  lockedOut,
  error,
}

class BiometricCapability {
  const BiometricCapability({
    required this.isDeviceSupported,
    required this.canCheckBiometrics,
    required this.enrolledTypes,
  });

  final bool isDeviceSupported;
  final bool canCheckBiometrics;
  final List<BiometricType> enrolledTypes;

  bool get hasFingerprint =>
      enrolledTypes.contains(BiometricType.fingerprint) ||
      enrolledTypes.contains(BiometricType.strong);

  bool get hasFace =>
      enrolledTypes.contains(BiometricType.face) ||
      enrolledTypes.contains(BiometricType.weak);

  bool get hasAnyEnrolled => enrolledTypes.isNotEmpty;
}

class BiometricAuthOutcome {
  const BiometricAuthOutcome({
    required this.status,
    required this.message,
  });

  final BiometricAuthStatus status;
  final String message;

  bool get isAuthenticated => status == BiometricAuthStatus.authenticated;
}

abstract class BiometricAuthService {
  Future<BiometricCapability> checkCapability();

  Future<BiometricAuthOutcome> authenticate({
    required String method,
  });
}

class LocalBiometricAuthService implements BiometricAuthService {
  LocalBiometricAuthService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<BiometricCapability> checkCapability() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      final enrolled = canCheck
          ? await _localAuth.getAvailableBiometrics()
          : const <BiometricType>[];
      return BiometricCapability(
        isDeviceSupported: isSupported,
        canCheckBiometrics: canCheck,
        enrolledTypes: enrolled,
      );
    } on LocalAuthException {
      return const BiometricCapability(
        isDeviceSupported: false,
        canCheckBiometrics: false,
        enrolledTypes: <BiometricType>[],
      );
    } on PlatformException {
      return const BiometricCapability(
        isDeviceSupported: false,
        canCheckBiometrics: false,
        enrolledTypes: <BiometricType>[],
      );
    } on MissingPluginException {
      return const BiometricCapability(
        isDeviceSupported: false,
        canCheckBiometrics: false,
        enrolledTypes: <BiometricType>[],
      );
    }
  }

  @override
  Future<BiometricAuthOutcome> authenticate({
    required String method,
  }) async {
    try {
      final capability = await checkCapability();
      if (!capability.isDeviceSupported && !capability.canCheckBiometrics) {
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.notAvailable,
          message:
              'Biometric authentication is not supported on this device.',
        );
      }

      if (capability.canCheckBiometrics &&
          !capability.hasAnyEnrolled &&
          !capability.isDeviceSupported) {
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.notEnrolled,
          message:
              'No fingerprint or face lock enrolled. Enable it in Android Settings > Security.',
        );
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Verify with $method to unlock your MYGP digital wallet',
        biometricOnly: false,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );

      if (didAuthenticate) {
        return BiometricAuthOutcome(
          status: BiometricAuthStatus.authenticated,
          message: '$method authentication successful',
        );
      }
      return const BiometricAuthOutcome(
        status: BiometricAuthStatus.cancelled,
        message: 'Biometric authentication cancelled',
      );
    } on LocalAuthException catch (e) {
      return _mapLocalAuthException(e);
    } on PlatformException catch (e) {
      return BiometricAuthOutcome(
        status: BiometricAuthStatus.error,
        message: e.message ?? 'Biometric authentication failed (${e.code})',
      );
    } on MissingPluginException {
      return const BiometricAuthOutcome(
        status: BiometricAuthStatus.notAvailable,
        message: 'Biometric plugin unavailable on this platform.',
      );
    }
  }

  BiometricAuthOutcome _mapLocalAuthException(LocalAuthException e) {
    switch (e.code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.timeout:
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.cancelled,
          message: 'Biometric authentication cancelled',
        );
      case LocalAuthExceptionCode.noBiometricsEnrolled:
      case LocalAuthExceptionCode.noCredentialsSet:
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.notEnrolled,
          message:
              'No fingerprint, face lock, or screen lock set. Please enroll in Android Settings > Security.',
        );
      case LocalAuthExceptionCode.noBiometricHardware:
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
      case LocalAuthExceptionCode.uiUnavailable:
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.notAvailable,
          message:
              'Biometric hardware is currently unavailable on this device.',
        );
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.lockedOut,
          message:
              'Too many attempts. Biometrics locked; try again shortly or use OTP.',
        );
      case LocalAuthExceptionCode.authInProgress:
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.error,
          message: 'Authentication is already in progress.',
        );
      case LocalAuthExceptionCode.userRequestedFallback:
        return const BiometricAuthOutcome(
          status: BiometricAuthStatus.cancelled,
          message: 'Please continue with mobile number and OTP.',
        );
      case LocalAuthExceptionCode.deviceError:
      case LocalAuthExceptionCode.unknownError:
        return BiometricAuthOutcome(
          status: BiometricAuthStatus.error,
          message: e.description ?? 'Biometric authentication failed.',
        );
    }
  }
}
