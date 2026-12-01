import 'dart:async';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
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
    required this.onPhoneNumberChanged,
    required this.onOtpCodeChanged,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onEditPhoneNumber,
    required this.onLoginSuccess,
    this.onBiometricAuth,
  });

  final LoginState state;
  final ValueChanged<String> onPhoneNumberChanged;
  final ValueChanged<String> onOtpCodeChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onEditPhoneNumber;
  final VoidCallback onLoginSuccess;
  final Future<BiometricAuthOutcome> Function(String method)? onBiometricAuth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  String _currentLanguage = 'EN';
  String? _inlineNotice;
  bool _noticeIsWarning = false;
  bool _notifiedLogin = false;

  late final TextEditingController _phoneController;
  late final AnimationController _logoAnimController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.state.phoneNumber);
    _logoAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();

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
    _logoAnimController.dispose();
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
    final isEnabled = uiState.isOtpSent
        ? uiState.otpCode.length == 4
        : uiState.phoneNumber.length >= 11;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _logoAnimController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _FullScreenBackdropPainter(
                    phase: _logoAnimController.value * 2 * math.pi,
                    primaryColor: scheme.primary,
                    accentColor: AppColors.gpGreenAccent,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 28,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Minimal top bar (language toggle on right; no left badge)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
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
                            const SizedBox(height: 6),
                            // Modern 3D Text Welcome Logo positioned higher up
                            _Modern3dWelcomeLogo(
                              animation: _logoAnimController,
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // Cash App / Modern US Banking Style Login & Sign Up Block
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            WalletSurfaceCard(
                              borderRadius: 14,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2),
                                                    color:
                                                        AppColors.gpGreenAccent,
                                                  ),
                                                ),
                                                const SizedBox(width: 7),
                                                Text(
                                                  uiState.isOtpSent
                                                      ? 'SECURITY CHECK'
                                                      : 'INSTANT ACCESS',
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    letterSpacing: 1.0,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.gpGreenAccent,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              uiState.isOtpSent
                                                  ? 'Verify OTP Code'
                                                  : 'Log In or Sign Up',
                                              style: theme
                                                  .textTheme.headlineSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: -0.4,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              uiState.isOtpSent
                                                  ? 'Enter the 4-digit code sent to +880 ${uiState.phoneNumber}'
                                                  : 'Enter your mobile number to log in or create an account',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (uiState.isOtpSent)
                                        TextButton(
                                          onPressed: widget.onEditPhoneNumber,
                                          child: const Text('Change'),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                  _CashAppPhoneField(
                                    controller: _phoneController,
                                    onChanged: widget.onPhoneNumberChanged,
                                    errorMessage: uiState.errorMessage,
                                    enabled: !uiState.isOtpSent,
                                  ),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 220),
                                    child: uiState.isOtpSent
                                        ? Padding(
                                            key: const ValueKey(
                                                'unified_otp_box'),
                                            padding:
                                                const EdgeInsets.only(top: 16),
                                            child: Column(
                                              children: [
                                                _OtpCodeInputRow(
                                                  otpCode: uiState.otpCode,
                                                  onOtpCodeChanged:
                                                      widget.onOtpCodeChanged,
                                                ),
                                                const SizedBox(height: 12),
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
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  if (_inlineNotice != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      key: const Key('login_inline_notice'),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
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
                                            size: 16,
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
                                                color: scheme.onSurface,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  _PrimaryAuthButton(
                                    text: uiState.isOtpSent
                                        ? 'Verify & Continue'
                                        : 'Continue with OTP',
                                    enabled: isEnabled,
                                    isLoading: uiState.isLoading,
                                    onTap: uiState.isOtpSent
                                        ? widget.onVerifyOtp
                                        : widget.onSendOtp,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            _BiometricAuthRow(
                              isBusy: uiState.isLoading,
                              capability: uiState.biometricCapability,
                              onBiometricClick: _handleBiometricTap,
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        Center(
                          child: Text(
                            'Secured by Grameenphone  |  One-Tap OTP & Biometrics',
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
        ],
      ),
    );
  }
}

class _FullScreenBackdropPainter extends CustomPainter {
  const _FullScreenBackdropPainter({
    required this.phase,
    required this.primaryColor,
    required this.accentColor,
    required this.isDark,
  });

  final double phase;
  final Color primaryColor;
  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final topAuraCenter = Offset(
      size.width * 0.5 + math.sin(phase) * 14,
      size.height * 0.14 + math.cos(phase) * 8,
    );
    final topAuraRadius = size.width * 0.65;
    canvas.drawCircle(
      topAuraCenter,
      topAuraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: isDark ? 0.20 : 0.11),
            accentColor.withValues(alpha: isDark ? 0.06 : 0.04),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: topAuraCenter, radius: topAuraRadius),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _FullScreenBackdropPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.isDark != isDark;
}

class _Modern3dWelcomeLogo extends StatelessWidget {
  const _Modern3dWelcomeLogo({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    const wordmarkStyle = TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.w900,
      letterSpacing: -1.8,
      height: 1.0,
    );

    final depthColor = isDark
        ? const Color(0xFF0F2622)
        : const Color(0xFF193C37);
    final midDepthColor = isDark
        ? const Color(0xFF1A3D37)
        : const Color(0xFF23524B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'WELCOME TO',
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 3.4,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final shift = math.sin(animation.value * 2 * math.pi) * 0.9;
            return CustomPaint(
              painter: _Extruded3dTextDepthPainter(
                text: 'myGP',
                style: wordmarkStyle,
                depthColor: depthColor,
                midDepthColor: midDepthColor,
                shiftX: shift,
              ),
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [
                            Color(0xFFFFFFFF),
                            Color(0xFFAADCD3),
                            AppColors.gpPrimaryDark,
                          ]
                        : const [
                            AppColors.walletNavyDeep,
                            AppColors.gpPrimaryLight,
                            AppColors.gpGreenAccent,
                          ],
                  ).createShader(bounds);
                },
                child: child,
              ),
            );
          },
          child: Text(
            'myGP',
            style: wordmarkStyle.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 48,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: LinearGradient(
              colors: [
                scheme.primary,
                AppColors.gpGreenAccent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Digital Telecom & Smart Wallet',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Extruded3dTextDepthPainter extends CustomPainter {
  const _Extruded3dTextDepthPainter({
    required this.text,
    required this.style,
    required this.depthColor,
    required this.midDepthColor,
    required this.shiftX,
  });

  final String text;
  final TextStyle style;
  final Color depthColor;
  final Color midDepthColor;
  final double shiftX;

  @override
  void paint(Canvas canvas, Size size) {
    for (var layer = 6; layer >= 1; layer--) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(
            color: layer > 3
                ? depthColor.withValues(alpha: 0.70)
                : midDepthColor.withValues(alpha: 0.85),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(layer * 1.15 + shiftX * 0.25, layer * 1.25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Extruded3dTextDepthPainter oldDelegate) =>
      oldDelegate.shiftX != shiftX ||
      oldDelegate.depthColor != depthColor ||
      oldDelegate.text != text;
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

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
        color: scheme.surface.withValues(alpha: 0.92),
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
                horizontal: 11,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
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

class _CashAppPhoneField extends StatelessWidget {
  const _CashAppPhoneField({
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
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      decoration: InputDecoration(
        labelText: 'Mobile Number',
        hintText: '017XXXXXXXX',
        helperText: errorMessage == null
            ? 'Returning users sign in; new numbers auto-register'
            : null,
        errorText: errorMessage,
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.8),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: scheme.primary,
            width: 1.8,
          ),
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 22,
                  height: 15,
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
              key: const Key('otp_hidden_input'),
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
                width: 54,
                height: 54,
                margin: EdgeInsets.only(right: index < 3 ? 10 : 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isFocused ? scheme.primary : scheme.outlineVariant,
                    width: isFocused ? 2 : 1,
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
            borderRadius: BorderRadius.circular(11),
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
                  fontWeight: FontWeight.w700,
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
        ? '  PASSKEY & BIOMETRICS (READY)  '
        : isSupported
            ? '  PASSKEY & BIOMETRICS  '
            : '  BIOMETRIC SIGN IN  ';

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
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 0.8,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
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
                borderRadius: 10,
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    WalletIconBadge(
                      icon: Icons.fingerprint_rounded,
                      tint: scheme.primary,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Fingerprint',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: WalletSurfaceCard(
                onTap: isBusy ? null : () => onBiometricClick('Face ID'),
                borderRadius: 10,
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const WalletIconBadge(
                      icon: CupertinoIcons.viewfinder_circle,
                      tint: AppColors.gpGreenAccent,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Face ID',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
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
