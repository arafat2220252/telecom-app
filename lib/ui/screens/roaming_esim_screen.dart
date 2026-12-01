import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class _RoamingRegion {
  const _RoamingRegion({
    required this.country,
    required this.code,
    required this.packTitle,
    required this.rateInfo,
    required this.priceBdt,
  });

  final String country;
  final String code;
  final String packTitle;
  final String rateInfo;
  final double priceBdt;
}

class RoamingEsimScreen extends StatefulWidget {
  const RoamingEsimScreen({
    super.key,
    required this.mainBalanceBdt,
    required this.esimActive,
    required this.roamingEnabled,
    required this.selectedCountry,
    required this.onActivateRoaming,
    required this.onToggleEsim,
    required this.onBack,
  });

  final double mainBalanceBdt;
  final bool esimActive;
  final bool roamingEnabled;
  final String selectedCountry;
  final ActionResult Function({
    required String country,
    required String packTitle,
    required double priceBdt,
  }) onActivateRoaming;
  final ActionResult Function() onToggleEsim;
  final VoidCallback onBack;

  @override
  State<RoamingEsimScreen> createState() => _RoamingEsimScreenState();
}

class _RoamingEsimScreenState extends State<RoamingEsimScreen> {
  static const _regions = [
    _RoamingRegion(
      country: 'Saudi Arabia',
      code: 'SA',
      packTitle: 'Umrah 5 GB + 60 Mins',
      rateInfo: '7 Days  |  5G/4G Partner Network',
      priceBdt: 399.0,
    ),
    _RoamingRegion(
      country: 'UAE',
      code: 'AE',
      packTitle: 'Dubai Travel 3 GB Pass',
      rateInfo: '5 Days  |  Etisalat & du 5G',
      priceBdt: 349.0,
    ),
    _RoamingRegion(
      country: 'Singapore',
      code: 'SG',
      packTitle: 'ASEAN 4 GB Data Pass',
      rateInfo: '7 Days  |  Singtel 5G',
      priceBdt: 299.0,
    ),
    _RoamingRegion(
      country: 'United Kingdom',
      code: 'UK',
      packTitle: 'Europe & UK 5 GB Pass',
      rateInfo: '10 Days  |  Vodafone & EE',
      priceBdt: 499.0,
    ),
  ];

  late String _activeCountry;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _activeCountry = widget.selectedCountry;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final region = _regions.firstWhere(
      (r) => r.country == _activeCountry,
      orElse: () => _regions.first,
    );

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Roaming & Digital eSIM',
            subtitle: 'Global travel packs & instant QR SIM',
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                WalletGradientCard(
                  child: Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(6),
                        decoration: ShapeDecoration(
                          shape: ContinuousRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          color: Colors.white,
                        ),
                        child: CustomPaint(
                          painter: _QrMatrixPainter(active: widget.esimActive),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.esimActive
                                  ? 'DIGITAL ESIM ACTIVE'
                                  : 'DIGITAL ESIM READY',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: widget.esimActive
                                    ? AppColors.gpGreenAccent
                                    : Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'EID: 8988017004129850',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Dual-SIM 5G standby with zero physical card swap.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.80),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                WalletSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      WalletIconBadge(
                        icon: CupertinoIcons.qrcode,
                        tint: widget.esimActive
                            ? AppColors.gpGreenAccent
                            : scheme.primary,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Instant eSIM Provisioning',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              widget.esimActive
                                  ? 'Installed on primary device'
                                  : 'Tap to provision QR profile',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: widget.esimActive,
                        onChanged: (_) {
                          final res = widget.onToggleEsim();
                          setState(() {
                            _statusMessage = res.message;
                            _statusIsError = res.isFailure;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'International Roaming',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Bal: Tk ${widget.mainBalanceBdt.toStringAsFixed(0)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _regions.map((r) {
                      final selected = r.country == _activeCountry;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            '${r.code} | ${r.country}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected ? scheme.onPrimary : null,
                            ),
                          ),
                          selected: selected,
                          selectedColor: scheme.primary,
                          onSelected: (_) =>
                              setState(() => _activeCountry = r.country),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          WalletIconBadge(
                            icon: CupertinoIcons.globe,
                            tint: scheme.primary,
                            size: 42,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  region.packTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  region.rateInfo,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Tk ${region.priceBdt.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          onPressed: () {
                            final res = widget.onActivateRoaming(
                              country: region.country,
                              packTitle: region.packTitle,
                              priceBdt: region.priceBdt,
                            );
                            setState(() {
                              _statusMessage = res.message;
                              _statusIsError = res.isFailure;
                            });
                          },
                          style: FilledButton.styleFrom(
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            'Activate ${region.country} Roaming',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: ShapeDecoration(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      color: _statusIsError
                          ? AppColors.gpOrangeAccent.withValues(alpha: 0.14)
                          : AppColors.gpGreenAccent.withValues(alpha: 0.14),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _statusIsError
                            ? AppColors.gpOrangeAccent
                            : AppColors.gpGreenAccent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 7;
    final paint = Paint()
      ..color = active ? AppColors.gpPrimaryLight : const Color(0xFF1D1D1F);
    const pattern = [
      [1, 1, 1, 0, 1, 1, 1],
      [1, 0, 1, 1, 1, 0, 1],
      [1, 1, 1, 0, 1, 1, 1],
      [0, 1, 0, 1, 0, 1, 0],
      [1, 1, 1, 1, 1, 0, 1],
      [1, 0, 1, 0, 1, 1, 0],
      [1, 1, 1, 0, 1, 0, 1],
    ];
    for (var r = 0; r < 7; r++) {
      for (var c = 0; c < 7; c++) {
        if (pattern[r][c] == 1) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * cell + 0.5, r * cell + 0.5, cell - 1, cell - 1),
              const Radius.circular(1.5),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.active != active;
}
