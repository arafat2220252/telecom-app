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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surface,
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(
                      alpha: isDark ? 0.9 : 0.75,
                    ),
                    width: 1.0,
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 17,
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
        scheme.outlineVariant.withValues(alpha: isDark ? 0.75 : 0.65);

    final cardContent = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorder, width: 1.0),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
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

    final card = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.colors,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.24),
          width: 1.0,
        ),
        boxShadow: isDark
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
        borderRadius: BorderRadius.circular(22),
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
    final corner = size * 0.30;
    final bgColor = isLightTint
        ? Colors.white.withValues(alpha: 0.18)
        : tint.withValues(alpha: isDark ? 0.16 : 0.11);
    final borderColor = isLightTint
        ? Colors.white.withValues(alpha: 0.30)
        : tint.withValues(alpha: isDark ? 0.28 : 0.18);
    final iconColor = isLightTint
        ? Colors.white
        : Color.lerp(
            tint,
            isDark ? Colors.white : const Color(0xFF2B2E33),
            isDark ? 0.18 : 0.10,
          )!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(corner),
        color: bgColor,
        border: Border.all(color: borderColor, width: 1.0),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.50,
        color: iconColor,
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
    final bg = containerColor ?? Colors.white.withValues(alpha: 0.15);
    return _PressBounce(
      pressedScale: 0.95,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 0.9,
          ),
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
