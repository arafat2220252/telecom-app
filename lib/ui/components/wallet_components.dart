import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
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
                width: 42,
                height: 42,
                decoration: ShapeDecoration(
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: scheme.outlineVariant.withValues(
                        alpha: isDark ? 0.85 : 0.65,
                      ),
                      width: 0.9,
                    ),
                  ),
                  color: scheme.surface,
                  shadows: isDark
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
                  size: 19,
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
    this.borderRadius = 20,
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
        scheme.outlineVariant.withValues(alpha: isDark ? 0.72 : 0.60);

    final shape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius * 2.1),
      side: BorderSide(color: resolvedBorder, width: 0.9),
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
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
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
    final shape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(48),
      side: BorderSide(
        color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.24),
        width: 0.9,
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
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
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
    this.size = 44,
  });

  final IconData icon;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLightTint = tint == Colors.white;
    final squircleRadius = size * 0.56;
    final topColor = isLightTint
        ? Colors.white.withValues(alpha: 0.22)
        : tint.withValues(alpha: isDark ? 0.22 : 0.13);
    final bottomColor = isLightTint
        ? Colors.white.withValues(alpha: 0.12)
        : tint.withValues(alpha: isDark ? 0.12 : 0.06);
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
      decoration: ShapeDecoration(
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(squircleRadius),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, bottomColor],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.48,
        color: iconColor,
      ),
    );
  }
}

class PaymentWalletLogo extends StatelessWidget {
  const PaymentWalletLogo({
    super.key,
    required this.method,
    this.size = 36,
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
    } else if (lower.contains('visa') || lower.contains('card')) {
      bgColor = const Color(0xFF212B42);
    } else {
      bgColor = AppColors.gpPrimaryLight;
    }

    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(size * 0.56),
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

    if (methodKey.contains('bkash')) {
      // Origami bird wing emblem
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
      // Radiant circular crest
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
      // Sleek orbital rocket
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
      // Overlapping dual card circles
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

    // GPAY wave & emblem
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
        decoration: ShapeDecoration(
          color: bg,
          shape: ContinuousRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.22),
              width: 0.8,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: contentColor, size: 16),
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
