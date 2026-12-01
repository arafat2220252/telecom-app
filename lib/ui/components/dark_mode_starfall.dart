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
          painter: _MeteorShowerPainter(progress: animation.value),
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

class _MeteorSpec {
  const _MeteorSpec({
    required this.startXNorm,
    required this.startYNorm,
    required this.deltaXNorm,
    required this.deltaYNorm,
    required this.tailLength,
    required this.cycles,
    required this.phaseOffset,
    required this.activeWindow,
    required this.headRadius,
    required this.ionColor,
    required this.hasSparks,
  });

  final double startXNorm;
  final double startYNorm;
  final double deltaXNorm;
  final double deltaYNorm;
  final double tailLength;
  final int cycles;
  final double phaseOffset;
  final double activeWindow;
  final double headRadius;
  final Color ionColor;
  final bool hasSparks;
}

class _MeteorShowerPainter extends CustomPainter {
  _MeteorShowerPainter({required this.progress});

  final double progress;

  static final List<_DriftingStarSpec> _driftingStars = _buildDriftingStars();

  // Shared radiant angle (meteors shower from upper-right sky toward lower-left
  // with subtle realistic angular variance, variable tail length, and sparks).
  static const List<_MeteorSpec> _meteors = [
    _MeteorSpec(
      startXNorm: 0.92,
      startYNorm: -0.05,
      deltaXNorm: -0.52,
      deltaYNorm: 0.44,
      tailLength: 135,
      cycles: 7,
      phaseOffset: 0.03,
      activeWindow: 0.28,
      headRadius: 2.1,
      ionColor: Color(0xFFB5E6E1),
      hasSparks: true,
    ),
    _MeteorSpec(
      startXNorm: 0.62,
      startYNorm: -0.06,
      deltaXNorm: -0.44,
      deltaYNorm: 0.37,
      tailLength: 96,
      cycles: 9,
      phaseOffset: 0.14,
      activeWindow: 0.24,
      headRadius: 1.6,
      ionColor: Color(0xFFD6E5FF),
      hasSparks: false,
    ),
    _MeteorSpec(
      startXNorm: 1.05,
      startYNorm: 0.14,
      deltaXNorm: -0.58,
      deltaYNorm: 0.47,
      tailLength: 152,
      cycles: 6,
      phaseOffset: 0.26,
      activeWindow: 0.30,
      headRadius: 2.3,
      ionColor: Color(0xFFFFE4B5),
      hasSparks: true,
    ),
    _MeteorSpec(
      startXNorm: 0.46,
      startYNorm: 0.04,
      deltaXNorm: -0.38,
      deltaYNorm: 0.33,
      tailLength: 82,
      cycles: 10,
      phaseOffset: 0.37,
      activeWindow: 0.22,
      headRadius: 1.4,
      ionColor: Color(0xFFCDE6F5),
      hasSparks: false,
    ),
    _MeteorSpec(
      startXNorm: 0.84,
      startYNorm: 0.28,
      deltaXNorm: -0.54,
      deltaYNorm: 0.43,
      tailLength: 128,
      cycles: 8,
      phaseOffset: 0.48,
      activeWindow: 0.26,
      headRadius: 1.9,
      ionColor: Color(0xFF9ED8D1),
      hasSparks: true,
    ),
    _MeteorSpec(
      startXNorm: 1.02,
      startYNorm: 0.42,
      deltaXNorm: -0.48,
      deltaYNorm: 0.39,
      tailLength: 108,
      cycles: 7,
      phaseOffset: 0.59,
      activeWindow: 0.25,
      headRadius: 1.8,
      ionColor: Color(0xFFE3ECFF),
      hasSparks: false,
    ),
    _MeteorSpec(
      startXNorm: 0.72,
      startYNorm: -0.04,
      deltaXNorm: -0.56,
      deltaYNorm: 0.46,
      tailLength: 146,
      cycles: 6,
      phaseOffset: 0.71,
      activeWindow: 0.28,
      headRadius: 2.2,
      ionColor: Color(0xFFBEE9E4),
      hasSparks: true,
    ),
    _MeteorSpec(
      startXNorm: 0.38,
      startYNorm: 0.26,
      deltaXNorm: -0.42,
      deltaYNorm: 0.35,
      tailLength: 92,
      cycles: 9,
      phaseOffset: 0.82,
      activeWindow: 0.23,
      headRadius: 1.5,
      ionColor: Color(0xFFF6E6C9),
      hasSparks: false,
    ),
    _MeteorSpec(
      startXNorm: 0.96,
      startYNorm: 0.58,
      deltaXNorm: -0.50,
      deltaYNorm: 0.41,
      tailLength: 118,
      cycles: 8,
      phaseOffset: 0.91,
      activeWindow: 0.26,
      headRadius: 1.85,
      ionColor: Color(0xFFD5E6FA),
      hasSparks: true,
    ),
    _MeteorSpec(
      startXNorm: 0.54,
      startYNorm: 0.44,
      deltaXNorm: -0.46,
      deltaYNorm: 0.38,
      tailLength: 104,
      cycles: 7,
      phaseOffset: 0.65,
      activeWindow: 0.24,
      headRadius: 1.65,
      ionColor: Color(0xFFB5E3DC),
      hasSparks: false,
    ),
  ];

  static List<_DriftingStarSpec> _buildDriftingStars() {
    final rng = math.Random(2026);
    const palette = [
      Color(0xFFF5F7FA),
      Color(0xFFD4E4F4),
      Color(0xFFAAD8D0),
      Color(0xFFF3E6CA),
    ];
    return List<_DriftingStarSpec>.generate(56, (index) {
      final isForeground = index % 6 == 0;
      return _DriftingStarSpec(
        xNorm: rng.nextDouble(),
        yNorm: rng.nextDouble(),
        radius: isForeground
            ? 1.2 + rng.nextDouble() * 0.55
            : 0.55 + rng.nextDouble() * 0.65,
        fallCycles: isForeground ? 2 : 1,
        driftXCycles: index % 3 == 0 ? 1 : 0,
        twinkleCycles: 6 + (index % 5) * 2,
        twinklePhase: rng.nextDouble() * math.pi * 2,
        baseAlpha: isForeground
            ? 0.42 + rng.nextDouble() * 0.28
            : 0.16 + rng.nextDouble() * 0.22,
        color: palette[index % palette.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Subtle deep-night celestial haze at ultra-low opacity over OLED black
    final nebulaCenter = Offset(size.width * 0.72, size.height * 0.22);
    canvas.drawCircle(
      nebulaCenter,
      size.width * 0.68,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF1A3A3A).withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: nebulaCenter, radius: size.width * 0.68),
        ),
    );

    final starPaint = Paint()..style = PaintingStyle.fill;
    final haloPaint = Paint()..style = PaintingStyle.fill;

    // 1. Multi-depth twinkling night stars drifting slowly downward
    for (final star in _driftingStars) {
      final xFrac = (star.xNorm - progress * star.driftXCycles * 0.10 + 1.0) % 1.0;
      final yFrac = (star.yNorm + progress * star.fallCycles) % 1.0;
      final cx = xFrac * size.width;
      final cy = -10 + yFrac * (size.height + 20);

      final twinkle = 0.55 +
          0.45 *
              math.sin(
                star.twinklePhase +
                    progress * 2 * math.pi * star.twinkleCycles,
              );
      final alpha = (star.baseAlpha * twinkle).clamp(0.06, 0.85);

      if (star.radius >= 1.2) {
        haloPaint.color = star.color.withValues(alpha: alpha * 0.20);
        canvas.drawCircle(Offset(cx, cy), star.radius * 2.4, haloPaint);
      }

      starPaint.color = star.color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(cx, cy), star.radius, starPaint);
    }

    // 2. Realistic diagonal meteor shower streaks with plasma sheath & ember sparks
    final ionTrailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final coreTrailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final glintPaint = Paint()
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    for (final meteor in _meteors) {
      final cycleProgress =
          (progress * meteor.cycles + meteor.phaseOffset) % 1.0;
      if (cycleProgress > meteor.activeWindow) continue;

      final localT = cycleProgress / meteor.activeWindow;
      // Meteors accelerate smoothly as they enter and burn out near the end
      final travelT = Curves.easeOutCubic.transform(localT);
      // Fast brighten on entry, longer fade-out tail
      final intensity = math.pow(math.sin(localT * math.pi), 0.72).toDouble();
      if (intensity <= 0.02) continue;

      final headX =
          (meteor.startXNorm + meteor.deltaXNorm * travelT) * size.width;
      final headY =
          (meteor.startYNorm + meteor.deltaYNorm * travelT) * size.height;

      final vx = meteor.deltaXNorm * size.width;
      final vy = meteor.deltaYNorm * size.height;
      final vLen = math.sqrt(vx * vx + vy * vy);
      if (vLen <= 0.001) continue;

      final ux = vx / vLen;
      final uy = vy / vLen;
      final tailLen = meteor.tailLength * (0.35 + 0.65 * intensity);
      final tailStart = Offset(headX - ux * tailLen, headY - uy * tailLen);
      final head = Offset(headX, headY);
      final shaderRect = Rect.fromPoints(tailStart, head);

      // Outer atmospheric ionization sheath
      ionTrailPaint
        ..strokeWidth = meteor.headRadius * 2.7
        ..shader = LinearGradient(
          colors: [
            meteor.ionColor.withValues(alpha: 0.0),
            meteor.ionColor.withValues(alpha: 0.10 * intensity),
            meteor.ionColor.withValues(alpha: 0.34 * intensity),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(shaderRect);
      canvas.drawLine(tailStart, head, ionTrailPaint);

      // Sharp incandescent inner ablation trail
      final innerTailStart = Offset(
        headX - ux * (tailLen * 0.78),
        headY - uy * (tailLen * 0.78),
      );
      coreTrailPaint
        ..strokeWidth = meteor.headRadius * 1.05
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            meteor.ionColor.withValues(alpha: 0.32 * intensity),
            Colors.white.withValues(alpha: 0.92 * intensity),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromPoints(innerTailStart, head));
      canvas.drawLine(innerTailStart, head, coreTrailPaint);

      // Ablation ember sparks shedding behind bright meteors
      if (meteor.hasSparks && intensity > 0.35) {
        for (var s = 1; s <= 3; s++) {
          final sparkBack = 10.0 * s + (localT * 18.0 * s);
          final lateral = (s.isEven ? 1.0 : -1.0) * (1.8 + s * 0.9);
          final sx = headX - ux * sparkBack - uy * lateral;
          final sy = headY - uy * sparkBack + ux * lateral;
          final sparkAlpha = (0.55 - s * 0.14) * intensity;
          if (sparkAlpha > 0.04) {
            starPaint.color = meteor.ionColor.withValues(alpha: sparkAlpha);
            canvas.drawCircle(Offset(sx, sy), 0.95 - s * 0.15, starPaint);
          }
        }
      }

      // Meteor head corona + blazing white core
      haloPaint.color = meteor.ionColor.withValues(alpha: 0.26 * intensity);
      canvas.drawCircle(head, meteor.headRadius * 3.4, haloPaint);

      starPaint.color = Colors.white.withValues(alpha: 0.95 * intensity);
      canvas.drawCircle(head, meteor.headRadius, starPaint);

      // Crisp 4-point diffraction spike
      final glintRadius = meteor.headRadius * 2.8 * intensity;
      glintPaint.color = Colors.white.withValues(alpha: 0.45 * intensity);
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
  bool shouldRepaint(covariant _MeteorShowerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
