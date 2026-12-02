import 'dart:convert';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';

class WalletTopBar extends StatelessWidget {
  const WalletTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final VoidCallback onBack;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _PressBounce(
              pressedScale: 0.92,
              onTap: onBack,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(
                      alpha: isDark ? 0.9 : 0.72,
                    ),
                    width: 1,
                  ),
                  color: scheme.surface,
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Icon(
                  CupertinoIcons.chevron_back,
                  size: 18,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: 8),
              Row(mainAxisSize: MainAxisSize.min, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

class WalletSurfaceCard extends StatelessWidget {
  const WalletSurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderColor,
    this.padding,
    this.borderRadius = 14,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final resolvedBorder = borderColor ??
        scheme.outlineVariant.withValues(alpha: isDark ? 0.78 : 0.65);
    final sharpRadius = borderRadius.clamp(10.0, 18.0);

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(sharpRadius),
      side: BorderSide(color: resolvedBorder, width: 1.0),
    );

    final cardContent = Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: scheme.surface,
        shape: shape,
        shadows: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(sharpRadius),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );

    if (onTap == null) return cardContent;

    return _PressBounce(
      pressedScale: 0.98,
      onTap: onTap,
      child: cardContent,
    );
  }
}

class WalletGradientCard extends StatefulWidget {
  const WalletGradientCard({
    super.key,
    required this.child,
    this.colors = const [
      AppColors.walletNavyDeep,
      AppColors.walletNavyMid,
      AppColors.walletBlueElectric,
    ],
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  final Widget child;
  final List<Color> colors;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  State<WalletGradientCard> createState() => _WalletGradientCardState();
}

class _WalletGradientCardState extends State<WalletGradientCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: Colors.white.withValues(alpha: isDark ? 0.18 : 0.24),
        width: 1.0,
      ),
    );

    final card = Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        shape: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.colors,
        ),
        shadows: isDark
            ? null
            : [
                BoxShadow(
                  color: widget.colors.first.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _shimmerController,
                builder: (context, _) {
                  final sweep = -0.4 + (_shimmerController.value * 1.9);
                  return CustomPaint(
                    painter: _GradientCardDecorPainter(shimmerSweep: sweep),
                  );
                },
              ),
            ),
            Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ],
        ),
      ),
    );

    if (widget.onTap == null) return card;
    return _PressBounce(
      pressedScale: 0.985,
      onTap: widget.onTap,
      child: card,
    );
  }
}

class _GradientCardDecorPainter extends CustomPainter {
  const _GradientCardDecorPainter({required this.shimmerSweep});

  final double shimmerSweep;

  @override
  void paint(Canvas canvas, Size size) {
    final sweepCenter = size.width * shimmerSweep;
    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.05),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTRB(sweepCenter - 85, 0, sweepCenter + 85, size.height),
      );
    canvas.drawRect(
      Rect.fromLTRB(sweepCenter - 85, 0, sweepCenter + 85, size.height),
      shimmerPaint,
    );

    final glowCenter = Offset(size.width * 0.90, size.height * 0.16);
    final glowRadius = size.height * 0.72;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.walletSkyAccent.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    canvas.drawCircle(
      Offset(size.width * 0.80, size.height * 0.95),
      size.height * 0.45,
      Paint()..color = Colors.white.withValues(alpha: 0.05),
    );
  }

  @override
  bool shouldRepaint(covariant _GradientCardDecorPainter oldDelegate) =>
      oldDelegate.shimmerSweep != shimmerSweep;
}

class WalletIconBadge extends StatelessWidget {
  const WalletIconBadge({
    super.key,
    required this.icon,
    required this.tint,
    this.size = 40,
  });

  final IconData icon;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLightTint = tint == Colors.white;
    final sharpRadius = (size * 0.22).clamp(6.0, 11.0);
    final topColor = isLightTint
        ? Colors.white.withValues(alpha: 0.20)
        : tint.withValues(alpha: isDark ? 0.20 : 0.12);
    final bottomColor = isLightTint
        ? Colors.white.withValues(alpha: 0.10)
        : tint.withValues(alpha: isDark ? 0.10 : 0.05);
    final borderColor = isLightTint
        ? Colors.white.withValues(alpha: 0.28)
        : tint.withValues(alpha: isDark ? 0.34 : 0.22);
    final iconColor = isLightTint
        ? Colors.white
        : Color.lerp(
            tint,
            isDark ? Colors.white : const Color(0xFF1D1D1F),
            isDark ? 0.22 : 0.12,
          )!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(sharpRadius),
        border: Border.all(color: borderColor, width: 0.9),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, bottomColor],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.46,
        color: iconColor,
      ),
    );
  }
}

class PaymentWalletLogo extends StatelessWidget {
  const PaymentWalletLogo({
    super.key,
    required this.method,
    this.size = 34,
  });

  final String method;
  final double size;

  @override
  Widget build(BuildContext context) {
    final lower = method.toLowerCase();
    final Color bgColor;
    if (lower.contains('bkash')) {
      bgColor = const Color(0xFFC92863);
    } else if (lower.contains('nagad')) {
      bgColor = const Color(0xFFD95829);
    } else if (lower.contains('rocket')) {
      bgColor = const Color(0xFF722F86);
    } else if (lower.contains('ssl')) {
      bgColor = const Color(0xFF0E6E52);
    } else if (lower.contains('visa') || lower.contains('card')) {
      bgColor = const Color(0xFF212B42);
    } else {
      bgColor = AppColors.gpPrimaryLight;
    }

    final sharpRadius = (size * 0.24).clamp(6.0, 10.0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(sharpRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 0.85,
        ),
        color: bgColor,
      ),
      child: CustomPaint(
        painter: _WalletBrandPainter(methodKey: lower),
      ),
    );
  }
}

class _WalletBrandPainter extends CustomPainter {
  const _WalletBrandPainter({required this.methodKey});

  final String methodKey;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (methodKey.contains('ssl')) {
      final shield = Path()
        ..moveTo(w * 0.50, h * 0.20)
        ..lineTo(w * 0.76, h * 0.32)
        ..lineTo(w * 0.72, h * 0.62)
        ..lineTo(w * 0.50, h * 0.80)
        ..lineTo(w * 0.28, h * 0.62)
        ..lineTo(w * 0.24, h * 0.32)
        ..close();
      canvas.drawPath(
        shield,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.075,
      );
      final check = Path()
        ..moveTo(w * 0.38, h * 0.50)
        ..lineTo(w * 0.47, h * 0.60)
        ..lineTo(w * 0.64, h * 0.40);
      canvas.drawPath(
        check,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.085
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      return;
    }

    if (methodKey.contains('bkash')) {
      final wing1 = Path()
        ..moveTo(w * 0.24, h * 0.54)
        ..lineTo(w * 0.52, h * 0.24)
        ..lineTo(w * 0.62, h * 0.52)
        ..close();
      final wing2 = Path()
        ..moveTo(w * 0.44, h * 0.54)
        ..lineTo(w * 0.78, h * 0.40)
        ..lineTo(w * 0.58, h * 0.76)
        ..close();
      canvas.drawPath(
        wing1,
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
      canvas.drawPath(
        wing2,
        Paint()..color = Colors.white.withValues(alpha: 0.72),
      );
      return;
    }

    if (methodKey.contains('nagad')) {
      final center = Offset(w * 0.5, h * 0.5);
      canvas.drawCircle(
        center,
        w * 0.28,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.08,
      );
      final flame = Path()
        ..moveTo(w * 0.50, h * 0.24)
        ..quadraticBezierTo(w * 0.74, h * 0.44, w * 0.54, h * 0.74)
        ..quadraticBezierTo(w * 0.30, h * 0.56, w * 0.50, h * 0.24);
      canvas.drawPath(flame, Paint()..color = Colors.white);
      return;
    }

    if (methodKey.contains('rocket')) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.52),
          width: w * 0.68,
          height: h * 0.42,
        ),
        -0.4,
        3.9,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.06,
      );
      final body = Path()
        ..moveTo(w * 0.50, h * 0.22)
        ..quadraticBezierTo(w * 0.65, h * 0.44, w * 0.58, h * 0.72)
        ..lineTo(w * 0.42, h * 0.72)
        ..quadraticBezierTo(w * 0.35, h * 0.44, w * 0.50, h * 0.22);
      canvas.drawPath(body, Paint()..color = Colors.white);
      return;
    }

    if (methodKey.contains('visa') || methodKey.contains('card')) {
      canvas.drawCircle(
        Offset(w * 0.40, h * 0.50),
        w * 0.20,
        Paint()..color = const Color(0xFFD94A3D),
      );
      canvas.drawCircle(
        Offset(w * 0.60, h * 0.50),
        w * 0.20,
        Paint()..color = const Color(0xFFE09F3E).withValues(alpha: 0.88),
      );
      return;
    }

    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07;
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.30, ringPaint);
    final gpPainter = TextPainter(
      text: TextSpan(
        text: 'GP',
        style: TextStyle(
          color: Colors.white,
          fontSize: w * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    gpPainter.paint(
      canvas,
      Offset((w - gpPainter.width) / 2, (h - gpPainter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _WalletBrandPainter oldDelegate) =>
      oldDelegate.methodKey != methodKey;
}

class WalletPillAction extends StatelessWidget {
  const WalletPillAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.containerColor,
    this.contentColor = Colors.white,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? containerColor;
  final Color contentColor;

  @override
  Widget build(BuildContext context) {
    final bg = containerColor ?? Colors.white.withValues(alpha: 0.15);
    return _PressBounce(
      pressedScale: 0.95,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.24),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: contentColor, size: 15),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: contentColor,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UserAvatarWidget extends StatefulWidget {
  const UserAvatarWidget({
    super.key,
    required this.user,
    this.size = 44,
    this.showLiveActivity = false,
    this.overrideStyle,
    this.overrideColorIndex,
    this.overrideSeed,
    this.overridePhotoBase64,
  });

  final User user;
  final double size;
  final bool showLiveActivity;
  final String? overrideStyle;
  final int? overrideColorIndex;
  final int? overrideSeed;
  final String? overridePhotoBase64;

  static const avatarPalette = [
    AppColors.walletBlueElectric,
    AppColors.gpGreenAccent,
    AppColors.walletPurpleAccent,
    AppColors.gpOrangeAccent,
  ];

  @override
  State<UserAvatarWidget> createState() => _UserAvatarWidgetState();
}

class _UserAvatarWidgetState extends State<UserAvatarWidget>
    with SingleTickerProviderStateMixin {
  AnimationController? _liveController;
  Uint8List? _decodedBytes;
  String? _cachedBase64;

  @override
  void initState() {
    super.initState();
    _syncLiveController();
    _syncPhotoBytes();
  }

  @override
  void didUpdateWidget(covariant UserAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showLiveActivity != widget.showLiveActivity) {
      _syncLiveController();
    }
    _syncPhotoBytes();
  }

  void _syncLiveController() {
    if (widget.showLiveActivity) {
      _liveController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..repeat();
    } else {
      _liveController?.dispose();
      _liveController = null;
    }
  }

  void _syncPhotoBytes() {
    final b64 = widget.overridePhotoBase64 ?? widget.user.avatarPhotoBase64;
    if (b64 == _cachedBase64) return;
    _cachedBase64 = b64;
    if (b64.isEmpty) {
      _decodedBytes = null;
      return;
    }
    try {
      _decodedBytes = base64Decode(b64);
    } catch (_) {
      _decodedBytes = null;
    }
  }

  @override
  void dispose() {
    _liveController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = widget.overrideStyle ?? widget.user.avatarStyle;
    final colorIdx = (widget.overrideColorIndex ?? widget.user.avatarColorIndex)
        .clamp(0, UserAvatarWidget.avatarPalette.length - 1);
    final seed = widget.overrideSeed ?? widget.user.avatarSeed;
    final accent = UserAvatarWidget.avatarPalette[colorIdx];
    final sharpRadius = (widget.size * 0.24).clamp(8.0, 14.0);

    Widget content;
    if (style == 'photo' && _decodedBytes != null) {
      content = Image.memory(
        _decodedBytes!,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildInitialsBox(theme, accent),
      );
    } else if (style.startsWith('ai_')) {
      content = CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _AiAvatarPainter(
          style: style,
          seed: seed,
          accent: accent,
        ),
      );
    } else if (style.startsWith('portrait_')) {
      content = CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _StudioPortraitPainter(
          style: style,
          accent: accent,
        ),
      );
    } else {
      content = _buildInitialsBox(theme, accent);
    }

    final avatarFrame = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(sharpRadius),
        border: Border.all(
          color: widget.showLiveActivity
              ? AppColors.gpGreenAccent.withValues(alpha: 0.85)
              : scheme.outlineVariant.withValues(alpha: 0.7),
          width: widget.showLiveActivity ? 1.6 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((sharpRadius - 1).clamp(6.0, 13.0)),
        child: content,
      ),
    );

    if (!widget.showLiveActivity || _liveController == null) {
      return avatarFrame;
    }

    return SizedBox(
      width: widget.size + 4,
      height: widget.size + 4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _liveController!,
            builder: (context, _) {
              final pulse = 0.45 +
                  0.55 * math.sin(_liveController!.value * 2 * math.pi).abs();
              return Container(
                width: widget.size + 4,
                height: widget.size + 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(sharpRadius + 2),
                  border: Border.all(
                    color: AppColors.gpGreenAccent.withValues(
                      alpha: 0.25 + 0.45 * pulse,
                    ),
                    width: 1.4,
                  ),
                ),
              );
            },
          ),
          avatarFrame,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: AppColors.gpGreenAccent,
                border: Border.all(
                  color: scheme.surface,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialsBox(ThemeData theme, Color accent) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent,
            AppColors.walletNavyDeep,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        widget.user.initials,
        style: theme.textTheme.titleSmall?.copyWith(
          fontSize: widget.size * 0.34,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _AiAvatarPainter extends CustomPainter {
  const _AiAvatarPainter({
    required this.style,
    required this.seed,
    required this.accent,
  });

  final String style;
  final int seed;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rng = math.Random(seed * 97 + style.hashCode);

    final Color c1;
    final Color c2;
    switch (style) {
      case 'ai_aurora':
        c1 = const Color(0xFF132D2E);
        c2 = AppColors.gpGreenAccent;
      case 'ai_quantum':
        c1 = const Color(0xFF1B1F38);
        c2 = AppColors.walletPurpleAccent;
      case 'ai_prism':
        c1 = const Color(0xFF2B2118);
        c2 = AppColors.walletGoldAccent;
      default:
        c1 = AppColors.walletNavyDeep;
        c2 = accent;
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c1, c2],
        ).createShader(Offset.zero & size),
    );

    // Generative AI geometric orbitals & facets
    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..color = Colors.white.withValues(alpha: 0.28);

    final center = Offset(w * 0.5, h * 0.48);
    for (var i = 0; i < 3; i++) {
      final angle = rng.nextDouble() * math.pi;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle + i * 0.85);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * (0.48 + i * 0.10),
          height: h * (0.48 + i * 0.10),
        ),
        facetPaint,
      );
      canvas.restore();
    }

    // Stylized cyber/AI silhouette core
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.37),
      w * 0.16,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    final visorRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.36),
        width: w * 0.22,
        height: h * 0.08,
      ),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(visorRect, Paint()..color = c1);

    final shoulders = Path()
      ..moveTo(w * 0.22, h * 0.88)
      ..lineTo(w * 0.30, h * 0.62)
      ..lineTo(w * 0.70, h * 0.62)
      ..lineTo(w * 0.78, h * 0.88)
      ..close();
    canvas.drawPath(
      shoulders,
      Paint()..color = Colors.white.withValues(alpha: 0.86),
    );

    // Subtle AI sparkle pixel nodes
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.7);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(
          w * (0.16 + rng.nextDouble() * 0.68),
          h * (0.14 + rng.nextDouble() * 0.35),
        ),
        w * 0.025,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AiAvatarPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.seed != seed ||
      oldDelegate.accent != accent;
}

class _StudioPortraitPainter extends CustomPainter {
  const _StudioPortraitPainter({
    required this.style,
    required this.accent,
  });

  final String style;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final Color bgTop;
    final Color bgBottom;
    final Color skin;
    final Color outfit;
    switch (style) {
      case 'portrait_studio':
        bgTop = const Color(0xFF283C38);
        bgBottom = const Color(0xFF151F1D);
        skin = const Color(0xFFE7BFA1);
        outfit = AppColors.gpCyanPrimary;
      case 'portrait_minimal':
        bgTop = const Color(0xFF333642);
        bgBottom = const Color(0xFF1C1E26);
        skin = const Color(0xFFD9AE91);
        outfit = AppColors.gpOrangeAccent;
      default:
        bgTop = const Color(0xFF1F2B38);
        bgBottom = const Color(0xFF111821);
        skin = const Color(0xFFE5BCA0);
        outfit = accent;
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bgTop, bgBottom],
        ).createShader(Offset.zero & size),
    );

    // Shoulders
    final body = Path()
      ..moveTo(w * 0.14, h)
      ..quadraticBezierTo(w * 0.22, h * 0.64, w * 0.50, h * 0.64)
      ..quadraticBezierTo(w * 0.78, h * 0.64, w * 0.86, h)
      ..close();
    canvas.drawPath(body, Paint()..color = outfit);

    // Neck & head
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.58),
        width: w * 0.16,
        height: h * 0.14,
      ),
      Paint()..color = skin.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.40),
      w * 0.18,
      Paint()..color = skin,
    );

    // Crisp hair silhouette
    final hair = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(w * 0.50, h * 0.37), radius: w * 0.19),
        math.pi * 0.95,
        math.pi * 1.10,
      );
    canvas.drawPath(hair, Paint()..color = const Color(0xFF1C1C21));
  }

  @override
  bool shouldRepaint(covariant _StudioPortraitPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.accent != accent;
}

class _PressBounce extends StatefulWidget {
  const _PressBounce({
    required this.child,
    required this.pressedScale,
    this.onTap,
  });

  final Widget child;
  final double pressedScale;
  final VoidCallback? onTap;

  @override
  State<_PressBounce> createState() => _PressBounceState();
}

class _PressBounceState extends State<_PressBounce> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
