import 'package:flutter/foundation.dart';
import '../models/user.dart';

class LoginState {
  const LoginState({
    this.phoneNumber = '',
    this.otpCode = '',
    this.isOtpSent = false,
    this.isLoading = false,
    this.errorMessage,
    this.isLoggedIn = false,
    this.user,
  });

  final String phoneNumber;
  final String otpCode;
  final bool isOtpSent;
  final bool isLoading;
  final String? errorMessage;
  final bool isLoggedIn;
  final User? user;

  LoginState copyWith({
    String? phoneNumber,
    String? otpCode,
    bool? isOtpSent,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isLoggedIn,
    User? user,
    bool clearUser = false,
  }) {
    return LoginState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otpCode: otpCode ?? this.otpCode,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      user: clearUser ? null : (user ?? this.user),
    );
  }
}

class LoginController extends ChangeNotifier {
  LoginController({
    this.stepDelay = const Duration(milliseconds: 800),
  });

  final Duration stepDelay;
  LoginState _state = const LoginState();

  LoginState get state => _state;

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
      final dummyUser = User(
        phoneNumber: _state.phoneNumber,
        name: 'GP Customer',
        userType: 'Prepaid',
        starStatus: 'Platinum Star',
        gpPoints: 1250,
      );
      _state = _state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        user: dummyUser,
      );
    } else {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid OTP code. Try 1234',
      );
    }
    notifyListeners();
  }

  Future<void> quickLogin(String phoneNumber) async {
    final digits = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final sanitized = digits.length > 11 ? digits.substring(0, 11) : digits;
    _state = _state.copyWith(phoneNumber: sanitized, clearError: true);
    notifyListeners();
    await sendOtp();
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
