import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../models/reward_offer.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class GpPointsScreen extends StatelessWidget {
  const GpPointsScreen({
    super.key,
    required this.gpPoints,
    required this.starStatus,
    required this.rewards,
    required this.onRedeemReward,
    required this.onBack,
  });

  final int gpPoints;
  final String starStatus;
  final List<RewardOffer> rewards;
  final ActionResult Function(String rewardId) onRedeemReward;
  final VoidCallback onBack;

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
        title: Text(result.isSuccess ? 'Reward Claimed' : 'Cannot Redeem'),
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
    final progress = (gpPoints / 3000.0).clamp(0.0, 1.0);

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'GP Points',
            subtitle: 'Loyalty wallet & star rewards',
            onBack: onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.walletGoldAccent,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                starStatus.toUpperCase(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            child: Text(
                              'GP Star',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '$gpPoints Points',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          color: AppColors.walletGoldAccent,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Earn points on every recharge, pack purchase, and gift',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Redeem Rewards',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...rewards.map((reward) {
                  final canRedeem = gpPoints >= reward.pointsCost;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: WalletSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: scheme.primaryContainer,
                                  ),
                                  child: Text(
                                    '${reward.category}  |  ${reward.benefitText}',
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  reward.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  reward.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: canRedeem
                                ? () {
                                    final res = onRedeemReward(reward.id);
                                    _showResultDialog(context, res);
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gpOrangeAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              '${reward.pointsCost} pts',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: canRedeem ? Colors.white : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
