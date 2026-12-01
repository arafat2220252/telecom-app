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
      duration: const Duration(seconds: 72),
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
      duration: const Duration(seconds: 72),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    final animation = _resolveAnimation(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _StarlightAndMeteorPainter(progress: animation.value),
          isComplex: true,
          willChange: true,
        );
      },
    );
  }
}

class _StarSpec {
  const _StarSpec({
    required this.xNorm,
    required this.yNorm,
    required this.radius,
    required this.fallCycles,
    required this.driftXCycles,
    required this.twinkleCycles,
    required this.twinklePhase,
    required this.baseAlpha,
    required this.color,
    required this.isBrightMagnitude,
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
  final bool isBrightMagnitude;
}

class _FallingStarSpec {
  const _FallingStarSpec({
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

class _StarlightAndMeteorPainter extends CustomPainter {
  _StarlightAndMeteorPainter({required this.progress});

  final double progress;

  static final List<_StarSpec> _stars = _buildStars();

  // Staggered realistic meteors & falling stars crossing the dark sky
  static const List<_FallingStarSpec> _fallingStars = [
    _FallingStarSpec(
      startXNorm: 0.94,
      startYNorm: -0.04,
      deltaXNorm: -0.54,
      deltaYNorm: 0.44,
      tailLength: 145,
      cycles: 9,
      phaseOffset: 0.02,
      activeWindow: 0.30,
      headRadius: 2.0,
      ionColor: Color(0xFFAADCD5),
      hasSparks: true,
    ),
    _FallingStarSpec(
      startXNorm: 0.64,
      startYNorm: -0.05,
      deltaXNorm: -0.45,
      deltaYNorm: 0.38,
      tailLength: 105,
      cycles: 11,
      phaseOffset: 0.11,
      activeWindow: 0.25,
      headRadius: 1.55,
      ionColor: Color(0xFFD5E6FF),
      hasSparks: false,
    ),
    _FallingStarSpec(
      startXNorm: 1.04,
      startYNorm: 0.14,
      deltaXNorm: -0.60,
      deltaYNorm: 0.48,
      tailLength: 162,
      cycles: 8,
      phaseOffset: 0.21,
      activeWindow: 0.31,
      headRadius: 2.25,
      ionColor: Color(0xFFFFE5B8),
      hasSparks: true,
    ),
    _FallingStarSpec(
      startXNorm: 0.46,
      startYNorm: 0.03,
      deltaXNorm: -0.39,
      deltaYNorm: 0.34,
      tailLength: 88,
      cycles: 12,
      phaseOffset: 0.31,
      activeWindow: 0.23,
      headRadius: 1.35,
      ionColor: Color(0xFFCDE7F6),
      hasSparks: false,
    ),
    _FallingStarSpec(
      startXNorm: 0.86,
      startYNorm: 0.25,
      deltaXNorm: -0.55,
      deltaYNorm: 0.44,
      tailLength: 134,
      cycles: 9,
      phaseOffset: 0.41,
      activeWindow: 0.28,
      headRadius: 1.9,
      ionColor: Color(0xFF9DD9D2),
      hasSparks: true,
    ),
    _FallingStarSpec(
      startXNorm: 1.03,
      startYNorm: 0.40,
      deltaXNorm: -0.50,
      deltaYNorm: 0.40,
      tailLength: 116,
      cycles: 10,
      phaseOffset: 0.50,
      activeWindow: 0.26,
      headRadius: 1.75,
      ionColor: Color(0xFFE6EEFF),
      hasSparks: false,
    ),
    _FallingStarSpec(
      startXNorm: 0.74,
      startYNorm: -0.04,
      deltaXNorm: -0.57,
      deltaYNorm: 0.46,
      tailLength: 150,
      cycles: 8,
      phaseOffset: 0.60,
      activeWindow: 0.29,
      headRadius: 2.15,
      ionColor: Color(0xFFBBE9E3),
      hasSparks: true,
    ),
    _FallingStarSpec(
      startXNorm: 0.38,
      startYNorm: 0.22,
      deltaXNorm: -0.42,
      deltaYNorm: 0.35,
      tailLength: 94,
      cycles: 11,
      phaseOffset: 0.70,
      activeWindow: 0.24,
      headRadius: 1.45,
      ionColor: Color(0xFFF6E7CA),
      hasSparks: false,
    ),
    _FallingStarSpec(
      startXNorm: 0.96,
      startYNorm: 0.56,
      deltaXNorm: -0.52,
      deltaYNorm: 0.42,
      tailLength: 124,
      cycles: 9,
      phaseOffset: 0.79,
      activeWindow: 0.27,
      headRadius: 1.85,
      ionColor: Color(0xFFD6E8FA),
      hasSparks: true,
    ),
    _FallingStarSpec(
      startXNorm: 0.55,
      startYNorm: 0.42,
      deltaXNorm: -0.47,
      deltaYNorm: 0.39,
      tailLength: 106,
      cycles: 10,
      phaseOffset: 0.87,
      activeWindow: 0.25,
      headRadius: 1.6,
      ionColor: Color(0xFFB7E4DC),
      hasSparks: false,
    ),
    _FallingStarSpec(
      startXNorm: 0.82,
      startYNorm: 0.10,
      deltaXNorm: -0.48,
      deltaYNorm: 0.39,
      tailLength: 112,
      cycles: 10,
      phaseOffset: 0.94,
      activeWindow: 0.26,
      headRadius: 1.7,
      ionColor: Color(0xFFFFFFFF),
      hasSparks: false,
    ),
    _FallingStarSpec(
      startXNorm: 0.28,
      startYNorm: 0.08,
      deltaXNorm: -0.34,
      deltaYNorm: 0.29,
      tailLength: 78,
      cycles: 13,
      phaseOffset: 0.54,
      activeWindow: 0.21,
      headRadius: 1.25,
      ionColor: Color(0xFFD5E6FF),
      hasSparks: false,
    ),
  ];

  static List<_StarSpec> _buildStars() {
    final rng = math.Random(2026);
    // Realistic astronomical stellar temperature palette
    const palette = [
      Color(0xFFFFFFFF), // Type A crisp white
      Color(0xFFCFE4FF), // Type B cool sapphire
      Color(0xFFFFF6E3), // Type G solar ivory
      Color(0xFFFFE1B3), // Type K warm gold
      Color(0xFFB2DFD8), // Faint celestial mint
    ];
    return List<_StarSpec>.generate(78, (index) {
      final isBright = index % 9 == 0;
      final isMid = index % 3 == 0;
      return _StarSpec(
        xNorm: rng.nextDouble(),
        yNorm: rng.nextDouble(),
        radius: isBright
            ? 1.35 + rng.nextDouble() * 0.55
            : isMid
                ? 0.85 + rng.nextDouble() * 0.45
                : 0.45 + rng.nextDouble() * 0.45,
        fallCycles: isBright ? 2 : 1,
        driftXCycles: index % 4 == 0 ? 1 : 0,
        twinkleCycles: 7 + (index % 7) * 2,
        twinklePhase: rng.nextDouble() * math.pi * 2,
        baseAlpha: isBright
            ? 0.56 + rng.nextDouble() * 0.28
            : isMid
                ? 0.30 + rng.nextDouble() * 0.24
                : 0.14 + rng.nextDouble() * 0.18,
        color: palette[index % palette.length],
        isBrightMagnitude: isBright,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Subtle deep-space atmospheric horizon haze over pure OLED black
    final nebulaCenter = Offset(size.width * 0.76, size.height * 0.18);
    canvas.drawCircle(
      nebulaCenter,
      size.width * 0.74,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF1A3A3A).withValues(alpha: 0.10),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: nebulaCenter, radius: size.width * 0.74),
        ),
    );

    final starPaint = Paint()..style = PaintingStyle.fill;
    final haloPaint = Paint()..style = PaintingStyle.fill;
    final spikePaint = Paint()
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;

    // 1. Multi-magnitude realistic starlight slowly drifting downward
    for (final star in _stars) {
      final xFrac =
          (star.xNorm - progress * star.driftXCycles * 0.08 + 1.0) % 1.0;
      final yFrac = (star.yNorm + progress * star.fallCycles) % 1.0;
      final cx = xFrac * size.width;
      final cy = -10 + yFrac * (size.height + 20);

      // Asymmetric organic scintillation curve
      final wave1 = math.sin(
        star.twinklePhase + progress * 2 * math.pi * star.twinkleCycles,
      );
      final wave2 = math.cos(
        star.twinklePhase * 1.7 +
            progress * 2 * math.pi * (star.twinkleCycles + 3),
      );
      final twinkle = 0.58 + 0.28 * wave1 + 0.14 * wave2;
      final alpha = (star.baseAlpha * twinkle).clamp(0.06, 0.94);

      if (star.isBrightMagnitude) {
        haloPaint.color = star.color.withValues(alpha: alpha * 0.22);
        canvas.drawCircle(Offset(cx, cy), star.radius * 2.8, haloPaint);

        final flare = star.radius * 3.1 * (0.65 + 0.35 * twinkle);
        spikePaint.color = star.color.withValues(alpha: alpha * 0.34);
        canvas.drawLine(
          Offset(cx - flare, cy),
          Offset(cx + flare, cy),
          spikePaint,
        );
        canvas.drawLine(
          Offset(cx, cy - flare),
          Offset(cx, cy + flare),
          spikePaint,
        );
      }

      starPaint.color = star.color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(cx, cy), star.radius, starPaint);
    }

    // 2. Realistic falling stars / meteors with plasma sheath & ember sparks
    final ionTrailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final coreTrailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final glintPaint = Paint()
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    for (final meteor in _fallingStars) {
      final cycleProgress =
          (progress * meteor.cycles + meteor.phaseOffset) % 1.0;
      if (cycleProgress > meteor.activeWindow) continue;

      final localT = cycleProgress / meteor.activeWindow;
      final travelT = Curves.easeOutCubic.transform(localT);
      final intensity = math.pow(math.sin(localT * math.pi), 0.7).toDouble();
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

      // Outer atmospheric ionization wake
      ionTrailPaint
        ..strokeWidth = meteor.headRadius * 2.6
        ..shader = LinearGradient(
          colors: [
            meteor.ionColor.withValues(alpha: 0.0),
            meteor.ionColor.withValues(alpha: 0.12 * intensity),
            meteor.ionColor.withValues(alpha: 0.36 * intensity),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(shaderRect);
      canvas.drawLine(tailStart, head, ionTrailPaint);

      // Incandescent inner ablation streak
      final innerTailStart = Offset(
        headX - ux * (tailLen * 0.78),
        headY - uy * (tailLen * 0.78),
      );
      coreTrailPaint
        ..strokeWidth = meteor.headRadius * 1.05
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            meteor.ionColor.withValues(alpha: 0.36 * intensity),
            Colors.white.withValues(alpha: 0.94 * intensity),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromPoints(innerTailStart, head));
      canvas.drawLine(innerTailStart, head, coreTrailPaint);

      // Ablation ember sparks shedding behind bright meteors
      if (meteor.hasSparks && intensity > 0.35) {
        for (var s = 1; s <= 3; s++) {
          final sparkBack = 10.0 * s + (localT * 18.0 * s);
          final lateral = (s.isEven ? 1.0 : -1.0) * (1.7 + s * 0.85);
          final sx = headX - ux * sparkBack - uy * lateral;
          final sy = headY - uy * sparkBack + ux * lateral;
          final sparkAlpha = (0.58 - s * 0.14) * intensity;
          if (sparkAlpha > 0.04) {
            starPaint.color = meteor.ionColor.withValues(alpha: sparkAlpha);
            canvas.drawCircle(Offset(sx, sy), 0.95 - s * 0.15, starPaint);
          }
        }
      }

      // Meteor head corona & blazing core
      haloPaint.color = meteor.ionColor.withValues(alpha: 0.28 * intensity);
      canvas.drawCircle(head, meteor.headRadius * 3.5, haloPaint);

      starPaint.color = Colors.white.withValues(alpha: 0.96 * intensity);
      canvas.drawCircle(head, meteor.headRadius, starPaint);

      final glintRadius = meteor.headRadius * 2.9 * intensity;
      glintPaint.color = Colors.white.withValues(alpha: 0.48 * intensity);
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
  bool shouldRepaint(covariant _StarlightAndMeteorPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
