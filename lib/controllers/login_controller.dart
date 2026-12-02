import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/biometric_auth_service.dart';
import '../services/mygp_backend_repository.dart';

class LoginState {
  const LoginState({
    this.phoneNumber = '',
    this.otpCode = '',
    this.isOtpSent = false,
    this.isLoading = false,
    this.errorMessage,
    this.isLoggedIn = false,
    this.isNewUser = false,
    this.user,
    this.sessionData,
    this.biometricCapability,
  });

  final String phoneNumber;
  final String otpCode;
  final bool isOtpSent;
  final bool isLoading;
  final String? errorMessage;
  final bool isLoggedIn;
  final bool isNewUser;
  final User? user;
  final BackendSessionData? sessionData;
  final BiometricCapability? biometricCapability;

  LoginState copyWith({
    String? phoneNumber,
    String? otpCode,
    bool? isOtpSent,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isLoggedIn,
    bool? isNewUser,
    User? user,
    bool clearUser = false,
    BackendSessionData? sessionData,
    bool clearSessionData = false,
    BiometricCapability? biometricCapability,
  }) {
    return LoginState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otpCode: otpCode ?? this.otpCode,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isNewUser: isNewUser ?? this.isNewUser,
      user: clearUser ? null : (user ?? this.user),
      sessionData: clearSessionData ? null : (sessionData ?? this.sessionData),
      biometricCapability: biometricCapability ?? this.biometricCapability,
    );
  }
}

class LoginController extends ChangeNotifier {
  LoginController({
    this.stepDelay = const Duration(milliseconds: 800),
    BiometricAuthService? biometricService,
    MyGpBackendRepository? repository,
  }) : _biometricService = biometricService ?? LocalBiometricAuthService(),
       _repository = repository ?? InMemoryBackendRepository();

  final Duration stepDelay;
  final BiometricAuthService _biometricService;
  final MyGpBackendRepository _repository;
  LoginState _state = const LoginState();

  LoginState get state => _state;

  Future<BiometricCapability> checkBiometrics() async {
    final capability = await _biometricService.checkCapability();
    _state = _state.copyWith(biometricCapability: capability);
    notifyListeners();
    return capability;
  }

  Future<void> restoreExistingSession() async {
    try {
      final session = await _repository.fetchCurrentSession();
      if (session != null) {
        _state = _state.copyWith(
          phoneNumber: session.user.phoneNumber,
          isLoggedIn: true,
          isNewUser: session.isNewUser,
          user: session.user,
          sessionData: session,
          clearError: true,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[MYGP Firebase] Session restore skipped: $e');
    }
  }

  void onPhoneNumberChanged(String newNumber) {
    final digits = newNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final sanitized = digits.length > 11 ? digits.substring(0, 11) : digits;
    _state = _state.copyWith(phoneNumber: sanitized, clearError: true);
    notifyListeners();
  }

  void onOtpCodeChanged(String newOtp) {
    final digits = newOtp.replaceAll(RegExp(r'[^0-9]'), '');
    final sanitized = digits.length > 4 ? digits.substring(0, 4) : digits;
    _state = _state.copyWith(otpCode: sanitized, clearError: true);
    notifyListeners();
  }

  void editPhoneNumber() {
    _state = _state.copyWith(
      isOtpSent: false,
      otpCode: '',
      clearError: true,
    );
    notifyListeners();
  }

  Future<void> sendOtp() async {
    final phone = _state.phoneNumber;
    if (phone.length != 11 || !phone.startsWith('01')) {
      _state = _state.copyWith(
        errorMessage: 'Please enter a valid 11-digit GP number starting with 01',
      );
      notifyListeners();
      return;
    }

    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    if (stepDelay > Duration.zero) {
      await Future<void>.delayed(stepDelay);
    }

    _state = _state.copyWith(
      isLoading: false,
      isOtpSent: true,
    );
    notifyListeners();
  }

  Future<void> verifyOtp() async {
    final otp = _state.otpCode;
    if (otp.length < 4) {
      _state = _state.copyWith(
        errorMessage: 'Please enter 4-digit OTP code',
      );
      notifyListeners();
      return;
    }

    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    if (stepDelay > Duration.zero) {
      await Future<void>.delayed(stepDelay);
    }

    try {
      final session = await _repository.authenticateWithPhone(
        _state.phoneNumber,
      );
      _state = _state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        isNewUser: session.isNewUser,
        user: session.user,
        sessionData: session,
      );
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to connect to Firebase backend. Please retry.',
      );
    }
    notifyListeners();
  }

  Future<BiometricAuthOutcome> authenticateWithBiometric(String method) async {
    if (_state.isLoading) {
      return const BiometricAuthOutcome(
        status: BiometricAuthStatus.error,
        message: 'Authentication is already in progress.',
      );
    }

    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    final outcome = await _biometricService.authenticate(method: method);
    if (outcome.isAuthenticated) {
      try {
        final session = await _repository.authenticateForBiometric(
          _state.phoneNumber,
        );
        _state = _state.copyWith(
          phoneNumber: session.user.phoneNumber,
          isLoading: false,
          isLoggedIn: true,
          isNewUser: session.isNewUser,
          user: session.user,
          sessionData: session,
          clearError: true,
        );
      } catch (e) {
        _state = _state.copyWith(
          isLoading: false,
          errorMessage: 'Firebase biometric sync failed. Please retry.',
        );
      }
    } else {
      _state = _state.copyWith(isLoading: false);
    }
    notifyListeners();
    return outcome;
  }

  void resetState() {
    _state = const LoginState();
    notifyListeners();
  }

  void logout() {
    unawaited(_repository.signOut());
    _state = const LoginState();
    notifyListeners();
  }
}
