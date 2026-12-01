import 'dart:async';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class NetworkDiagnosticsScreen extends StatefulWidget {
  const NetworkDiagnosticsScreen({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  State<NetworkDiagnosticsScreen> createState() =>
      _NetworkDiagnosticsScreenState();
}

class _NetworkDiagnosticsScreenState extends State<NetworkDiagnosticsScreen>
    with SingleTickerProviderStateMixin {
  Timer? _testTimer;
  bool _isTesting = false;
  double _downloadMbps = 142.8;
  double _uploadMbps = 38.4;
  int _pingMs = 14;
  double _testProgress = 1.0;
  String _selectedIssue = 'Slow 5G Speed';
  String? _ticketMessage;

  static const _issueOptions = [
    'Slow 5G Speed',
    'Indoor Signal Drop',
    'Call Quality Issue',
    'VoLTE / APN Sync',
  ];

  @override
  void dispose() {
    _testTimer?.cancel();
    super.dispose();
  }

  void _startSpeedTest() {
    if (_isTesting) return;
    _testTimer?.cancel();
    setState(() {
      _isTesting = true;
      _testProgress = 0.05;
      _downloadMbps = 0.0;
      _uploadMbps = 0.0;
      _pingMs = 0;
    });

    var step = 0;
    _testTimer = Timer.periodic(const Duration(milliseconds: 140), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      step++;
      final progress = (step / 14.0).clamp(0.0, 1.0);
      setState(() {
        _testProgress = progress;
        _pingMs = 11 + (step % 4);
        _downloadMbps = (168.4 * math.sin(progress * math.pi * 0.5)) +
            (step % 3) * 2.1;
        _uploadMbps = progress > 0.45
            ? (46.2 * ((progress - 0.45) / 0.55))
            : 4.5 * progress;
        if (step >= 14) {
          _isTesting = false;
          _downloadMbps = 172.4;
          _uploadMbps = 46.8;
          _pingMs = 12;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: '5G & Network Care',
            subtitle: 'Live speed diagnostics & coverage health',
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                WalletGradientCard(
                  colors: const [
                    AppColors.walletNavyDeep,
                    AppColors.walletNavyMid,
                    AppColors.walletBlueElectric,
                  ],
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: ShapeDecoration(
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.gpGreenAccent,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '5G NR n78  |  -76 dBm',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Dhaka North Node #412',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 170,
                        height: 112,
                        child: CustomPaint(
                          painter: _SpeedArcPainter(
                            progress: (_downloadMbps / 220.0).clamp(0.0, 1.0),
                            accent: AppColors.gpGreenAccent,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 14),
                                Text(
                                  _downloadMbps.toStringAsFixed(1),
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  _isTesting
                                      ? 'Testing (${(_testProgress * 100).round()}%)'
                                      : 'Mbps Download',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color:
                                        Colors.white.withValues(alpha: 0.82),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _SignalStatTile(
                              label: 'UPLOAD',
                              value: '${_uploadMbps.toStringAsFixed(1)} Mbps',
                            ),
                          ),
                          Expanded(
                            child: _SignalStatTile(
                              label: 'LATENCY',
                              value: '$_pingMs ms',
                            ),
                          ),
                          const Expanded(
                            child: _SignalStatTile(
                              label: 'VO-LTE',
                              value: 'HD Active',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton.icon(
                          onPressed: _isTesting ? null : _startSpeedTest,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gpGreenAccent,
                            foregroundColor: Colors.white,
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: Icon(
                            _isTesting
                                ? CupertinoIcons.waveform
                                : CupertinoIcons.speedometer,
                            size: 18,
                          ),
                          label: Text(
                            _isTesting
                                ? 'Running 5G Diagnostic...'
                                : 'Run Live Speed Test',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'SIM & Tower Health',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const _HealthCheckRow(
                        icon: CupertinoIcons.antenna_radiowaves_left_right,
                        tint: AppColors.gpGreenAccent,
                        title: '5G NSA / 4G+ Carrier Aggregation',
                        status: 'Optimal',
                      ),
                      const Divider(height: 20),
                      const _HealthCheckRow(
                        icon: CupertinoIcons.phone_circle,
                        tint: AppColors.gpCyanPrimary,
                        title: 'HD Voice & VoLTE Registration',
                        status: 'Ready',
                      ),
                      const Divider(height: 20),
                      const _HealthCheckRow(
                        icon: CupertinoIcons.shield_lefthalf_fill,
                        tint: AppColors.walletPurpleAccent,
                        title: 'SIM APN & DNS Security',
                        status: 'Verified',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Report Network Experience',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Submit live cell telemetry directly to GP Engineering',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _issueOptions.map((issue) {
                          final selected = _selectedIssue == issue;
                          return ChoiceChip(
                            label: Text(
                              issue,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: selected ? scheme.onPrimary : null,
                              ),
                            ),
                            selected: selected,
                            selectedColor: scheme.primary,
                            onSelected: (_) =>
                                setState(() => _selectedIssue = issue),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final ticketId =
                                'GP-NET-${DateTime.now().millisecond + 100}';
                            setState(() {
                              _ticketMessage =
                                  'Ticket $ticketId logged for "$_selectedIssue" at Node #412.';
                            });
                          },
                          icon: const Icon(CupertinoIcons.paperplane, size: 17),
                          label: const Text('Submit Diagnostic Ticket'),
                          style: OutlinedButton.styleFrom(
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      if (_ticketMessage != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: ShapeDecoration(
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            color: AppColors.gpGreenAccent
                                .withValues(alpha: 0.14),
                          ),
                          child: Text(
                            _ticketMessage!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.gpGreenAccent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedArcPainter extends CustomPainter {
  const _SpeedArcPainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.72);
    final radius = size.width * 0.42;
    const startAngle = math.pi * 0.90;
    const sweepTotal = math.pi * 1.20;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 9,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal * progress,
      false,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 9,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeedArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SignalStatTile extends StatelessWidget {
  const _SignalStatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            letterSpacing: 0.6,
            color: Colors.white.withValues(alpha: 0.70),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _HealthCheckRow extends StatelessWidget {
  const _HealthCheckRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.status,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        WalletIconBadge(icon: icon, tint: tint, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: ShapeDecoration(
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            color: tint.withValues(alpha: 0.14),
          ),
          child: Text(
            status,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: tint,
            ),
          ),
        ),
      ],
    );
  }
}
