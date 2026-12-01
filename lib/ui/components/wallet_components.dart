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

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _PressBounce(
              pressedScale: 0.90,
              onTap: onBack,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surface,
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.75),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      scheme.primary.withValues(alpha: 0.08),
                      scheme.surface,
                    ],
                  ),
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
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
                      fontWeight: FontWeight.w800,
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
    this.borderRadius = 22,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final resolvedBorder =
        borderColor ?? scheme.outlineVariant.withValues(alpha: 0.6);

    final cardContent = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );

    if (onTap == null) return cardContent;

    return _PressBounce(
      pressedScale: 0.975,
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
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.colors,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.32),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.colors.last.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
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
      pressedScale: 0.98,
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
          Colors.white.withValues(alpha: 0.08),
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
          AppColors.walletSkyAccent.withValues(alpha: 0.24),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.95),
      size.height * 0.48,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.18),
      size.height * 0.56,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final ribbon = Path()
      ..moveTo(size.width * 0.15, 0)
      ..lineTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.12, size.height)
      ..lineTo(-size.width * 0.05, size.height)
      ..close();
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.09),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(ribbon, ribbonPaint);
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
    final isLightTint = tint == Colors.white;
    final corner = size * 0.34;
    final bgTop =
        isLightTint ? Colors.white.withValues(alpha: 0.30) : tint.withValues(alpha: 0.26);
    final bgBottom =
        isLightTint ? Colors.white.withValues(alpha: 0.10) : tint.withValues(alpha: 0.10);
    final borderColor = isLightTint
        ? Colors.white.withValues(alpha: 0.48)
        : tint.withValues(alpha: 0.35);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(corner),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bgTop, bgBottom],
        ),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: isLightTint
            ? null
            : [
                BoxShadow(
                  color: tint.withValues(alpha: 0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.06,
            left: size * 0.08,
            right: size * 0.08,
            height: size * 0.44,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.26),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.38),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(1, 1.5),
            child: Icon(
              icon,
              size: size * 0.52,
              color: isLightTint
                  ? Colors.black.withValues(alpha: 0.22)
                  : tint.withValues(alpha: 0.28),
            ),
          ),
          Icon(
            icon,
            size: size * 0.52,
            color: tint,
          ),
        ],
      ),
    );
  }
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
    final bg = containerColor ?? Colors.white.withValues(alpha: 0.16);
    return _PressBounce(
      pressedScale: 0.94,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: contentColor, size: 17),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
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
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
