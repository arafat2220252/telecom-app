import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../models/reward_offer.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class _LoyaltyTier {
  const _LoyaltyTier({
    required this.name,
    required this.minPoints,
    required this.perkSummary,
    required this.accent,
    required this.icon,
  });

  final String name;
  final int minPoints;
  final String perkSummary;
  final Color accent;
  final IconData icon;
}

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

  static const List<_LoyaltyTier> _tiers = [
    _LoyaltyTier(
      name: 'Bronze Member',
      minPoints: 0,
      perkSummary: 'Daily 100 MB check-in bonus & welcome offers',
      accent: Color(0xFFA07052),
      icon: CupertinoIcons.rosette,
    ),
    _LoyaltyTier(
      name: 'Silver Star',
      minPoints: 500,
      perkSummary: '5% extra data bonus on weekly internet packs',
      accent: AppColors.softSlateTint,
      icon: CupertinoIcons.star,
    ),
    _LoyaltyTier(
      name: 'Gold Star',
      minPoints: 1500,
      perkSummary: 'Priority 121 care & 10% dining partner discounts',
      accent: AppColors.walletGoldAccent,
      icon: CupertinoIcons.star_circle,
    ),
    _LoyaltyTier(
      name: 'Platinum Star',
      minPoints: 3000,
      perkSummary: '15% cashback deals, airport lounge & Bioscope VIP',
      accent: AppColors.gpCyanPrimary,
      icon: CupertinoIcons.star_fill,
    ),
    _LoyaltyTier(
      name: 'Signature Black',
      minPoints: 6000,
      perkSummary: 'Zero-fee Balance Share & 2x points on every top-up',
      accent: AppColors.walletPurpleAccent,
      icon: CupertinoIcons.shield_lefthalf_fill,
    ),
    _LoyaltyTier(
      name: 'Diamond Elite',
      minPoints: 10000,
      perkSummary: 'Dedicated concierge, 5G priority lane & free roaming pass',
      accent: AppColors.gpGreenAccent,
      icon: CupertinoIcons.sparkles,
    ),
  ];

  void _showResultDialog(BuildContext context, ActionResult result) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          result.isSuccess
              ? CupertinoIcons.checkmark_alt_circle_fill
              : CupertinoIcons.exclamationmark_circle_fill,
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

    var currentIndex = 0;
    for (var i = 0; i < _tiers.length; i++) {
      if (gpPoints >= _tiers[i].minPoints) {
        currentIndex = i;
      }
    }
    final currentTier = _tiers[currentIndex];
    final nextTier =
        currentIndex + 1 < _tiers.length ? _tiers[currentIndex + 1] : null;
    final progress = nextTier == null
        ? 1.0
        : ((gpPoints - currentTier.minPoints) /
                (nextTier.minPoints - currentTier.minPoints))
            .clamp(0.0, 1.0);
    final pointsToNext =
        nextTier == null ? 0 : (nextTier.minPoints - gpPoints).clamp(0, 999999);

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'GP Points & Levels',
            subtitle: '${_tiers.length} loyalty tiers & rewards',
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
                              Icon(
                                currentTier.icon,
                                color: AppColors.walletGoldAccent,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                currentTier.name.toUpperCase(),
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
                            decoration: ShapeDecoration(
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            child: Text(
                              'Level ${currentIndex + 1} of ${_tiers.length}',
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
                        nextTier == null
                            ? 'Maximum Diamond Elite level unlocked!'
                            : '$pointsToNext more points to reach ${nextTier.name} (${nextTier.minPoints} pts)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'GP Star Loyalty Levels',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${currentIndex + 1}/${_tiers.length} Unlocked',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...List.generate(_tiers.length, (i) {
                  final tier = _tiers[i];
                  final unlocked = gpPoints >= tier.minPoints;
                  final isCurrent = i == currentIndex;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: WalletSurfaceCard(
                      borderColor: isCurrent
                          ? tier.accent.withValues(alpha: 0.75)
                          : null,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          WalletIconBadge(
                            icon: tier.icon,
                            tint: unlocked
                                ? tier.accent
                                : scheme.onSurfaceVariant,
                            size: 42,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'L${i + 1} - ${tier.name}',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: ShapeDecoration(
                                        shape: ContinuousRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        color: isCurrent
                                            ? tier.accent
                                            : unlocked
                                                ? AppColors.gpGreenAccent
                                                    .withValues(alpha: 0.14)
                                                : scheme
                                                    .surfaceContainerHighest,
                                      ),
                                      child: Text(
                                        isCurrent
                                            ? 'Current'
                                            : unlocked
                                                ? 'Unlocked'
                                                : '${tier.minPoints} pts',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: isCurrent
                                              ? Colors.white
                                              : unlocked
                                                  ? AppColors.gpGreenAccent
                                                  : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  tier.perkSummary,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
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
                                  decoration: ShapeDecoration(
                                    shape: ContinuousRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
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
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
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
