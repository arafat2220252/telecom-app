import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class EmergencyBalanceScreen extends StatelessWidget {
  const EmergencyBalanceScreen({
    super.key,
    required this.mainBalanceBdt,
    required this.emergencyDueBdt,
    required this.onClaimLoan,
    required this.onRepayLoan,
    required this.onBack,
  });

  final double mainBalanceBdt;
  final double emergencyDueBdt;
  final ActionResult Function(double amountBdt) onClaimLoan;
  final ActionResult Function() onRepayLoan;
  final VoidCallback onBack;

  static const _loanAmounts = [20.0, 40.0, 60.0];

  void _showResultDialog(BuildContext context, ActionResult result) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.check_circle_rounded,
          color: result.isSuccess
              ? AppColors.gpGreenAccent
              : AppColors.gpOrangeAccent,
        ),
        title: Text(result.isSuccess ? 'Success' : 'Notice'),
        content: Text(result.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Emergency Balance',
            subtitle: 'Instant emergency credit line',
            onBack: onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                WalletGradientCard(
                  colors: const [
                    AppColors.walletNavyDeep,
                    AppColors.walletNavyMid,
                    AppColors.walletBlueElectric,
                  ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'INSTANT EMERGENCY CREDIT',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Balance: Tk ${mainBalanceBdt.toStringAsFixed(2)}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Current Due: Tk ${emergencyDueBdt.toStringAsFixed(0)} / Tk 100 max',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.gpOrangeAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Select Credit Amount',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ..._loanAmounts.map((amount) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: WalletSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const WalletIconBadge(
                            icon: Icons.account_balance_wallet_rounded,
                            tint: AppColors.gpCyanPrimary,
                            size: 42,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tk ${amount.toStringAsFixed(0)} Emergency Loan',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Use for voice, SMS or data packs',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: () {
                              final res = onClaimLoan(amount);
                              _showResultDialog(context, res);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gpCyanPrimary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text('Get Tk ${amount.toInt()}'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (emergencyDueBdt > 0.0) ...[
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {
                        final res = onRepayLoan();
                        _showResultDialog(context, res);
                      },
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Repay Emergency Due (Tk ${emergencyDueBdt.toStringAsFixed(0)})',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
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
