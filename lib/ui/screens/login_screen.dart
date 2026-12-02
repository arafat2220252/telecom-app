import 'dart:async';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/login_controller.dart';
import '../../services/app_integrations_config.dart';
import '../../services/bd_telecom_helper.dart';
import '../../services/biometric_auth_service.dart';
import '../../theme/app_theme.dart';
import '../components/integrations_settings_sheet.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.state,
    required this.onPhoneNumberChanged,
    required this.onOtpCodeChanged,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onEditPhoneNumber,
    required this.onLoginSuccess,
    this.onToggleThemeMode,
    this.onBiometricAuth,
  });

  final LoginState state;
  final ValueChanged<String> onPhoneNumberChanged;
  final ValueChanged<String> onOtpCodeChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onEditPhoneNumber;
  final VoidCallback onLoginSuccess;
  final VoidCallback? onToggleThemeMode;
  final Future<BiometricAuthOutcome> Function(String method)? onBiometricAuth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _currentLanguage = 'EN';
  String? _inlineNotice;
  bool _noticeIsWarning = false;
  bool _notifiedLogin = false;

  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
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
    _phoneController.dispose();
    super.dispose();
  }

  void _setInlineNotice(String msg, {bool isWarning = false}) {
    setState(() {
      _inlineNotice = msg;
      _noticeIsWarning = isWarning;
    });
  }

  Future<void> _handleBiometricTap(String method) async {
    final handler = widget.onBiometricAuth;
    if (handler == null) {
      _setInlineNotice(
        'Biometric authentication service is not configured.',
        isWarning: true,
      );
      return;
    }

    final outcome = await handler(method);
    if (!mounted) return;

    if (outcome.isAuthenticated) {
      _setInlineNotice(outcome.message);
      return;
    }

    if (outcome.status == BiometricAuthStatus.notEnrolled ||
        outcome.status == BiometricAuthStatus.notAvailable) {
      _setInlineNotice(
        '$method setup required: ${outcome.message} Enroll biometrics in device Settings or sign in with your mobile number and OTP.',
        isWarning: true,
      );
      return;
    }

    _setInlineNotice(outcome.message, isWarning: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final uiState = widget.state;
    final detectedOp = uiState.detectedOperator;
    final isPhoneValid = uiState.phoneNumber.length == 11;
    final expectedOtpLen = uiState.otpLength;
    final isEnabled = uiState.isOtpSent
        ? uiState.otpCode.length >= expectedOtpLen
        : isPhoneValid;
    final activeOtpProvider = AppIntegrationsConfig.instance.otpProvider;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Diagonal split backdrop matching reference layout in MYGP theme colors
          Positioned.fill(
            child: CustomPaint(
              painter: _DiagonalSplitBackdropPainter(
                isDark: isDark,
                topColor: isDark
                    ? Colors.transparent
                    : const Color(0xFFFAFAFC),
                bottomStartColor: isDark
                    ? AppColors.walletNavyMid.withValues(alpha: 0.48)
                    : AppColors.gpPrimaryLight,
                bottomEndColor: isDark
                    ? AppColors.gpCyanDark.withValues(alpha: 0.62)
                    : AppColors.walletNavyDeep,
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 32,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top corner bar: small dark mode toggle (left), OTP gateway + language (right)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SmallCornerThemeToggle(
                              isDark: isDark,
                              onTap: widget.onToggleThemeMode ?? () {},
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  key: const Key('login_otp_gateway_button'),
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => showIntegrationsSettingsSheet(
                                    context,
                                    initialSection: SettingsFocusSection.otp,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: scheme.outlineVariant
                                            .withValues(alpha: 0.8),
                                      ),
                                      color: scheme.surface.withValues(
                                        alpha: isDark ? 0.82 : 0.94,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          CupertinoIcons.antenna_radiowaves_left_right,
                                          size: 13,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          activeOtpProvider.shortLabel,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _LanguagePillToggle(
                                  currentLanguage: _currentLanguage,
                                  onToggle: (selectedLang) {
                                    setState(
                                        () => _currentLanguage = selectedLang);
                                    _setInlineNotice(
                                        'Language set to $selectedLang');
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Centered modern MYGP logo mark + MYGP title (no Welcome)
                        Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 18),
                          child: Column(
                            children: [
                              const _ModernMyGpSquareLogo(),
                              const SizedBox(height: 16),
                              Text(
                                'MYGP',
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontSize: 31,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                uiState.isOtpSent
                                    ? 'Enter the $expectedOtpLen-digit OTP sent to +880 ${uiState.phoneNumber}'
                                    : 'Sign in with any BD operator (GP, Robi, Airtel, BL, Teletalk)',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Clean minimal underline auth form over crisp translucent surface
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: isDark
                                ? AppColors.gpSurfaceDark
                                    .withValues(alpha: 0.88)
                                : Colors.white.withValues(alpha: 0.96),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.12)
                                  : Colors.black.withValues(alpha: 0.06),
                              width: 1,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.10),
                                      blurRadius: 22,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _UnderlinePhoneField(
                                controller: _phoneController,
                                onChanged: widget.onPhoneNumberChanged,
                                errorMessage: uiState.errorMessage,
                                enabled: !uiState.isOtpSent,
                                isValid: isPhoneValid,
                                detectedOperator: detectedOp,
                              ),
                              if (uiState.otpDeliveryNotice != null &&
                                  uiState.isOtpSent) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppColors.gpGreenAccent
                                        .withValues(alpha: 0.12),
                                    border: Border.all(
                                      color: AppColors.gpGreenAccent
                                          .withValues(alpha: 0.32),
                                    ),
                                  ),
                                  child: Text(
                                    uiState.otpDeliveryNotice!,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: uiState.isOtpSent
                                    ? Padding(
                                        key: const ValueKey('unified_otp_box'),
                                        padding: const EdgeInsets.only(top: 18),
                                        child: Column(
                                          children: [
                                            _OtpCodeInputRow(
                                              otpCode: uiState.otpCode,
                                              otpLength: expectedOtpLen,
                                              onOtpCodeChanged:
                                                  widget.onOtpCodeChanged,
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                TextButton(
                                                  onPressed:
                                                      widget.onEditPhoneNumber,
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    minimumSize:
                                                        const Size(0, 30),
                                                  ),
                                                  child: const Text(
                                                    'Change number',
                                                  ),
                                                ),
                                                _OtpTimerReadout(
                                                  isOtpSent: uiState.isOtpSent,
                                                  onResendClick: () {
                                                    _setInlineNotice(
                                                      'New OTP sent to +880 ${uiState.phoneNumber}',
                                                    );
                                                    widget.onSendOtp();
                                                  },
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                              if (_inlineNotice != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  key: const Key('login_inline_notice'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: (_noticeIsWarning
                                              ? AppColors.gpOrangeAccent
                                              : scheme.primary)
                                          .withValues(alpha: 0.35),
                                    ),
                                    color: _noticeIsWarning
                                        ? AppColors.gpOrangeAccent
                                            .withValues(alpha: 0.14)
                                        : scheme.primaryContainer,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _noticeIsWarning
                                            ? CupertinoIcons
                                                .exclamationmark_circle
                                            : CupertinoIcons.checkmark_seal,
                                        size: 14,
                                        color: _noticeIsWarning
                                            ? AppColors.gpOrangeAccent
                                            : scheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _inlineNotice!,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            fontSize: 11.5,
                                            color: scheme.onSurface,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              // Dark primary LOGIN / OTP button matching screenshot
                              _PrimaryLoginButton(
                                text: uiState.isOtpSent
                                    ? 'VERIFY & LOG IN'
                                    : 'LOG IN / SIGN UP',
                                enabled: isEnabled,
                                isLoading: uiState.isLoading,
                                onTap: uiState.isOtpSent
                                    ? widget.onVerifyOtp
                                    : widget.onSendOtp,
                              ),
                              const SizedBox(height: 10),
                              // Subtle secondary action bar matching reference layout
                              _SecondaryAccentButton(
                                label: uiState.isOtpSent
                                    ? 'Switch OTP Gateway (${activeOtpProvider.shortLabel})'
                                    : 'Configure Real BD OTP Gateway',
                                onTap: () => showIntegrationsSettingsSheet(
                                  context,
                                  initialSection: SettingsFocusSection.otp,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Compact, smaller biometric icons over the bottom split field
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: Column(
                            children: [
                              _CompactBiometricRow(
                                isBusy: uiState.isLoading,
                                isDark: isDark,
                                capability: uiState.biometricCapability,
                                onBiometricClick: _handleBiometricTap,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Grameenphone Digital Companion',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagonalSplitBackdropPainter extends CustomPainter {
  const _DiagonalSplitBackdropPainter({
    required this.isDark,
    required this.topColor,
    required this.bottomStartColor,
    required this.bottomEndColor,
  });

  final bool isDark;
  final Color topColor;
  final Color bottomStartColor;
  final Color bottomEndColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (!isDark && topColor != Colors.transparent) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = topColor,
      );
    }

    // Crisp diagonal split from mid-left to upper-mid-right matching reference
    final diagonalPath = Path()
      ..moveTo(0, size.height * 0.61)
      ..lineTo(size.width, size.height * 0.42)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      diagonalPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bottomStartColor, bottomEndColor],
        ).createShader(Offset.zero & size),
    );

    // Subtle crisp diagonal edge highlight
    canvas.drawLine(
      Offset(0, size.height * 0.61),
      Offset(size.width, size.height * 0.42),
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.14 : 0.35)
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _DiagonalSplitBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomStartColor != bottomStartColor;
}

class _ModernMyGpSquareLogo extends StatelessWidget {
  const _ModernMyGpSquareLogo();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  AppColors.gpPrimaryDark,
                  AppColors.gpCyanPrimary,
                ]
              : const [
                  AppColors.gpPrimaryLight,
                  AppColors.walletNavyDeep,
                ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: isDark ? 0.24 : 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppColors.gpPrimaryDark : AppColors.gpPrimaryLight)
                .withValues(alpha: 0.32),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _MyGpEmblemPainter(),
      ),
    );
  }
}

class _MyGpEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Long subtle diagonal cast shadow inside logo tile (inspired by reference)
    final shadowPath = Path()
      ..moveTo(w * 0.30, h * 0.68)
      ..lineTo(w * 0.72, h * 0.32)
      ..lineTo(w, h * 0.60)
      ..lineTo(w, h)
      ..lineTo(w * 0.62, h)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    // Sleek geometric 5G signal prism + core node
    final outerLoop = Path()
      ..moveTo(w * 0.25, h * 0.50)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.75, h * 0.50)
      ..lineTo(w * 0.50, h * 0.78)
      ..close();
    canvas.drawPath(
      outerLoop,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round,
    );

    // Inner dynamic wing chevron
    final wing = Path()
      ..moveTo(w * 0.38, h * 0.50)
      ..lineTo(w * 0.54, h * 0.36)
      ..lineTo(w * 0.64, h * 0.50)
      ..lineTo(w * 0.50, h * 0.64)
      ..close();
    canvas.drawPath(wing, Paint()..color = Colors.white);

    // Crisp signal wave arc top-right
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.50),
        width: w * 0.74,
        height: h * 0.74,
      ),
      -math.pi * 0.35,
      math.pi * 0.45,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SmallCornerThemeToggle extends StatelessWidget {
  const _SmallCornerThemeToggle({
    required this.isDark,
    required this.onTap,
  });

  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
      child: InkWell(
        key: const Key('login_theme_toggle_button'),
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.8),
              width: 0.9,
            ),
            color: scheme.surface.withValues(alpha: isDark ? 0.82 : 0.94),
          ),
          alignment: Alignment.center,
          child: Icon(
            isDark ? CupertinoIcons.sun_max_fill : CupertinoIcons.moon_fill,
            size: 14,
            color: isDark ? AppColors.walletGoldAccent : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _LanguagePillToggle extends StatelessWidget {
  const _LanguagePillToggle({
    required this.currentLanguage,
    required this.onToggle,
  });

  final String currentLanguage;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
        color: scheme.surface.withValues(alpha: isDark ? 0.82 : 0.94),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['EN', 'BN'].map((lang) {
          final selected = currentLanguage == lang;
          return GestureDetector(
            onTap: () => onToggle(lang),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: selected ? scheme.primary : Colors.transparent,
              ),
              child: Text(
                lang,
                style: theme.textTheme.labelSmall?.copyWith(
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

class _UnderlinePhoneField extends StatelessWidget {
  const _UnderlinePhoneField({
    required this.controller,
    required this.onChanged,
    required this.errorMessage,
    required this.enabled,
    required this.isValid,
    this.detectedOperator,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorMessage;
  final bool enabled;
  final bool isValid;
  final BdTelecomOperator? detectedOperator;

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
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      decoration: InputDecoration(
        labelText: 'Mobile Number',
        hintText: '01XXXXXXXXX',
        errorText: errorMessage,
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.85),
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: scheme.primary,
            width: 1.8,
          ),
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 20,
                  height: 14,
                  child: CustomPaint(painter: _BdFlagPainter()),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '+880',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (detectedOperator != null)
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: detectedOperator!.color.withValues(alpha: 0.14),
                  border: Border.all(
                    color: detectedOperator!.color.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  detectedOperator!.shortCode,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: detectedOperator!.color,
                  ),
                ),
              ),
            Icon(
              CupertinoIcons.check_mark,
              size: 16,
              color: isValid
                  ? AppColors.gpGreenAccent
                  : scheme.onSurfaceVariant.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpCodeInputRow extends StatefulWidget {
  const _OtpCodeInputRow({
    required this.otpCode,
    required this.otpLength,
    required this.onOtpCodeChanged,
  });

  final String otpCode;
  final int otpLength;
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
    final boxWidth = widget.otpLength > 4 ? 36.0 : 48.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 1,
          height: 1,
          child: Opacity(
            opacity: 0.01,
            child: TextField(
              key: const Key('otp_hidden_input'),
              controller: _controller,
              focusNode: _focusNode,
              showCursor: false,
              enableInteractiveSelection: false,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.otpLength),
              ],
              onChanged: widget.onOtpCodeChanged,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _focusNode.requestFocus(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.otpLength, (index) {
              final digit =
                  index < widget.otpCode.length ? widget.otpCode[index] : '';
              final isFocused = (widget.otpCode.length == index) ||
                  (widget.otpCode.length == widget.otpLength &&
                      index == widget.otpLength - 1);

              return Container(
                width: boxWidth,
                height: 48,
                margin: EdgeInsets.only(
                  right: index < widget.otpLength - 1 ? 8 : 0,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color:
                          isFocused ? scheme.primary : scheme.outlineVariant,
                      width: isFocused ? 2.2 : 1.2,
                    ),
                  ),
                ),
                child: Text(
                  digit,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

    return _timerSeconds > 0
        ? Text(
            'Resend in $mins:$secs',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          )
        : TextButton(
            onPressed: () {
              setState(() => _timerSeconds = 119);
              _startIfNeeded();
              widget.onResendClick();
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 30),
            ),
            child: Text(
              'Resend OTP',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: scheme.primary,
              ),
            ),
          );
  }
}

class _PrimaryLoginButton extends StatelessWidget {
  const _PrimaryLoginButton({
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
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFFF5F5F7) : const Color(0xFF23252A);
    final fgColor = isDark ? const Color(0xFF141518) : Colors.white;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: (enabled && !isLoading) ? onTap : null,
        style: FilledButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          disabledBackgroundColor: bgColor.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: fgColor,
                  strokeWidth: 2.2,
                ),
              )
            : Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: enabled ? fgColor : fgColor.withValues(alpha: 0.55),
                ),
              ),
      ),
    );
  }
}

class _SecondaryAccentButton extends StatelessWidget {
  const _SecondaryAccentButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            colors: isDark
                ? [
                    AppColors.gpPrimaryDark.withValues(alpha: 0.28),
                    AppColors.gpCyanPrimary.withValues(alpha: 0.32),
                  ]
                : const [
                    AppColors.gpPrimaryLight,
                    AppColors.gpCyanPrimary,
                  ],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _CompactBiometricRow extends StatelessWidget {
  const _CompactBiometricRow({
    required this.isBusy,
    required this.isDark,
    required this.capability,
    required this.onBiometricClick,
  });

  final bool isBusy;
  final bool isDark;
  final BiometricCapability? capability;
  final ValueChanged<String> onBiometricClick;

  @override
  Widget build(BuildContext context) {
    final hasAny = capability?.hasAnyEnrolled ?? false;
    final statusSuffix = hasAny ? ' (Ready)' : '';

    return Column(
      children: [
        Text(
          'QUICK BIOMETRIC ACCESS$statusSuffix',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 9.5,
                letterSpacing: 0.9,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.72),
              ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MiniBiometricButton(
              icon: Icons.fingerprint_rounded,
              label: 'Fingerprint',
              isBusy: isBusy,
              isDark: isDark,
              onTap: () => onBiometricClick('Fingerprint'),
            ),
            const SizedBox(width: 10),
            _MiniBiometricButton(
              icon: CupertinoIcons.viewfinder_circle,
              label: 'Face ID',
              isBusy: isBusy,
              isDark: isDark,
              onTap: () => onBiometricClick('Face ID'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniBiometricButton extends StatelessWidget {
  const _MiniBiometricButton({
    required this.icon,
    required this.label,
    required this.isBusy,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isBusy;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isBusy ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white.withValues(alpha: isDark ? 0.10 : 0.16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.24),
            width: 0.85,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
