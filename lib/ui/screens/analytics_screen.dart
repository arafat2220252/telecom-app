import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.balanceInfo,
    required this.transactions,
    required this.onOpenFlexiplan,
    required this.onBack,
  });

  final BalanceInfo balanceInfo;
  final List<TransactionItem> transactions;
  final VoidCallback onOpenFlexiplan;
  final VoidCallback onBack;

  static const _weeklyGb = [0.65, 0.92, 0.54, 1.18, 0.80, 1.05, 0.72];
  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final totalDataGb = balanceInfo.totalInternetMb / 1024.0;
    final leftDataGb = balanceInfo.internetVolumeMb / 1024.0;
    final usedDataGb = (totalDataGb - leftDataGb).clamp(0.0, 999.0);
    final totalSpent = transactions.fold<double>(
      0.0,
      (sum, tx) => sum + tx.amountBdt,
    );
    final avgDailyGb =
        _weeklyGb.reduce((a, b) => a + b) / _weeklyGb.length;
    final forecastDays = avgDailyGb > 0
        ? (leftDataGb / avgDailyGb).clamp(1.0, 60.0).round()
        : 7;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Usage & Spend Insights',
            subtitle: 'Smart forecast & monthly breakdown',
            onBack: onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                WalletGradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MONTHLY ACTIVITY VOLUME',
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 0.7,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tk ${totalSpent.toStringAsFixed(0)}',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Across ${transactions.length} transactions  |  ${usedDataGb.toStringAsFixed(1)} GB consumed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.84),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: ShapeDecoration(
                          shape: ContinuousRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              CupertinoIcons.chart_bar_alt_fill,
                              color: AppColors.walletGoldAccent,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Forecast: Remaining ${leftDataGb.toStringAsFixed(1)} GB lasts ~$forecastDays days at ${avgDailyGb.toStringAsFixed(2)} GB/day.',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '7-Day Data Usage',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Avg ${avgDailyGb.toStringAsFixed(2)} GB/day',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 136,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(_weeklyGb.length, (i) {
                            final gb = _weeklyGb[i];
                            final ratio = (gb / 1.3).clamp(0.15, 1.0);
                            final isPeak = i == 3;
                            return Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '${gb.toStringAsFixed(1)}G',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9.5,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 20,
                                    height: 82 * ratio,
                                    decoration: ShapeDecoration(
                                      shape: ContinuousRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      color: isPeak
                                          ? AppColors.gpOrangeAccent
                                          : scheme.primary
                                              .withValues(alpha: 0.78),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _weekDays[i],
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: isPeak
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category Spend Allocation',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _SpendBarRow(
                        label: 'Data & Combo Packs',
                        amount: 'Tk 347',
                        ratio: 0.50,
                        color: AppColors.gpCyanPrimary,
                      ),
                      const SizedBox(height: 10),
                      const _SpendBarRow(
                        label: 'Top Up & Flexiplan',
                        amount: 'Tk 200',
                        ratio: 0.29,
                        color: AppColors.gpGreenAccent,
                      ),
                      const SizedBox(height: 10),
                      const _SpendBarRow(
                        label: 'Gifts & Balance Share',
                        amount: 'Tk 148',
                        ratio: 0.21,
                        color: AppColors.gpOrangeAccent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  borderColor: scheme.primary.withValues(alpha: 0.35),
                  child: Row(
                    children: [
                      WalletIconBadge(
                        icon: CupertinoIcons.sparkles,
                        tint: scheme.primary,
                        size: 42,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Savings Recommendation',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Build a 15-day Flexiplan (10 GB + 150 Mins) to save ~Tk 75 this cycle.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: onOpenFlexiplan,
                        style: FilledButton.styleFrom(
                          shape: ContinuousRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Build'),
                      ),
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

class _SpendBarRow extends StatelessWidget {
  const _SpendBarRow({
    required this.label,
    required this.amount,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String amount;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              amount,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            color: color,
            backgroundColor: color.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}
