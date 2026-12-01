import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../models/pack_item.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class PackDetailScreen extends StatelessWidget {
  const PackDetailScreen({
    super.key,
    required this.pack,
    required this.mainBalanceBdt,
    required this.onBuyPack,
    required this.onSendAsGift,
    required this.onBack,
  });

  final PackItem? pack;
  final double mainBalanceBdt;
  final ActionResult Function(String packId) onBuyPack;
  final ValueChanged<String> onSendAsGift;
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
        title: Text(result.isSuccess ? 'Pack Activated' : 'Purchase Error'),
        content: Text(result.message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (result.isSuccess) onBack();
            },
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
    final item = pack;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Pack Details',
            subtitle: 'Review & activate with balance',
            onBack: onBack,
          ),
          Expanded(
            child: item == null
                ? const Center(child: Text('Pack details unavailable'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      WalletGradientCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.tagText != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: AppColors.gpOrangeAccent,
                                ),
                                child: Text(
                                  item.tagText!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Text(
                              item.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${item.volumeText}  |  ${item.validityText}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Tk ${item.priceBdt.toStringAsFixed(0)}',
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                if (item.originalPriceBdt != null) ...[
                                  const SizedBox(width: 10),
                                  Text(
                                    'Regular Tk ${item.originalPriceBdt!.toStringAsFixed(0)}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.72),
                                    ),
                                  ),
                                ],
                              ],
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
                              'Pack Highlights',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _DetailRow(label: 'Volume', value: item.volumeText),
                            _DetailRow(
                              label: 'Validity',
                              value: item.validityText,
                            ),
                            _DetailRow(
                              label: 'Category',
                              value: item.category.name.toUpperCase(),
                            ),
                            _DetailRow(
                              label: 'Available Balance',
                              value: 'Tk ${mainBalanceBdt.toStringAsFixed(2)}',
                            ),
                            const Divider(height: 20),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.walletGoldAccent,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Earn +${item.gpPointsEarned} GP Points on activation',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      WalletSurfaceCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Terms & Conditions',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '- Pack activates immediately upon confirmation.\n'
                              '- Unused volume carries forward if renewed before expiry.\n'
                              '- Applicable for all prepaid Grameenphone numbers.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed: () {
                            final res = onBuyPack(item.id);
                            _showResultDialog(context, res);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gpCyanPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Buy Now - Tk ${item.priceBdt.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () => onSendAsGift(item.id),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.card_giftcard_rounded,
                            color: AppColors.gpOrangeAccent,
                            size: 20,
                          ),
                          label: Text(
                            'Send as Gift to Friend',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.gpOrangeAccent,
                            ),
                          ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
