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
                  painter: _FullScreenAiLogoPainter(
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 32,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: ShapeDecoration(
                                shape: ContinuousRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: scheme.outlineVariant
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                color: scheme.surface.withValues(alpha: 0.85),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    CupertinoIcons.sparkles,
                                    size: 13,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'myGP 5G',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _LanguagePillToggle(
                              currentLanguage: _currentLanguage,
                              onToggle: (selectedLang) {
                                setState(() => _currentLanguage = selectedLang);
                                _setInlineNotice('Language set to $selectedLang');
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _AiGeneratedLogoHero(
                          animation: _logoAnimController,
                        ),
                        const SizedBox(height: 20),
                        WalletSurfaceCard(
                          borderRadius: 24,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          uiState.isOtpSent
                                              ? 'Verify OTP Code'
                                              : 'Log In or Sign Up',
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          uiState.isOtpSent
                                              ? 'Sent 4-digit OTP to +880 ${uiState.phoneNumber}'
                                              : 'Use one GP mobile number for both Login & Sign Up',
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
                              const SizedBox(height: 16),
                              _MobileNumberInputField(
                                controller: _phoneController,
                                onChanged: widget.onPhoneNumberChanged,
                                errorMessage: uiState.errorMessage,
                                enabled: !uiState.isOtpSent,
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 240),
                                child: uiState.isOtpSent
                                    ? Padding(
                                        key: const ValueKey('unified_otp_box'),
                                        padding: const EdgeInsets.only(top: 16),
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
                                  decoration: ShapeDecoration(
                                    shape: ContinuousRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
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
                              const SizedBox(height: 16),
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
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            'myGP  |  One Number OTP & Biometric Access',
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

class _FullScreenAiLogoPainter extends CustomPainter {
  const _FullScreenAiLogoPainter({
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
      size.width * 0.5 + math.sin(phase) * 18,
      size.height * 0.19 + math.cos(phase) * 10,
    );
    final topAuraRadius = size.width * 0.72;
    canvas.drawCircle(
      topAuraCenter,
      topAuraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: isDark ? 0.24 : 0.14),
            accentColor.withValues(alpha: isDark ? 0.08 : 0.05),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: topAuraCenter, radius: topAuraRadius),
        ),
    );

    final bottomAuraCenter = Offset(
      size.width * 0.85,
      size.height * 0.86,
    );
    canvas.drawCircle(
      bottomAuraCenter,
      size.width * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: isDark ? 0.14 : 0.09),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: bottomAuraCenter,
            radius: size.width * 0.55,
          ),
        ),
    );

    // Subtle concentric signal arcs radiating across screen
    final origin = Offset(size.width * 0.5, size.height * 0.21);
    for (var i = 1; i <= 4; i++) {
      final radius = (size.width * 0.18 * i) + math.sin(phase + i) * 4;
      canvas.drawCircle(
        origin,
        radius,
        Paint()
          ..color = primaryColor.withValues(
            alpha: (isDark ? 0.14 : 0.08) / i,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    // Subtle flowing wave ribbon across lower backdrop
    final wave = Path()
      ..moveTo(0, size.height * 0.72)
      ..cubicTo(
        size.width * 0.30,
        size.height * (0.66 + math.sin(phase) * 0.02),
        size.width * 0.70,
        size.height * (0.78 + math.cos(phase) * 0.02),
        size.width,
        size.height * 0.70,
      );
    canvas.drawPath(
      wave,
      Paint()
        ..color = primaryColor.withValues(alpha: isDark ? 0.14 : 0.07)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _FullScreenAiLogoPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.isDark != isDark;
}

class _AiGeneratedLogoHero extends StatelessWidget {
  const _AiGeneratedLogoHero({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final pulse = 1.0 + math.sin(animation.value * 2 * math.pi) * 0.025;
            return Transform.scale(
              scale: pulse,
              child: SizedBox(
                width: 108,
                height: 108,
                child: CustomPaint(
                  painter: _AiCrestEmblemPainter(
                    phase: animation.value * 2 * math.pi,
                    primary: scheme.primary,
                    accent: AppColors.gpGreenAccent,
                    surface: scheme.surface,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          'myGP',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Grameenphone Digital Companion',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AiCrestEmblemPainter extends CustomPainter {
  const _AiCrestEmblemPainter({
    required this.phase,
    required this.primary,
    required this.accent,
    required this.surface,
  });

  final double phase;
  final Color primary;
  final Color accent;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRect = Offset.zero & size;

    // Outer squircle crest
    final squircle = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(56),
    ).getOuterPath(outerRect);

    canvas.drawShadow(squircle, primary.withValues(alpha: 0.30), 14, false);
    canvas.drawPath(
      squircle,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary,
            Color.lerp(primary, accent, 0.45)!,
            AppColors.walletNavyDeep,
          ],
        ).createShader(outerRect),
    );

    // Geometric signal prism loops inside emblem
    for (var i = 0; i < 3; i++) {
      final angle = (phase * 0.4) + (i * math.pi / 3);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.68,
          height: size.height * 0.34,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      canvas.restore();
    }

    // Center GP monogram
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'GP',
        style: TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _AiCrestEmblemPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.primary != primary;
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
      decoration: ShapeDecoration(
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.75),
          ),
        ),
        color: scheme.surface.withValues(alpha: 0.90),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['EN', 'BN'].map((lang) {
          final selected = currentLanguage == lang;
          return GestureDetector(
            onTap: () => onToggle(lang),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 5,
              ),
              decoration: ShapeDecoration(
                shape: ContinuousRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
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
            ? 'Existing numbers sign in; new numbers register automatically'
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
                width: 56,
                height: 58,
                margin: EdgeInsets.only(right: index < 3 ? 12 : 0),
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                    side: BorderSide(
                      color: isFocused ? scheme.primary : scheme.outlineVariant,
                      width: isFocused ? 2 : 1,
                    ),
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
          shape: ContinuousRectangleBorder(
            borderRadius: BorderRadius.circular(28),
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
                      icon: CupertinoIcons.viewfinder_circle,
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
