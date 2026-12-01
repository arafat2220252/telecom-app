import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';

class DarkModeStarfallScope extends InheritedNotifier<Animation<double>> {
  const DarkModeStarfallScope({
    super.key,
    required Animation<double> animation,
    required super.child,
  }) : super(notifier: animation);

  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<DarkModeStarfallScope>()
        ?.notifier;
  }
}

class DarkModeStarfallHost extends StatefulWidget {
  const DarkModeStarfallHost({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<DarkModeStarfallHost> createState() => _DarkModeStarfallHostState();
}

class _DarkModeStarfallHostState extends State<DarkModeStarfallHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!isDark && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DarkModeStarfallScope(
      animation: _controller,
      child: widget.child,
    );
  }
}

class DarkModeStarfallBackdrop extends StatelessWidget {
  const DarkModeStarfallBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.brightness != Brightness.dark) {
      return child;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.gpBackgroundDark),
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: DarkModeStarfallLayer(
                key: Key('dark_mode_starfall_layer'),
              ),
            ),
          ),
        ),
        Theme(
          data: theme.copyWith(
            scaffoldBackgroundColor: Colors.transparent,
          ),
          child: child,
        ),
      ],
    );
  }
}

class DarkModeStarfallLayer extends StatefulWidget {
  const DarkModeStarfallLayer({super.key});

  @override
  State<DarkModeStarfallLayer> createState() => _DarkModeStarfallLayerState();
}

class _DarkModeStarfallLayerState extends State<DarkModeStarfallLayer>
    with SingleTickerProviderStateMixin {
  AnimationController? _fallbackController;

  @override
  void dispose() {
    _fallbackController?.dispose();
    super.dispose();
  }

  Animation<double> _resolveAnimation(BuildContext context) {
    final shared = DarkModeStarfallScope.maybeOf(context);
    if (shared != null) {
      return shared;
    }
    return _fallbackController ??= AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    final animation = _resolveAnimation(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _StarfallPainter(progress: animation.value),
          isComplex: true,
          willChange: true,
        );
      },
    );
  }
}

class _DriftingStarSpec {
  const _DriftingStarSpec({
    required this.xNorm,
    required this.yNorm,
    required this.radius,
    required this.fallCycles,
    required this.driftXCycles,
    required this.twinkleCycles,
    required this.twinklePhase,
    required this.baseAlpha,
    required this.color,
  });

  final double xNorm;
  final double yNorm;
  final double radius;
  final int fallCycles;
  final int driftXCycles;
  final int twinkleCycles;
  final double twinklePhase;
  final double baseAlpha;
  final Color color;
}

class _FallingStreakSpec {
  const _FallingStreakSpec({
    required this.startXNorm,
    required this.startYNorm,
    required this.deltaXNorm,
    required this.deltaYNorm,
    required this.tailLength,
    required this.cycles,
    required this.phaseOffset,
    required this.headRadius,
    required this.color,
  });

  final double startXNorm;
  final double startYNorm;
  final double deltaXNorm;
  final double deltaYNorm;
  final double tailLength;
  final int cycles;
  final double phaseOffset;
  final double headRadius;
  final Color color;
}

class _StarfallPainter extends CustomPainter {
  _StarfallPainter({required this.progress});

  final double progress;

  static final List<_DriftingStarSpec> _driftingStars = _buildDriftingStars();
  static const List<_FallingStreakSpec> _fallingStreaks = [
    _FallingStreakSpec(
      startXNorm: 0.14,
      startYNorm: -0.06,
      deltaXNorm: 0.28,
      deltaYNorm: 0.64,
      tailLength: 56,
      cycles: 4,
      phaseOffset: 0.04,
      headRadius: 1.9,
      color: Color(0xFFF5F8FF),
    ),
    _FallingStreakSpec(
      startXNorm: 0.78,
      startYNorm: -0.04,
      deltaXNorm: -0.22,
      deltaYNorm: 0.58,
      tailLength: 52,
      cycles: 4,
      phaseOffset: 0.24,
      headRadius: 1.8,
      color: Color(0xFFCDE6E2),
    ),
    _FallingStreakSpec(
      startXNorm: 0.48,
      startYNorm: 0.02,
      deltaXNorm: 0.24,
      deltaYNorm: 0.62,
      tailLength: 48,
      cycles: 5,
      phaseOffset: 0.42,
      headRadius: 1.6,
      color: Color(0xFFE7EEFA),
    ),
    _FallingStreakSpec(
      startXNorm: 0.88,
      startYNorm: 0.14,
      deltaXNorm: -0.26,
      deltaYNorm: 0.56,
      tailLength: 58,
      cycles: 3,
      phaseOffset: 0.57,
      headRadius: 2.0,
      color: Color(0xFFF8F2DF),
    ),
    _FallingStreakSpec(
      startXNorm: 0.28,
      startYNorm: 0.18,
      deltaXNorm: 0.25,
      deltaYNorm: 0.55,
      tailLength: 44,
      cycles: 5,
      phaseOffset: 0.73,
      headRadius: 1.6,
      color: Color(0xFFD5EDE9),
    ),
    _FallingStreakSpec(
      startXNorm: 0.64,
      startYNorm: -0.05,
      deltaXNorm: -0.18,
      deltaYNorm: 0.66,
      tailLength: 50,
      cycles: 4,
      phaseOffset: 0.89,
      headRadius: 1.7,
      color: Color(0xFFFFFFFF),
    ),
  ];

  static List<_DriftingStarSpec> _buildDriftingStars() {
    final rng = math.Random(2026);
    const palette = [
      Color(0xFFF5F7FA),
      Color(0xFFD6E4F0),
      Color(0xFFB5DDD6),
      Color(0xFFF2E8CF),
    ];
    return List<_DriftingStarSpec>.generate(44, (index) {
      final isForeground = index % 5 == 0;
      return _DriftingStarSpec(
        xNorm: rng.nextDouble(),
        yNorm: rng.nextDouble(),
        radius: isForeground
            ? 1.35 + rng.nextDouble() * 0.65
            : 0.65 + rng.nextDouble() * 0.75,
        fallCycles: isForeground ? 2 : 1,
        driftXCycles: rng.nextBool() ? 1 : 0,
        twinkleCycles: 6 + (index % 5) * 2,
        twinklePhase: rng.nextDouble() * math.pi * 2,
        baseAlpha: isForeground
            ? 0.42 + rng.nextDouble() * 0.28
            : 0.20 + rng.nextDouble() * 0.24,
        color: palette[index % palette.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()..style = PaintingStyle.fill;
    final haloPaint = Paint()..style = PaintingStyle.fill;

    // 1. Slowly falling background field of subtle twinkling stars
    for (final star in _driftingStars) {
      final xFrac = (star.xNorm + progress * star.driftXCycles * 0.14) % 1.0;
      final yFrac = (star.yNorm + progress * star.fallCycles) % 1.0;
      final cx = xFrac * size.width;
      final cy = -12 + yFrac * (size.height + 24);

      final twinkle = 0.62 +
          0.38 *
              math.sin(
                star.twinklePhase +
                    progress * 2 * math.pi * star.twinkleCycles,
              );
      final alpha = (star.baseAlpha * twinkle).clamp(0.08, 0.85);

      if (star.radius >= 1.3) {
        haloPaint.color = star.color.withValues(alpha: alpha * 0.24);
        canvas.drawCircle(Offset(cx, cy), star.radius * 2.5, haloPaint);
      }

      paint.color = star.color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(cx, cy), star.radius, paint);
    }

    // 2. Gentle slow shooting stars with soft fading trails
    final tailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final streak in _fallingStreaks) {
      final cycleProgress =
          (progress * streak.cycles + streak.phaseOffset) % 1.0;
      const activeWindow = 0.44;
      if (cycleProgress > activeWindow) continue;

      final localT = cycleProgress / activeWindow;
      final easedT = Curves.easeInOutSine.transform(localT);

      // Smooth fade in and fade out over the streak trajectory
      final fade = math.sin(localT * math.pi);
      if (fade <= 0.02) continue;

      final headX =
          (streak.startXNorm + streak.deltaXNorm * easedT) * size.width;
      final headY =
          (streak.startYNorm + streak.deltaYNorm * easedT) * size.height;

      final vx = streak.deltaXNorm * size.width;
      final vy = streak.deltaYNorm * size.height;
      final vLen = math.sqrt(vx * vx + vy * vy);
      if (vLen <= 0.001) continue;

      final ux = vx / vLen;
      final uy = vy / vLen;
      final tailLen = streak.tailLength * (0.45 + 0.55 * fade);
      final tailStart = Offset(headX - ux * tailLen, headY - uy * tailLen);
      final head = Offset(headX, headY);

      tailPaint
        ..strokeWidth = streak.headRadius * 1.15
        ..shader = LinearGradient(
          colors: [
            streak.color.withValues(alpha: 0.0),
            streak.color.withValues(alpha: 0.18 * fade),
            streak.color.withValues(alpha: 0.68 * fade),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromPoints(tailStart, head));

      canvas.drawLine(tailStart, head, tailPaint);

      // Soft starlight glow & crisp core
      haloPaint.color = streak.color.withValues(alpha: 0.22 * fade);
      canvas.drawCircle(head, streak.headRadius * 3.1, haloPaint);

      paint.color = streak.color.withValues(alpha: 0.88 * fade);
      canvas.drawCircle(head, streak.headRadius, paint);

      // Subtle 4-point glint on the falling star head
      final glintRadius = streak.headRadius * 2.6 * fade;
      final glintPaint = Paint()
        ..color = streak.color.withValues(alpha: 0.42 * fade)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(head.dx - glintRadius, head.dy),
        Offset(head.dx + glintRadius, head.dy),
        glintPaint,
      );
      canvas.drawLine(
        Offset(head.dx, head.dy - glintRadius),
        Offset(head.dx, head.dy + glintRadius),
        glintPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarfallPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
