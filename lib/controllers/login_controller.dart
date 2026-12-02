import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/app_integrations_config.dart';
import '../services/bd_telecom_helper.dart';
import '../services/biometric_auth_service.dart';
import '../services/mygp_backend_repository.dart';
import '../services/otp_gateway_service.dart';

class LoginState {
  const LoginState({
    this.phoneNumber = '',
    this.otpCode = '',
    this.otpLength = 4,
    this.otpProviderLabel = 'Sandbox Test OTP',
    this.otpDeliveryNotice,
    this.verificationId,
    this.resendToken,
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
  final int otpLength;
  final String otpProviderLabel;
  final String? otpDeliveryNotice;
  final String? verificationId;
  final int? resendToken;
  final bool isOtpSent;
  final bool isLoading;
  final String? errorMessage;
  final bool isLoggedIn;
  final bool isNewUser;
  final User? user;
  final BackendSessionData? sessionData;
  final BiometricCapability? biometricCapability;

  BdTelecomOperator? get detectedOperator =>
      BdTelecomHelper.detectOperator(phoneNumber);

  LoginState copyWith({
    String? phoneNumber,
    String? otpCode,
    int? otpLength,
    String? otpProviderLabel,
    String? otpDeliveryNotice,
    bool clearDeliveryNotice = false,
    String? verificationId,
    bool clearVerificationId = false,
    int? resendToken,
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
      otpLength: otpLength ?? this.otpLength,
      otpProviderLabel: otpProviderLabel ?? this.otpProviderLabel,
      otpDeliveryNotice: clearDeliveryNotice
          ? null
          : (otpDeliveryNotice ?? this.otpDeliveryNotice),
      verificationId: clearVerificationId
          ? null
          : (verificationId ?? this.verificationId),
      resendToken: resendToken ?? this.resendToken,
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
    OtpGatewayService? otpGateway,
    AppIntegrationsConfig? integrationsConfig,
  }) : _biometricService = biometricService ?? LocalBiometricAuthService(),
       _repository = repository ?? InMemoryBackendRepository(),
       _otpGateway = otpGateway ?? MultiProviderOtpGatewayService(),
       _config = integrationsConfig ?? AppIntegrationsConfig.instance {
    _syncProviderMetadata();
    _config.addListener(_onConfigChanged);
  }

  final Duration stepDelay;
  final BiometricAuthService _biometricService;
  final MyGpBackendRepository _repository;
  final OtpGatewayService _otpGateway;
  final AppIntegrationsConfig _config;
  LoginState _state = const LoginState();

  LoginState get state => _state;

  void _onConfigChanged() {
    _syncProviderMetadata();
    notifyListeners();
  }

  void _syncProviderMetadata() {
    final provider = _config.otpProvider;
    _state = _state.copyWith(
      otpLength: _state.isOtpSent ? _state.otpLength : provider.otpLength,
      otpProviderLabel: provider.displayName,
    );
  }

  @override
  void dispose() {
    _config.removeListener(_onConfigChanged);
    super.dispose();
  }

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
    final sanitized = BdTelecomHelper.sanitizeLocalPhone(newNumber);
    _state = _state.copyWith(phoneNumber: sanitized, clearError: true);
    notifyListeners();
  }

  void onOtpCodeChanged(String newOtp) {
    final digits = newOtp.replaceAll(RegExp(r'[^0-9]'), '');
    final maxLen = _state.otpLength;
    final sanitized =
        digits.length > maxLen ? digits.substring(0, maxLen) : digits;
    _state = _state.copyWith(otpCode: sanitized, clearError: true);
    notifyListeners();
  }

  void editPhoneNumber() {
    _state = _state.copyWith(
      isOtpSent: false,
      otpCode: '',
      otpLength: _config.otpProvider.otpLength,
      clearDeliveryNotice: true,
      clearVerificationId: true,
      clearError: true,
    );
    notifyListeners();
  }

  Future<void> sendOtp() async {
    final phone = _state.phoneNumber;
    if (phone.length != 11 || !phone.startsWith('01')) {
      _state = _state.copyWith(
        errorMessage:
            'Please enter a valid 11-digit BD number starting with 01',
      );
      notifyListeners();
      return;
    }

    final provider = _config.otpProvider;
    _state = _state.copyWith(
      isLoading: true,
      otpLength: provider.otpLength,
      otpProviderLabel: provider.displayName,
      clearError: true,
    );
    notifyListeners();

    if (stepDelay > Duration.zero && provider == OtpProviderMode.sandbox) {
      await Future<void>.delayed(stepDelay);
    }

    final result = await _otpGateway.sendOtp(
      phoneNumber: phone,
      provider: provider,
      apiKey: _config.smsApiKey,
      senderId: _config.smsSenderId,
      forceResendToken: _state.resendToken,
    );

    if (!result.success) {
      _state = _state.copyWith(
        isLoading: false,
        isOtpSent: false,
        errorMessage: result.message,
      );
      notifyListeners();
      return;
    }

    if (result.autoVerifiedCredential != null) {
      await _completeAutoPhoneAuth(result.autoVerifiedCredential!);
      return;
    }

    _state = _state.copyWith(
      isLoading: false,
      isOtpSent: true,
      otpLength: result.otpLength,
      otpDeliveryNotice: result.message,
      verificationId: result.verificationId,
      resendToken: result.resendToken,
    );
    notifyListeners();
  }

  Future<void> _completeAutoPhoneAuth(
    fb_auth.PhoneAuthCredential credential,
  ) async {
    final verifyResult = await _otpGateway.verifyOtp(
      phoneNumber: _state.phoneNumber,
      otpCode: _state.otpCode,
      provider: OtpProviderMode.firebasePhone,
      autoCredential: credential,
    );
    if (!verifyResult.success) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: verifyResult.message,
      );
      notifyListeners();
      return;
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
        errorMessage: 'Unable to sync Firebase profile after Phone Auth.',
      );
    }
    notifyListeners();
  }

  Future<void> verifyOtp() async {
    final otp = _state.otpCode;
    final expectedLen = _state.otpLength;
    if (otp.length < expectedLen) {
      _state = _state.copyWith(
        errorMessage: 'Please enter $expectedLen-digit OTP code',
      );
      notifyListeners();
      return;
    }

    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    final provider = _config.otpProvider;
    if (stepDelay > Duration.zero && provider == OtpProviderMode.sandbox) {
      await Future<void>.delayed(stepDelay);
    }

    final verifyResult = await _otpGateway.verifyOtp(
      phoneNumber: _state.phoneNumber,
      otpCode: otp,
      provider: provider,
      verificationId: _state.verificationId,
    );

    if (!verifyResult.success) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: verifyResult.message,
      );
      notifyListeners();
      return;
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
    _syncProviderMetadata();
    notifyListeners();
  }

  void logout() {
    unawaited(_repository.signOut());
    _state = const LoginState();
    _syncProviderMetadata();
    notifyListeners();
  }
}
