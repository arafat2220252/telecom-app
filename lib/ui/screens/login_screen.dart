import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/login_controller.dart';
import '../../services/biometric_auth_service.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.state,
    required this.onSelectAuthMode,
    required this.onFullNameChanged,
    required this.onEmailChanged,
    required this.onUserTypeChanged,
    required this.onPhoneNumberChanged,
    required this.onOtpCodeChanged,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onLoginSuccess,
    this.onBiometricAuth,
  });

  final LoginState state;
  final ValueChanged<AuthEntryMode> onSelectAuthMode;
  final ValueChanged<String> onFullNameChanged;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onUserTypeChanged;
  final ValueChanged<String> onPhoneNumberChanged;
  final ValueChanged<String> onOtpCodeChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onLoginSuccess;
  final Future<BiometricAuthOutcome> Function(String method)? onBiometricAuth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _currentLanguage = 'EN';
  bool _notifiedLogin = false;

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.state.fullName);
    _emailController = TextEditingController(text: widget.state.email);
    _phoneController = TextEditingController(text: widget.state.phoneNumber);

    if (widget.state.isLoggedIn) {
      _notifiedLogin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onLoginSuccess();
      });
    }
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_nameController.text != widget.state.fullName) {
      _nameController.value = TextEditingValue(
        text: widget.state.fullName,
        selection: TextSelection.collapsed(
          offset: widget.state.fullName.length,
        ),
      );
    }

    if (_emailController.text != widget.state.email) {
      _emailController.value = TextEditingValue(
        text: widget.state.email,
        selection: TextSelection.collapsed(
          offset: widget.state.email.length,
        ),
      );
    }

    if (_phoneController.text != widget.state.phoneNumber) {
      _phoneController.value = TextEditingValue(
        text: widget.state.phoneNumber,
        selection: TextSelection.collapsed(
          offset: widget.state.phoneNumber.length,
        ),
      );
    }

    if (widget.state.isLoggedIn && !_notifiedLogin) {
      _notifiedLogin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onLoginSuccess();
      });
    } else if (!widget.state.isLoggedIn) {
      _notifiedLogin = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _handleBiometricTap(String method) async {
    final handler = widget.onBiometricAuth;
    if (handler == null) {
      _showMessage('Biometric authentication service is not configured.');
      return;
    }

    final outcome = await handler(method);
    if (!mounted) return;

    if (outcome.isAuthenticated) {
      _showMessage(outcome.message);
      return;
    }

    if (outcome.status == BiometricAuthStatus.notEnrolled ||
        outcome.status == BiometricAuthStatus.notAvailable) {
      await showDialog<void>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: Text('$method Setup Required'),
          content: Text(
            '${outcome.message}\n\n'
            'Enroll Fingerprint or Screen Lock in Android Settings > Security, '
            'or continue with your mobile number and OTP.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    _showMessage(outcome.message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final uiState = widget.state;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 36,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _GpBrandHeader(
                      currentLanguage: _currentLanguage,
                      onLanguageToggle: (selectedLang) {
                        setState(() => _currentLanguage = selectedLang);
                        _showMessage('Language set to $selectedLang');
                      },
                    ),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: switch (uiState.authMode) {
                        AuthEntryMode.choose => _AuthChoiceView(
                            key: const ValueKey('auth_choose'),
                            onChooseLogin: () =>
                                widget.onSelectAuthMode(AuthEntryMode.login),
                            onChooseSignUp: () =>
                                widget.onSelectAuthMode(AuthEntryMode.signUp),
                          ),
                        AuthEntryMode.login => _LoginFormView(
                            key: const ValueKey('auth_login'),
                            uiState: uiState,
                            phoneController: _phoneController,
                            onPhoneNumberChanged: widget.onPhoneNumberChanged,
                            onOtpCodeChanged: widget.onOtpCodeChanged,
                            onSendOtp: widget.onSendOtp,
                            onVerifyOtp: widget.onVerifyOtp,
                            onResendOtp: () {
                              _showMessage(
                                'OTP resent to +880 ${uiState.phoneNumber}',
                              );
                              widget.onSendOtp();
                            },
                            onBackToOptions: () =>
                                widget.onSelectAuthMode(AuthEntryMode.choose),
                            onSwitchToSignUp: () =>
                                widget.onSelectAuthMode(AuthEntryMode.signUp),
                            onBiometricClick: _handleBiometricTap,
                          ),
                        AuthEntryMode.signUp => _SignUpFormView(
                            key: const ValueKey('auth_signup'),
                            uiState: uiState,
                            nameController: _nameController,
                            emailController: _emailController,
                            phoneController: _phoneController,
                            onFullNameChanged: widget.onFullNameChanged,
                            onEmailChanged: widget.onEmailChanged,
                            onUserTypeChanged: widget.onUserTypeChanged,
                            onPhoneNumberChanged: widget.onPhoneNumberChanged,
                            onOtpCodeChanged: widget.onOtpCodeChanged,
                            onSendOtp: widget.onSendOtp,
                            onVerifyOtp: widget.onVerifyOtp,
                            onResendOtp: () {
                              _showMessage(
                                'OTP resent to +880 ${uiState.phoneNumber}',
                              );
                              widget.onSendOtp();
                            },
                            onBackToOptions: () =>
                                widget.onSelectAuthMode(AuthEntryMode.choose),
                            onSwitchToLogin: () =>
                                widget.onSelectAuthMode(AuthEntryMode.login),
                          ),
                      },
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        'myGP  |  Grameenphone Companion',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AuthChoiceView extends StatelessWidget {
  const _AuthChoiceView({
    super.key,
    required this.onChooseLogin,
    required this.onChooseSignUp,
  });

  final VoidCallback onChooseLogin;
  final VoidCallback onChooseSignUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletGradientCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                child: Text(
                  'WELCOME TO MYGP',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Simple, calm control of your GP number.',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Check balance, explore offers, and customize Flexiplan in one clean space.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.80),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Choose how to continue',
          style: theme.textTheme.titleSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        WalletSurfaceCard(
          onTap: onChooseLogin,
          borderColor: scheme.primary.withValues(alpha: 0.35),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              WalletIconBadge(
                icon: Icons.login_rounded,
                tint: scheme.primary,
                size: 46,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Log In',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Sign in with your GP number, OTP, or biometrics',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        WalletSurfaceCard(
          onTap: onChooseSignUp,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const WalletIconBadge(
                icon: Icons.person_add_alt_1_rounded,
                tint: AppColors.gpGreenAccent,
                size: 46,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sign Up',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Create a new myGP account with your mobile number',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoginFormView extends StatelessWidget {
  const _LoginFormView({
    super.key,
    required this.uiState,
    required this.phoneController,
    required this.onPhoneNumberChanged,
    required this.onOtpCodeChanged,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onResendOtp,
    required this.onBackToOptions,
    required this.onSwitchToSignUp,
    required this.onBiometricClick,
  });

  final LoginState uiState;
  final TextEditingController phoneController;
  final ValueChanged<String> onPhoneNumberChanged;
  final ValueChanged<String> onOtpCodeChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onResendOtp;
  final VoidCallback onBackToOptions;
  final VoidCallback onSwitchToSignUp;
  final ValueChanged<String> onBiometricClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEnabled = uiState.isOtpSent
        ? uiState.otpCode.length == 4
        : uiState.phoneNumber.length >= 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AuthFormNavRow(
          onBack: onBackToOptions,
          badgeText: uiState.isOtpSent ? 'OTP VERIFICATION' : 'LOG IN',
        ),
        const SizedBox(height: 12),
        WalletSurfaceCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                uiState.isOtpSent ? 'Enter Verification Code' : 'Log In to myGP',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                uiState.isOtpSent
                    ? 'Enter the 4-digit OTP sent to +880 ${uiState.phoneNumber}'
                    : 'Sign in with your 11-digit Grameenphone number',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _MobileNumberInputField(
                controller: phoneController,
                onChanged: onPhoneNumberChanged,
                errorMessage: uiState.errorMessage,
                enabled: !uiState.isOtpSent,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: uiState.isOtpSent
                    ? Padding(
                        key: const ValueKey('login_otp_box'),
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          children: [
                            _OtpCodeInputRow(
                              otpCode: uiState.otpCode,
                              onOtpCodeChanged: onOtpCodeChanged,
                            ),
                            const SizedBox(height: 12),
                            _OtpTimerReadout(
                              isOtpSent: uiState.isOtpSent,
                              onResendClick: onResendOtp,
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
              _PrimaryAuthButton(
                text: uiState.isOtpSent
                    ? 'Verify & Log In'
                    : 'Continue with OTP',
                enabled: isEnabled,
                isLoading: uiState.isLoading,
                onTap: uiState.isOtpSent ? onVerifyOtp : onSendOtp,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _BiometricAuthRow(
          isBusy: uiState.isLoading,
          capability: uiState.biometricCapability,
          onBiometricClick: onBiometricClick,
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: onSwitchToSignUp,
            child: Text(
              'New to myGP? Create an account',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SignUpFormView extends StatelessWidget {
  const _SignUpFormView({
    super.key,
    required this.uiState,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.onFullNameChanged,
    required this.onEmailChanged,
    required this.onUserTypeChanged,
    required this.onPhoneNumberChanged,
    required this.onOtpCodeChanged,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onResendOtp,
    required this.onBackToOptions,
    required this.onSwitchToLogin,
  });

  final LoginState uiState;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final ValueChanged<String> onFullNameChanged;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onUserTypeChanged;
  final ValueChanged<String> onPhoneNumberChanged;
  final ValueChanged<String> onOtpCodeChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onResendOtp;
  final VoidCallback onBackToOptions;
  final VoidCallback onSwitchToLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEnabled = uiState.isOtpSent
        ? uiState.otpCode.length == 4
        : (uiState.fullName.trim().length >= 2 &&
            uiState.phoneNumber.length >= 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AuthFormNavRow(
          onBack: onBackToOptions,
          badgeText: uiState.isOtpSent ? 'VERIFY NUMBER' : 'SIGN UP',
        ),
        const SizedBox(height: 12),
        WalletSurfaceCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                uiState.isOtpSent
                    ? 'Verify Your Number'
                    : 'Create myGP Account',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                uiState.isOtpSent
                    ? 'Enter the 4-digit OTP sent to +880 ${uiState.phoneNumber}'
                    : 'Enter your details to register with myGP',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                enabled: !uiState.isOtpSent,
                onChanged: onFullNameChanged,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g. Arafat Hossain',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _MobileNumberInputField(
                controller: phoneController,
                onChanged: onPhoneNumberChanged,
                errorMessage: uiState.errorMessage,
                enabled: !uiState.isOtpSent,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                enabled: !uiState.isOtpSent,
                onChanged: onEmailChanged,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address (optional)',
                  hintText: 'name@example.com',
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: ['Prepaid', 'Postpaid'].map((mode) {
                  final selected = uiState.userType == mode;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(
                        mode,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selected ? scheme.onPrimary : null,
                        ),
                      ),
                      selected: selected,
                      selectedColor: scheme.primary,
                      onSelected: uiState.isOtpSent
                          ? null
                          : (_) => onUserTypeChanged(mode),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }).toList(),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: uiState.isOtpSent
                    ? Padding(
                        key: const ValueKey('signup_otp_box'),
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          children: [
                            _OtpCodeInputRow(
                              otpCode: uiState.otpCode,
                              onOtpCodeChanged: onOtpCodeChanged,
                            ),
                            const SizedBox(height: 12),
                            _OtpTimerReadout(
                              isOtpSent: uiState.isOtpSent,
                              onResendClick: onResendOtp,
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
              _PrimaryAuthButton(
                text: uiState.isOtpSent
                    ? 'Create Account'
                    : 'Send Verification OTP',
                enabled: isEnabled,
                isLoading: uiState.isLoading,
                onTap: uiState.isOtpSent ? onVerifyOtp : onSendOtp,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: onSwitchToLogin,
            child: Text(
              'Already have an account? Log In',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthFormNavRow extends StatelessWidget {
  const _AuthFormNavRow({
    required this.onBack,
    required this.badgeText,
  });

  final VoidCallback onBack;
  final String badgeText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 15),
          label: const Text('Back'),
          style: TextButton.styleFrom(
            foregroundColor: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: scheme.primaryContainer,
          ),
          child: Text(
            badgeText,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class _GpBrandHeader extends StatelessWidget {
  const _GpBrandHeader({
    required this.currentLanguage,
    required this.onLanguageToggle,
  });

  final String currentLanguage;
  final ValueChanged<String> onLanguageToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary,
              ),
              alignment: Alignment.center,
              child: Text(
                'GP',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'myGP',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  'Grameenphone Companion',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: scheme.surface,
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: ['EN', 'BN'].map((lang) {
              final selected = currentLanguage == lang;
              return GestureDetector(
                onTap: () => onLanguageToggle(lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: selected ? scheme.primary : Colors.transparent,
                  ),
                  child: Text(
                    lang,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _BdFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF2D6A52),
    );
    canvas.drawCircle(
      Offset(size.width * 0.45, size.height * 0.5),
      size.height * 0.28,
      Paint()..color = const Color(0xFFC95151),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MobileNumberInputField extends StatelessWidget {
  const _MobileNumberInputField({
    required this.controller,
    required this.onChanged,
    required this.errorMessage,
    required this.enabled,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorMessage;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return TextField(
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      decoration: InputDecoration(
        labelText: 'Mobile Number',
        hintText: '017XXXXXXXX',
        helperText: errorMessage == null
            ? 'Enter 11-digit GP number (e.g. 017XXXXXXXX)'
            : null,
        errorText: errorMessage,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 24,
                  height: 16,
                  child: CustomPaint(painter: _BdFlagPainter()),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '+880',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: 20,
                color: scheme.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpCodeInputRow extends StatefulWidget {
  const _OtpCodeInputRow({
    required this.otpCode,
    required this.onOtpCodeChanged,
  });

  final String otpCode;
  final ValueChanged<String> onOtpCodeChanged;

  @override
  State<_OtpCodeInputRow> createState() => _OtpCodeInputRowState();
}

class _OtpCodeInputRowState extends State<_OtpCodeInputRow> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.otpCode);
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _OtpCodeInputRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.otpCode) {
      _controller.value = TextEditingValue(
        text: widget.otpCode,
        selection: TextSelection.collapsed(offset: widget.otpCode.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 1,
          height: 1,
          child: Opacity(
            opacity: 0.01,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              showCursor: false,
              enableInteractiveSelection: false,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              onChanged: widget.onOtpCodeChanged,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _focusNode.requestFocus(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final digit =
                  index < widget.otpCode.length ? widget.otpCode[index] : '';
              final isFocused = (widget.otpCode.length == index) ||
                  (widget.otpCode.length == 4 && index == 3);

              return Container(
                width: 56,
                height: 58,
                margin: EdgeInsets.only(right: index < 3 ? 12 : 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isFocused ? scheme.primary : scheme.outlineVariant,
                    width: isFocused ? 2 : 1,
                  ),
                ),
                child: Text(
                  digit,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _OtpTimerReadout extends StatefulWidget {
  const _OtpTimerReadout({
    required this.isOtpSent,
    required this.onResendClick,
  });

  final bool isOtpSent;
  final VoidCallback onResendClick;

  @override
  State<_OtpTimerReadout> createState() => _OtpTimerReadoutState();
}

class _OtpTimerReadoutState extends State<_OtpTimerReadout> {
  int _timerSeconds = 119;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _OtpTimerReadout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isOtpSent && widget.isOtpSent) {
      _timerSeconds = 119;
      _startIfNeeded();
    } else if (!widget.isOtpSent) {
      _timer?.cancel();
    }
  }

  void _startIfNeeded() {
    _timer?.cancel();
    if (!widget.isOtpSent) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mins = (_timerSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_timerSeconds % 60).toString().padLeft(2, '0');

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _timerSeconds > 0
          ? [
              Text(
                'Resend OTP in ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '$mins:$secs',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: scheme.primary,
                ),
              ),
            ]
          : [
              TextButton(
                onPressed: () {
                  setState(() => _timerSeconds = 119);
                  _startIfNeeded();
                  widget.onResendClick();
                },
                child: Text(
                  'Resend OTP Code',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
    );
  }
}

class _PrimaryAuthButton extends StatelessWidget {
  const _PrimaryAuthButton({
    required this.text,
    required this.onTap,
    required this.enabled,
    required this.isLoading,
  });

  final String text;
  final VoidCallback onTap;
  final bool enabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: (enabled && !isLoading) ? onTap : null,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: scheme.onPrimary,
                  strokeWidth: 2.4,
                ),
              )
            : Text(
                text,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? scheme.onPrimary
                      : scheme.onSurface.withValues(alpha: 0.38),
                ),
              ),
      ),
    );
  }
}

class _BiometricAuthRow extends StatelessWidget {
  const _BiometricAuthRow({
    required this.isBusy,
    required this.capability,
    required this.onBiometricClick,
  });

  final bool isBusy;
  final BiometricCapability? capability;
  final ValueChanged<String> onBiometricClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasAny = capability?.hasAnyEnrolled ?? false;
    final isSupported = capability?.isDeviceSupported ?? false;
    final headerLabel = hasAny
        ? '  Or Biometric Sign In (Ready)  '
        : isSupported
            ? '  Or Biometric / Device Lock  '
            : '  Or Biometric Sign In  ';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            Text(
              headerLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            Expanded(
              child: Divider(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WalletSurfaceCard(
                onTap: isBusy ? null : () => onBiometricClick('Fingerprint'),
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    WalletIconBadge(
                      icon: Icons.fingerprint_rounded,
                      tint: scheme.primary,
                      size: 34,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Fingerprint',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WalletSurfaceCard(
                onTap: isBusy ? null : () => onBiometricClick('Face ID'),
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const WalletIconBadge(
                      icon: Icons.face_rounded,
                      tint: AppColors.gpGreenAccent,
                      size: 34,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Face ID',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
