import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../controllers/login_controller.dart';
import '../../services/biometric_auth_service.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;
}

_Vec3 _rotateVec3(_Vec3 v, double ax, double ay, double az) {
  final cosX = math.cos(ax);
  final sinX = math.sin(ax);
  final y1 = v.y * cosX - v.z * sinX;
  final z1 = v.y * sinX + v.z * cosX;

  final cosY = math.cos(ay);
  final sinY = math.sin(ay);
  final x2 = v.x * cosY + z1 * sinY;
  final z2 = -v.x * sinY + z1 * cosY;

  final cosZ = math.cos(az);
  final sinZ = math.sin(az);
  final x3 = x2 * cosZ - y1 * sinZ;
  final y3 = x2 * sinZ + y1 * cosZ;

  return _Vec3(x3, y3, z2);
}

Offset _projectVec3(
  _Vec3 v,
  Offset center,
  double scale, {
  double fov = 3.6,
}) {
  final depth = math.max(0.6, fov + v.z);
  final factor = (fov / depth) * scale;
  return Offset(center.dx + v.x * factor, center.dy + v.y * factor);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.state,
    required this.onPhoneNumberChanged,
    required this.onOtpCodeChanged,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onQuickLogin,
    required this.onLoginSuccess,
    this.onBiometricAuth,
  });

  final LoginState state;
  final ValueChanged<String> onPhoneNumberChanged;
  final ValueChanged<String> onOtpCodeChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final ValueChanged<String> onQuickLogin;
  final VoidCallback onLoginSuccess;
  final Future<BiometricAuthOutcome> Function(String method)? onBiometricAuth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  String _currentLanguage = 'EN';
  bool _notifiedLogin = false;

  late final AnimationController _masterController;
  late final AnimationController _entryController;
  late final AnimationController _flipController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 12000),
    )..repeat();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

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

    if (!oldWidget.state.isOtpSent && widget.state.isOtpSent) {
      _flipController.forward(from: 0);
    } else if (oldWidget.state.isOtpSent && !widget.state.isOtpSent) {
      _flipController.reverse();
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
    _masterController.dispose();
    _entryController.dispose();
    _flipController.dispose();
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
            'On an Android device or emulator, enroll Fingerprint or Screen Lock in '
            'Settings > Security, then try again or use Quick Demo Unlock.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('OK'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                widget.onQuickLogin('01712345678');
              },
              child: const Text('Use Demo OTP'),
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
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final uiState = widget.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _masterController,
              builder: (context, _) {
                final phase = _masterController.value * 2 * math.pi;
                return _LockScreen3DBackdrop(
                  phase: phase,
                  isOtpSent: uiState.isOtpSent,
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
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _entryController,
                        _masterController,
                      ]),
                      builder: (context, child) {
                        final entryT = Curves.easeOutBack.transform(
                          _entryController.value.clamp(0.0, 1.0),
                        );
                        final entryScale = 0.94 + 0.06 * entryT;
                        final entryPitch = (1.0 - entryT) * (10.0 * math.pi / 180.0);

                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateX(entryPitch)
                            ..scaleByDouble(entryScale, entryScale, 1.0, 1.0),
                          child: child,
                        );
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              AnimatedBuilder(
                                animation: _masterController,
                                builder: (context, _) {
                                  final phase =
                                      _masterController.value * 2 * math.pi;
                                  return _GpBrandHeader(
                                    currentLanguage: _currentLanguage,
                                    phase: phase,
                                    onLanguageToggle: (selectedLang) {
                                      setState(
                                        () => _currentLanguage = selectedLang,
                                      );
                                      _showMessage(
                                        'Language set to $selectedLang',
                                      );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              AnimatedBuilder(
                                animation: _masterController,
                                builder: (context, _) {
                                  final t = _masterController.value;
                                  final phase = t * 2 * math.pi;
                                  final shimmer =
                                      -0.5 + ((t * 3.75) % 1.0) * 2.1;
                                  return _WalletVideoPromoCard(
                                    isOtpSent: uiState.isOtpSent,
                                    phoneNumber: uiState.phoneNumber,
                                    globalPhase: phase,
                                    shimmerOffset: shimmer,
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              AnimatedBuilder(
                                animation: _flipController,
                                builder: (context, child) {
                                  final flipAngle = _flipController.value * 360;
                                  final safeTilt =
                                      (flipAngle > 90 && flipAngle < 270)
                                          ? flipAngle - 180
                                          : flipAngle;
                                  final lift = uiState.isOtpSent ? 1.015 : 1.0;
                                  return Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0011)
                                      ..rotateX(
                                        (safeTilt * 0.14) * math.pi / 180.0,
                                      )
                                      ..scaleByDouble(lift, lift, 1.0, 1.0),
                                    child: child,
                                  );
                                },
                                child: WalletSurfaceCard(
                                  borderColor:
                                      scheme.primary.withValues(alpha: 0.28),
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              WalletIconBadge(
                                                icon: uiState.isOtpSent
                                                    ? Icons.verified_user_rounded
                                                    : Icons.lock_rounded,
                                                tint: uiState.isOtpSent
                                                    ? AppColors.gpGreenAccent
                                                    : AppColors
                                                        .walletBlueElectric,
                                                size: 38,
                                              ),
                                              const SizedBox(width: 10),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    uiState.isOtpSent
                                                        ? '2-Step OTP Unlock'
                                                        : 'Secure Wallet Unlock',
                                                    style: theme
                                                        .textTheme.titleSmall
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    uiState.isOtpSent
                                                        ? 'Verify code to open wallet'
                                                        : '3D encrypted GP sign-in',
                                                    style: theme
                                                        .textTheme.labelSmall
                                                        ?.copyWith(
                                                      color: scheme
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: uiState.isOtpSent
                                                  ? AppColors.gpGreenAccent
                                                      .withValues(alpha: 0.14)
                                                  : scheme.primaryContainer,
                                            ),
                                            child: Text(
                                              uiState.isOtpSent
                                                  ? 'OTP'
                                                  : 'LOCKED',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.6,
                                                color: uiState.isOtpSent
                                                    ? AppColors.gpGreenAccent
                                                    : scheme.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      _MobileNumberInputField(
                                        controller: _phoneController,
                                        onChanged: widget.onPhoneNumberChanged,
                                        errorMessage: uiState.errorMessage,
                                        enabled: !uiState.isOtpSent,
                                      ),
                                      AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 280),
                                        child: uiState.isOtpSent
                                            ? Padding(
                                                key: const ValueKey('otp_box'),
                                                padding: const EdgeInsets.only(
                                                  top: 14,
                                                ),
                                                child: Column(
                                                  children: [
                                                    _OtpCodeInputRow(
                                                      otpCode: uiState.otpCode,
                                                      onOtpCodeChanged: widget
                                                          .onOtpCodeChanged,
                                                    ),
                                                    const SizedBox(height: 14),
                                                    _OtpTimerReadout(
                                                      isOtpSent:
                                                          uiState.isOtpSent,
                                                      onResendClick: () {
                                                        _showMessage(
                                                          'OTP resent to +880 ${uiState.phoneNumber}',
                                                        );
                                                        widget.onSendOtp();
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                      const SizedBox(height: 14),
                                      AnimatedBuilder(
                                        animation: _masterController,
                                        builder: (context, _) {
                                          final shimmer = -0.5 +
                                              ((_masterController.value * 3.75) %
                                                      1.0) *
                                                  2.1;
                                          final isEnabled = uiState.isOtpSent
                                              ? uiState.otpCode.length == 4
                                              : uiState.phoneNumber.length >= 10;
                                          return _GradientActionButton(
                                            text: uiState.isOtpSent
                                                ? 'Verify & Unlock Wallet'
                                                : 'Continue with OTP',
                                            shimmerOffset: shimmer,
                                            enabled: isEnabled,
                                            isLoading: uiState.isLoading,
                                            onTap: uiState.isOtpSent
                                                ? widget.onVerifyOtp
                                                : widget.onSendOtp,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (!uiState.isOtpSent) ...[
                                const SizedBox(height: 16),
                                WalletSurfaceCard(
                                  onTap: () =>
                                      widget.onQuickLogin('01712345678'),
                                  borderColor:
                                      scheme.primary.withValues(alpha: 0.38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const WalletIconBadge(
                                            icon: Icons.phone_android_rounded,
                                            tint: AppColors.walletBlueElectric,
                                            size: 36,
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Quick Demo Unlock',
                                                style: theme
                                                    .textTheme.labelLarge
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                '01712345678',
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: scheme.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          color: AppColors.walletBlueElectric,
                                        ),
                                        child: Text(
                                          'Instant Open',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 18),
                          AnimatedBuilder(
                            animation: _masterController,
                            builder: (context, _) {
                              final phase =
                                  _masterController.value * 2 * math.pi;
                              return _BiometricAuthRow(
                                phase: phase,
                                isBusy: uiState.isLoading,
                                capability: uiState.biometricCapability,
                                onBiometricClick: _handleBiometricTap,
                              );
                            },
                          ),
                        ],
                      ),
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

class _LockScreen3DBackdrop extends StatelessWidget {
  const _LockScreen3DBackdrop({
    required this.phase,
    required this.isOtpSent,
  });

  final double phase;
  final bool isOtpSent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark ? const Color(0xFF050B16) : const Color(0xFFEAF3FF);
    final bgMid = isDark ? const Color(0xFF0A1930) : const Color(0xFFF3F8FF);
    final bgBottom = isDark ? const Color(0xFF081020) : const Color(0xFFF8FAFF);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bgTop, bgMid, bgBottom],
        ),
      ),
      child: CustomPaint(
        painter: _Backdrop3DPainter(
          phase: phase,
          isOtpSent: isOtpSent,
          isDark: isDark,
        ),
      ),
    );
  }
}

class _Backdrop3DPainter extends CustomPainter {
  const _Backdrop3DPainter({
    required this.phase,
    required this.isOtpSent,
    required this.isDark,
  });

  final double phase;
  final bool isOtpSent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridColor = isDark
        ? AppColors.walletSkyAccent.withValues(alpha: 0.16)
        : AppColors.walletBlueElectric.withValues(alpha: 0.11);
    final wireframeColor = isOtpSent
        ? AppColors.gpGreenAccent.withValues(alpha: isDark ? 0.30 : 0.22)
        : AppColors.walletSkyAccent.withValues(alpha: isDark ? 0.28 : 0.22);
    final secondaryWireColor =
        AppColors.walletPurpleAccent.withValues(alpha: isDark ? 0.26 : 0.18);

    final glow1Center = Offset(w * 0.18, h * 0.14);
    canvas.drawCircle(
      glow1Center,
      w * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.walletBlueElectric
                .withValues(alpha: isDark ? 0.26 : 0.14),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: glow1Center, radius: w * 0.62)),
    );

    final glow2Center = Offset(w * 0.85, h * 0.56);
    canvas.drawCircle(
      glow2Center,
      w * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.walletPurpleAccent
                .withValues(alpha: isDark ? 0.22 : 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: glow2Center, radius: w * 0.55)),
    );

    final horizonY = h * 0.66;
    final vanishX = w * 0.5 + math.sin(phase) * (w * 0.04);
    final gridPaint = Paint()..strokeWidth = 1.0;

    for (int i = -5; i <= 5; i++) {
      final bottomX = w * 0.5 + i * (w * 0.24);
      canvas.drawLine(
        Offset(vanishX, horizonY),
        Offset(bottomX, h),
        gridPaint..color = gridColor,
      );
    }

    for (int row = 1; row <= 6; row++) {
      final t = row / 6.0;
      final y = horizonY + (h - horizonY) * (t * t);
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        gridPaint
          ..color = gridColor.withValues(
            alpha: gridColor.a * (0.4 + 0.6 * t),
          ),
      );
    }

    // 3D Octahedron Wireframe
    const octaVertices = [
      _Vec3(0, -1.1, 0),
      _Vec3(1, 0, 0),
      _Vec3(0, 0, 1),
      _Vec3(-1, 0, 0),
      _Vec3(0, 0, -1),
      _Vec3(0, 1.1, 0),
    ];
    const octaEdges = [
      (0, 1),
      (0, 2),
      (0, 3),
      (0, 4),
      (5, 1),
      (5, 2),
      (5, 3),
      (5, 4),
      (1, 2),
      (2, 3),
      (3, 4),
      (4, 1),
    ];
    final octaCenter = Offset(w * 0.84, h * 0.16 + math.sin(phase * 2) * 12);
    final projectedOcta = octaVertices
        .map(
          (v) => _projectVec3(
            _rotateVec3(v, phase * 0.8, phase * 1.2, phase * 0.4),
            octaCenter,
            42,
          ),
        )
        .toList();
    final octaPaint = Paint()
      ..color = wireframeColor
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in octaEdges) {
      canvas.drawLine(projectedOcta[a], projectedOcta[b], octaPaint);
    }

    // 3D Cube Wireframe
    const cubeVertices = [
      _Vec3(-0.7, -0.7, -0.7),
      _Vec3(0.7, -0.7, -0.7),
      _Vec3(0.7, 0.7, -0.7),
      _Vec3(-0.7, 0.7, -0.7),
      _Vec3(-0.7, -0.7, 0.7),
      _Vec3(0.7, -0.7, 0.7),
      _Vec3(0.7, 0.7, 0.7),
      _Vec3(-0.7, 0.7, 0.7),
    ];
    const cubeEdges = [
      (0, 1),
      (1, 2),
      (2, 3),
      (3, 0),
      (4, 5),
      (5, 6),
      (6, 7),
      (7, 4),
      (0, 4),
      (1, 5),
      (2, 6),
      (3, 7),
    ];
    final cubeCenter = Offset(w * 0.14, h * 0.76 + math.cos(phase * 1.5) * 10);
    final projectedCube = cubeVertices
        .map(
          (v) => _projectVec3(
            _rotateVec3(v, phase * 0.6, -phase * 0.9, phase * 0.5),
            cubeCenter,
            34,
          ),
        )
        .toList();
    final cubePaint = Paint()
      ..color = secondaryWireColor
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in cubeEdges) {
      canvas.drawLine(projectedCube[a], projectedCube[b], cubePaint);
    }

    // Floating Glossy 3D Sphere
    final orb1Center = Offset(
      w * 0.12 + math.cos(phase) * 10,
      h * 0.34 + math.sin(phase * 2) * 10,
    );
    canvas.drawCircle(
      orb1Center,
      18,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.28 : 0.85),
            AppColors.walletSkyAccent.withValues(alpha: 0.32),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(orb1Center.dx - 6, orb1Center.dy - 6),
            radius: 22,
          ),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _Backdrop3DPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.isOtpSent != isOtpSent ||
      oldDelegate.isDark != isDark;
}

class _WalletVideoPromoCard extends StatefulWidget {
  const _WalletVideoPromoCard({
    required this.isOtpSent,
    required this.phoneNumber,
    required this.globalPhase,
    required this.shimmerOffset,
  });

  final bool isOtpSent;
  final String phoneNumber;
  final double globalPhase;
  final double shimmerOffset;

  @override
  State<_WalletVideoPromoCard> createState() => _WalletVideoPromoCardState();
}

class _WalletVideoPromoCardState extends State<_WalletVideoPromoCard> {
  bool _isPlaying = true;
  int _activeScene = 0;
  double _reelProgress = 0.0;
  double _dragTiltX = 0.0;
  double _dragTiltY = 0.0;
  Timer? _reelTimer;

  static const _sceneTitles = [
    '3D Wallet Security',
    'Instant Gift & Share',
    '5G Packs & Flexiplan',
  ];

  static const _sceneSubtitles = [
    'Interactive 3D vault protects balance, SIM and GP Points',
    'Send data, minutes and balance to friends in seconds',
    'Build custom bundles with exclusive wallet savings',
  ];

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant _WalletVideoPromoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOtpSent != widget.isOtpSent) {
      if (widget.isOtpSent) {
        _activeScene = 0;
      }
      _syncTimer();
    }
  }

  void _syncTimer() {
    _reelTimer?.cancel();
    if (_isPlaying && !widget.isOtpSent) {
      _reelTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (!mounted) return;
        setState(() {
          _reelProgress += 0.005;
          if (_reelProgress >= 1.0) {
            _reelProgress = 0.0;
          }
          _activeScene = (_reelProgress * 3).floor().clamp(0, 2);
        });
      });
    }
  }

  @override
  void dispose() {
    _reelTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final autoTiltX =
        _isPlaying ? math.sin(widget.globalPhase * 2) * 3.5 : 0.0;
    final autoTiltY =
        _isPlaying ? math.cos(widget.globalPhase * 2) * 5.0 : 0.0;
    final totalTiltX = (autoTiltX + _dragTiltX) * math.pi / 180.0;
    final totalTiltY = (autoTiltY + _dragTiltY) * math.pi / 180.0;

    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _dragTiltY = (_dragTiltY + details.delta.dx * 0.14).clamp(-14.0, 14.0);
          _dragTiltX = (_dragTiltX - details.delta.dy * 0.14).clamp(-10.0, 10.0);
        });
      },
      onPanEnd: (_) => setState(() {
        _dragTiltX = 0.0;
        _dragTiltY = 0.0;
      }),
      onPanCancel: () => setState(() {
        _dragTiltX = 0.0;
        _dragTiltY = 0.0;
      }),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0011)
          ..rotateX(totalTiltX)
          ..rotateY(totalTiltY),
        child: Container(
          width: double.infinity,
          height: 184,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.walletNavyDeep,
                AppColors.walletNavyMid,
                AppColors.walletBlueElectric,
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.40),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.walletBlueElectric.withValues(alpha: 0.30),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _VideoReel3DPainter(
                      phase: _isPlaying ? widget.globalPhase * 3.3 : 0.8,
                      packetTravel: _isPlaying
                          ? ((widget.globalPhase / (2 * math.pi)) * 6) % 1.0
                          : 0.5,
                      pulse: _isPlaying
                          ? 0.96 + 0.18 * math.sin(widget.globalPhase * 4).abs()
                          : 0.95,
                      shimmerOffset: widget.shimmerOffset,
                      activeScene: _activeScene,
                      isOtpSent: widget.isOtpSent,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white.withValues(alpha: 0.16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _isPlaying
                                        ? AppColors.gpGreenAccent
                                        : AppColors.gpOrangeAccent,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.isOtpSent
                                      ? '3D OTP VAULT'
                                      : '3D WALLET REEL  |  TILT',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!widget.isOtpSent)
                            GestureDetector(
                              onTap: () {
                                setState(() => _isPlaying = !_isPlaying);
                                _syncTimer();
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.18),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.32),
                                  ),
                                ),
                                child: Icon(
                                  _isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ),
                            ),
                        ],
                      ),
                      FractionallySizedBox(
                        widthFactor: 0.66,
                        child: widget.isOtpSent
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Enter Verification Code',
                                    style:
                                        theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '4-digit OTP sent to +880 ${widget.phoneNumber}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              )
                            : AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Column(
                                  key: ValueKey(_activeScene),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _sceneTitles[_activeScene],
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _sceneSubtitles[_activeScene],
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: Colors.white
                                            .withValues(alpha: 0.85),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      Row(
                        children: List.generate(3, (index) {
                          final double segmentFill;
                          if (widget.isOtpSent) {
                            segmentFill = index == 0 ? 1.0 : 0.25;
                          } else if (index < _activeScene) {
                            segmentFill = 1.0;
                          } else if (index == _activeScene) {
                            segmentFill =
                                ((_reelProgress * 3) - index).clamp(0.05, 1.0);
                          } else {
                            segmentFill = 0.0;
                          }
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index < 2 ? 6 : 0,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: Container(
                                  height: 3.5,
                                  color: Colors.white.withValues(alpha: 0.22),
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: segmentFill,
                                    child: Container(
                                      height: 3.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoReel3DPainter extends CustomPainter {
  const _VideoReel3DPainter({
    required this.phase,
    required this.packetTravel,
    required this.pulse,
    required this.shimmerOffset,
    required this.activeScene,
    required this.isOtpSent,
  });

  final double phase;
  final double packetTravel;
  final double pulse;
  final double shimmerOffset;
  final int activeScene;
  final bool isOtpSent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sweepCenter = w * shimmerOffset;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromLTRB(sweepCenter - 90, 0, sweepCenter + 90, h),
        ),
    );

    final wavePath = Path()..moveTo(0, h * 0.74);
    for (double x = 0; x <= w; x += 12) {
      final y =
          h * 0.74 + math.sin((x / w) * 2.5 * math.pi + phase) * (h * 0.08);
      wavePath.lineTo(x, y);
    }
    wavePath
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wavePath,
      Paint()..color = AppColors.walletSkyAccent.withValues(alpha: 0.16),
    );

    final center = Offset(w * 0.81, h * 0.48);

    if (isOtpSent || activeScene == 0) {
      const verts = [
        _Vec3(-0.75, -0.75, -0.75),
        _Vec3(0.75, -0.75, -0.75),
        _Vec3(0.75, 0.75, -0.75),
        _Vec3(-0.75, 0.75, -0.75),
        _Vec3(-0.75, -0.75, 0.75),
        _Vec3(0.75, -0.75, 0.75),
        _Vec3(0.75, 0.75, 0.75),
        _Vec3(-0.75, 0.75, 0.75),
      ];
      const edges = [
        (0, 1),
        (1, 2),
        (2, 3),
        (3, 0),
        (4, 5),
        (5, 6),
        (6, 7),
        (7, 4),
        (0, 4),
        (1, 5),
        (2, 6),
        (3, 7),
      ];
      canvas.drawCircle(
        center,
        44 * pulse,
        Paint()
          ..shader = RadialGradient(
            colors: [
              AppColors.walletSkyAccent.withValues(alpha: 0.36),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: 44 * pulse)),
      );
      final projected = verts
          .map(
            (v) => _projectVec3(
              _rotateVec3(v, phase * 0.65, phase, phase * 0.3),
              center,
              30,
            ),
          )
          .toList();
      final linePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      for (final (a, b) in edges) {
        canvas.drawLine(projected[a], projected[b], linePaint);
      }
      canvas.drawCircle(
        center,
        7 * pulse,
        Paint()..color = AppColors.gpGreenAccent,
      );
    } else if (activeScene == 1) {
      final startPt = Offset(w * 0.68, h * 0.62);
      final endPt = Offset(w * 0.90, h * 0.32);
      canvas.drawLine(
        startPt,
        endPt,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.34)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        startPt,
        10,
        Paint()
          ..shader = const RadialGradient(
            colors: [Colors.white, AppColors.gpOrangeAccent],
          ).createShader(
            Rect.fromCircle(
              center: Offset(startPt.dx - 3, startPt.dy - 3),
              radius: 12,
            ),
          ),
      );
      canvas.drawCircle(
        endPt,
        10,
        Paint()
          ..shader = const RadialGradient(
            colors: [Colors.white, AppColors.gpGreenAccent],
          ).createShader(
            Rect.fromCircle(
              center: Offset(endPt.dx - 3, endPt.dy - 3),
              radius: 12,
            ),
          ),
      );
      final orbX = startPt.dx + (endPt.dx - startPt.dx) * packetTravel;
      final orbY = startPt.dy +
          (endPt.dy - startPt.dy) * packetTravel -
          math.sin(packetTravel * math.pi) * 22;
      canvas.drawCircle(Offset(orbX, orbY), 6, Paint()..color = Colors.white);
    } else {
      const ringPoints = 24;
      for (int ringIdx = 0; ringIdx <= 1; ringIdx++) {
        final ringPath = Path();
        for (int i = 0; i <= ringPoints; i++) {
          final angle = (i / ringPoints) * 2 * math.pi;
          final raw = _Vec3(math.cos(angle), math.sin(angle), 0);
          final rot = ringIdx == 0
              ? _rotateVec3(raw, 0.9, phase, 0.2)
              : _rotateVec3(raw, -0.7, -phase * 0.8, 1.1);
          final pt = _projectVec3(rot, center, 34);
          if (i == 0) {
            ringPath.moveTo(pt.dx, pt.dy);
          } else {
            ringPath.lineTo(pt.dx, pt.dy);
          }
        }
        canvas.drawPath(
          ringPath,
          Paint()
            ..color = ringIdx == 0
                ? Colors.white.withValues(alpha: 0.72)
                : AppColors.walletSkyAccent.withValues(alpha: 0.72)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      final satRaw = _Vec3(
        math.cos(phase * 1.5),
        math.sin(phase * 1.5),
        0,
      );
      final satPt =
          _projectVec3(_rotateVec3(satRaw, 0.9, phase, 0.2), center, 34);
      canvas.drawCircle(
        satPt,
        5.5,
        Paint()..color = AppColors.gpGreenAccent,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VideoReel3DPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.packetTravel != packetTravel ||
      oldDelegate.pulse != pulse ||
      oldDelegate.shimmerOffset != shimmerOffset ||
      oldDelegate.activeScene != activeScene ||
      oldDelegate.isOtpSent != isOtpSent;
}

class _GpBrandHeader extends StatelessWidget {
  const _GpBrandHeader({
    required this.currentLanguage,
    required this.phase,
    required this.onLanguageToggle,
  });

  final String currentLanguage;
  final double phase;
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
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY((math.sin(phase * 2) * 18) * math.pi / 180)
                ..rotateX((math.cos(phase * 2) * 8) * math.pi / 180),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.walletBlueElectric.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _GpCoinEmblemPainter(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'myGP',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: scheme.primaryContainer,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shield_rounded,
                            size: 10,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '3D LOCK',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Text(
                  'Grameenphone Digital Wallet',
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
            borderRadius: BorderRadius.circular(20),
            color: scheme.surface.withValues(alpha: 0.88),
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
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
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

class _GpCoinEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFF6AD4FF),
            AppColors.gpCyanLight,
            AppColors.walletBlueElectric,
            AppColors.gpCyanDark,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.3, size.height * 0.25),
            radius: radius * 1.4,
          ),
        ),
    );
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.72)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.28,
        size.width * 0.62,
        size.height * 0.18,
        size.width * 0.82,
        size.height * 0.38,
      )
      ..cubicTo(
        size.width * 0.72,
        size.height * 0.68,
        size.width * 0.42,
        size.height * 0.82,
        size.width * 0.28,
        size.height * 0.72,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BdFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF006A4E),
    );
    canvas.drawCircle(
      Offset(size.width * 0.45, size.height * 0.5),
      size.height * 0.28,
      Paint()..color = const Color(0xFFF42A41),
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
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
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
                width: 58,
                height: 62,
                margin: EdgeInsets.only(right: index < 3 ? 14 : 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isFocused ? scheme.primary : scheme.outlineVariant,
                    width: isFocused ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: isFocused ? 0.10 : 0.03),
                      blurRadius: isFocused ? 10 : 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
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

class _GradientActionButton extends StatelessWidget {
  const _GradientActionButton({
    required this.text,
    required this.onTap,
    required this.shimmerOffset,
    required this.enabled,
    required this.isLoading,
  });

  final String text;
  final VoidCallback onTap;
  final double shimmerOffset;
  final bool enabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GestureDetector(
      onTap: (enabled && !isLoading) ? onTap : null,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: enabled
              ? const LinearGradient(
                  colors: [
                    AppColors.walletBlueElectric,
                    AppColors.gpCyanLight,
                    AppColors.walletNavyMid,
                  ],
                )
              : LinearGradient(
                  colors: [
                    scheme.onSurface.withValues(alpha: 0.12),
                    scheme.onSurface.withValues(alpha: 0.12),
                  ],
                ),
          border: enabled
              ? Border.all(color: Colors.white.withValues(alpha: 0.45))
              : null,
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.walletBlueElectric.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (enabled && !isLoading)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ButtonShimmerPainter(shimmerOffset: shimmerOffset),
                  ),
                ),
              if (isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              else
                Text(
                  text,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: enabled
                        ? Colors.white
                        : scheme.onSurface.withValues(alpha: 0.38),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ButtonShimmerPainter extends CustomPainter {
  const _ButtonShimmerPainter({required this.shimmerOffset});

  final double shimmerOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final sweepCenter = size.width * shimmerOffset;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromLTRB(sweepCenter - 70, 0, sweepCenter + 70, size.height),
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.45),
        const Radius.circular(16),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.24), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.45)),
    );
  }

  @override
  bool shouldRepaint(covariant _ButtonShimmerPainter oldDelegate) =>
      oldDelegate.shimmerOffset != shimmerOffset;
}

class _BiometricAuthRow extends StatelessWidget {
  const _BiometricAuthRow({
    required this.phase,
    required this.isBusy,
    required this.capability,
    required this.onBiometricClick,
  });

  final double phase;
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
        ? '  Or 3D Biometric Unlock (Ready)  '
        : isSupported
            ? '  Or Biometric / Device Lock  '
            : '  Or 3D Biometric Unlock  ';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(
                color: scheme.outlineVariant.withValues(alpha: 0.6),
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
                color: scheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY((math.sin(phase * 2) * 3) * math.pi / 180),
                child: WalletSurfaceCard(
                  onTap: isBusy ? null : () => onBiometricClick('Fingerprint'),
                  borderRadius: 18,
                  borderColor:
                      AppColors.walletBlueElectric.withValues(alpha: 0.28),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const WalletIconBadge(
                        icon: Icons.fingerprint_rounded,
                        tint: AppColors.walletBlueElectric,
                        size: 34,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Fingerprint',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY((-math.sin(phase * 2) * 3) * math.pi / 180),
                child: WalletSurfaceCard(
                  onTap: isBusy ? null : () => onBiometricClick('Face ID'),
                  borderRadius: 18,
                  borderColor: AppColors.gpGreenAccent.withValues(alpha: 0.30),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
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
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
