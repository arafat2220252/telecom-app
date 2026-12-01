import 'package:material_ui/material_ui.dart';
import '../../models/transaction_item.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.transactions,
    required this.onBack,
  });

  final List<TransactionItem> transactions;
  final VoidCallback onBack;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  TransactionType? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _selectedFilter == null
        ? widget.transactions
        : widget.transactions
            .where((t) => t.type == _selectedFilter)
            .toList();

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'myGP Activity',
            subtitle: '${widget.transactions.length} recorded transactions',
            onBack: widget.onBack,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _HistoryChip(
                  label: 'All',
                  selected: _selectedFilter == null,
                  onSelected: () => setState(() => _selectedFilter = null),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Recharge',
                  selected: _selectedFilter == TransactionType.recharge,
                  onSelected: () =>
                      setState(() => _selectedFilter = TransactionType.recharge),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Packs',
                  selected: _selectedFilter == TransactionType.packPurchase,
                  onSelected: () => setState(
                    () => _selectedFilter = TransactionType.packPurchase,
                  ),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Gifts',
                  selected: _selectedFilter == TransactionType.giftSent,
                  onSelected: () =>
                      setState(() => _selectedFilter = TransactionType.giftSent),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Transfers',
                  selected: _selectedFilter == TransactionType.balanceTransfer,
                  onSelected: () => setState(
                    () => _selectedFilter = TransactionType.balanceTransfer,
                  ),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Flexiplan',
                  selected: _selectedFilter == TransactionType.flexiplan,
                  onSelected: () => setState(
                    () => _selectedFilter = TransactionType.flexiplan,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 48,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No transactions in this category',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _TransactionCard(tx: filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(color: selected ? scheme.onPrimary : null),
      ),
      selected: selected,
      selectedColor: scheme.primary,
      onSelected: (_) => onSelected(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.tx});

  final TransactionItem tx;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final icon = switch (tx.type) {
      TransactionType.recharge => Icons.account_balance_wallet_rounded,
      TransactionType.packPurchase => Icons.language_rounded,
      TransactionType.giftSent => Icons.card_giftcard_rounded,
      TransactionType.balanceTransfer => Icons.swap_horiz_rounded,
      TransactionType.pointsRedeem => Icons.star_rounded,
      TransactionType.emergencyLoan => Icons.account_balance_wallet_rounded,
      TransactionType.flexiplan => Icons.tune_rounded,
    };

    final prefix = switch (tx.type) {
      TransactionType.recharge || TransactionType.emergencyLoan => '+',
      TransactionType.pointsRedeem => '',
      _ => '-',
    };

    final accentColor = switch (tx.type) {
      TransactionType.recharge => AppColors.gpGreenAccent,
      TransactionType.giftSent => AppColors.gpOrangeAccent,
      TransactionType.pointsRedeem => AppColors.walletGoldAccent,
      TransactionType.flexiplan => AppColors.walletPurpleAccent,
      _ => AppColors.gpCyanPrimary,
    };

    return WalletSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          WalletIconBadge(icon: icon, tint: accentColor, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  tx.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${tx.dateText}  |  ${tx.status}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          if (tx.amountBdt > 0.0)
            Text(
              '${prefix}Tk ${tx.amountBdt.toStringAsFixed(0)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: accentColor,
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: scheme.primaryContainer,
              ),
              child: Text(
                tx.status,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: scheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
