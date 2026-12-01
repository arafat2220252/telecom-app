import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/biometric_auth_service.dart';

enum AuthEntryMode {
  choose,
  login,
  signUp,
}

class LoginState {
  const LoginState({
    this.authMode = AuthEntryMode.choose,
    this.fullName = '',
    this.email = '',
    this.userType = 'Prepaid',
    this.phoneNumber = '',
    this.otpCode = '',
    this.isOtpSent = false,
    this.isLoading = false,
    this.errorMessage,
    this.isLoggedIn = false,
    this.user,
    this.biometricCapability,
  });

  final AuthEntryMode authMode;
  final String fullName;
  final String email;
  final String userType;
  final String phoneNumber;
  final String otpCode;
  final bool isOtpSent;
  final bool isLoading;
  final String? errorMessage;
  final bool isLoggedIn;
  final User? user;
  final BiometricCapability? biometricCapability;

  LoginState copyWith({
    AuthEntryMode? authMode,
    String? fullName,
    String? email,
    String? userType,
    String? phoneNumber,
    String? otpCode,
    bool? isOtpSent,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isLoggedIn,
    User? user,
    bool clearUser = false,
    BiometricCapability? biometricCapability,
  }) {
    return LoginState(
      authMode: authMode ?? this.authMode,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otpCode: otpCode ?? this.otpCode,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      user: clearUser ? null : (user ?? this.user),
      biometricCapability: biometricCapability ?? this.biometricCapability,
    );
  }
}

class LoginController extends ChangeNotifier {
  LoginController({
    this.stepDelay = const Duration(milliseconds: 800),
    BiometricAuthService? biometricService,
  }) : _biometricService = biometricService ?? LocalBiometricAuthService();

  final Duration stepDelay;
  final BiometricAuthService _biometricService;
  LoginState _state = const LoginState();

  LoginState get state => _state;

  Future<BiometricCapability> checkBiometrics() async {
    final capability = await _biometricService.checkCapability();
    _state = _state.copyWith(biometricCapability: capability);
    notifyListeners();
    return capability;
  }

  void selectAuthMode(AuthEntryMode mode) {
    _state = _state.copyWith(
      authMode: mode,
      otpCode: '',
      isOtpSent: false,
      clearError: true,
    );
    notifyListeners();
  }

  void onFullNameChanged(String name) {
    _state = _state.copyWith(fullName: name, clearError: true);
    notifyListeners();
  }

  void onEmailChanged(String email) {
    _state = _state.copyWith(email: email, clearError: true);
    notifyListeners();
  }

  void onUserTypeChanged(String userType) {
    _state = _state.copyWith(userType: userType, clearError: true);
    notifyListeners();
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

  Future<void> sendOtp() async {
    if (_state.authMode == AuthEntryMode.signUp) {
      final cleanName = _state.fullName.trim();
      final cleanEmail = _state.email.trim();
      if (cleanName.length < 2) {
        _state = _state.copyWith(
          errorMessage: 'Please enter your full name (at least 2 characters)',
        );
        notifyListeners();
        return;
      }
      if (cleanEmail.isNotEmpty &&
          (!cleanEmail.contains('@') || !cleanEmail.contains('.'))) {
        _state = _state.copyWith(
          errorMessage: 'Please enter a valid email address',
        );
        notifyListeners();
        return;
      }
    }

    final phone = _state.phoneNumber;
    if (phone.length < 11) {
      _state = _state.copyWith(
        errorMessage: 'Please enter a valid 11-digit mobile number',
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

    if (otp == '1234' || otp.length == 4) {
      final isSignUp = _state.authMode == AuthEntryMode.signUp;
      final cleanName = _state.fullName.trim();
      final cleanEmail = _state.email.trim();
      final user = User(
        phoneNumber: _state.phoneNumber,
        name: (isSignUp && cleanName.isNotEmpty) ? cleanName : 'GP Customer',
        email: isSignUp ? cleanEmail : '',
        userType: isSignUp ? _state.userType : 'Prepaid',
        starStatus: isSignUp ? 'Silver Star' : 'Platinum Star',
        gpPoints: isSignUp ? 500 : 1250,
        profileCompleted:
            isSignUp && cleanName.isNotEmpty && cleanEmail.contains('@'),
      );
      _state = _state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        user: user,
      );
    } else {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid OTP code. Please try again.',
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
      final phone = _state.phoneNumber.length == 11
          ? _state.phoneNumber
          : '01712345678';
      final user = User(
        phoneNumber: phone,
        name: 'Arafat Hossain',
        userType: 'Prepaid',
        starStatus: 'Platinum Star',
        gpPoints: 1250,
      );
      _state = _state.copyWith(
        phoneNumber: phone,
        isLoading: false,
        isLoggedIn: true,
        user: user,
        clearError: true,
      );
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
    _state = const LoginState();
    notifyListeners();
  }
}
