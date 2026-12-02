import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../controllers/home_controller.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../components/integrations_settings_sheet.dart';
import '../components/wallet_components.dart';

class OffersTabContent extends StatefulWidget {
  const OffersTabContent({
    super.key,
    required this.packs,
    required this.specialOffers,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onPackClick,
    required this.onGiftPackClick,
  });

  final List<PackItem> packs;
  final List<OfferItem> specialOffers;
  final PackCategory? selectedCategory;
  final ValueChanged<PackCategory?> onCategorySelected;
  final ValueChanged<String> onPackClick;
  final ValueChanged<String> onGiftPackClick;

  @override
  State<OffersTabContent> createState() => _OffersTabContentState();
}

class _OffersTabContentState extends State<OffersTabContent> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final filteredPacks = widget.packs.where((pack) {
      final categoryMatch = widget.selectedCategory == null ||
          pack.category == widget.selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final queryMatch = query.isEmpty ||
          pack.title.toLowerCase().contains(query) ||
          pack.volumeText.toLowerCase().contains(query);
      return categoryMatch && queryMatch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Offers & Packs',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Buy with main balance or gift to a friend',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Search GB, minutes, validity...',
            prefixIcon: const Icon(CupertinoIcons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _OfferFilterChip(
                label: 'All',
                selected: widget.selectedCategory == null,
                onSelected: () => widget.onCategorySelected(null),
              ),
              const SizedBox(width: 8),
              _OfferFilterChip(
                label: 'Internet',
                selected: widget.selectedCategory == PackCategory.internet,
                onSelected: () =>
                    widget.onCategorySelected(PackCategory.internet),
              ),
              const SizedBox(width: 8),
              _OfferFilterChip(
                label: 'Voice',
                selected: widget.selectedCategory == PackCategory.minute,
                onSelected: () =>
                    widget.onCategorySelected(PackCategory.minute),
              ),
              const SizedBox(width: 8),
              _OfferFilterChip(
                label: 'Bundles',
                selected: widget.selectedCategory == PackCategory.bundle,
                onSelected: () =>
                    widget.onCategorySelected(PackCategory.bundle),
              ),
              const SizedBox(width: 8),
              _OfferFilterChip(
                label: 'Special',
                selected: widget.selectedCategory == PackCategory.specialOffer,
                onSelected: () =>
                    widget.onCategorySelected(PackCategory.specialOffer),
              ),
            ],
          ),
        ),
        if (widget.specialOffers.isNotEmpty &&
            _searchQuery.trim().isEmpty &&
            widget.selectedCategory == null) ...[
          const SizedBox(height: 16),
          Text(
            'Featured Deals',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 148,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.specialOffers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final offer = widget.specialOffers[index];
                return SizedBox(
                  width: 256,
                  child: WalletGradientCard(
                    padding: const EdgeInsets.all(16),
                    onTap: offer.packId != null
                        ? () => widget.onPackClick(offer.packId!)
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: ShapeDecoration(
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            color: AppColors.gpOrangeAccent,
                          ),
                          child: Text(
                            offer.discountTag,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          offer.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          offer.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          'All Packs (${filteredPacks.length})',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...filteredPacks.map((pack) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: WalletSurfaceCard(
              onTap: () => widget.onPackClick(pack.id),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (pack.tagText != null) ...[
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
                                  pack.tagText!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              '+${pack.gpPointsEarned} pts',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.walletGoldAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          pack.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${pack.volumeText}  |  ${pack.validityText}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Tk ${pack.priceBdt.toStringAsFixed(0)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () => widget.onGiftPackClick(pack.id),
                        icon: const Icon(
                          CupertinoIcons.gift,
                          color: AppColors.gpOrangeAccent,
                        ),
                        tooltip: 'Gift Pack',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 84),
      ],
    );
  }
}

class _OfferFilterChip extends StatelessWidget {
  const _OfferFilterChip({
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
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onPrimary : null,
        ),
      ),
      selected: selected,
      selectedColor: scheme.primary,
      onSelected: (_) => onSelected(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

class LifestyleScreen extends StatelessWidget {
  const LifestyleScreen({
    super.key,
    required this.lifestyleItems,
    required this.dailySpinClaimed,
    required this.onClaimDailySpin,
    required this.onToggleLifestyle,
    required this.onBack,
  });

  final List<LifestyleItem> lifestyleItems;
  final bool dailySpinClaimed;
  final ActionResult Function() onClaimDailySpin;
  final ValueChanged<String> onToggleLifestyle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Lifestyle & Services',
            subtitle: 'Streaming, bills & daily rewards',
            onBack: onBack,
          ),
          Expanded(
            child: LifestyleTabContent(
              lifestyleItems: lifestyleItems,
              dailySpinClaimed: dailySpinClaimed,
              onClaimDailySpin: onClaimDailySpin,
              onToggleLifestyle: onToggleLifestyle,
            ),
          ),
        ],
      ),
    );
  }
}

class LifestyleTabContent extends StatelessWidget {
  const LifestyleTabContent({
    super.key,
    required this.lifestyleItems,
    required this.dailySpinClaimed,
    required this.onClaimDailySpin,
    required this.onToggleLifestyle,
  });

  final List<LifestyleItem> lifestyleItems;
  final bool dailySpinClaimed;
  final ActionResult Function() onClaimDailySpin;
  final ValueChanged<String> onToggleLifestyle;

  void _showLifestyleDialog(BuildContext context, LifestyleItem item) {
    final scheme = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.subtitle),
            const SizedBox(height: 8),
            Text(
              'Category: ${item.category}  |  Plan: ${item.priceText}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              onToggleLifestyle(item.id);
              Navigator.of(ctx).pop();
            },
            child: Text(item.isSubscribed ? 'Unsubscribe' : 'Activate'),
          ),
        ],
      ),
    );
  }

  void _showSpinDialog(BuildContext context, String msg) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          CupertinoIcons.checkmark_alt_circle_fill,
          color: AppColors.gpGreenAccent,
        ),
        title: const Text('Daily Check-in'),
        content: Text(msg),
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
    const accents = [
      AppColors.gpCyanPrimary,
      AppColors.gpOrangeAccent,
      AppColors.gpGreenAccent,
      AppColors.walletPurpleAccent,
      AppColors.softSlateTint,
    ];
    const icons = [
      CupertinoIcons.play_rectangle,
      CupertinoIcons.film,
      CupertinoIcons.bolt_circle,
      CupertinoIcons.sportscourt,
      CupertinoIcons.heart,
      CupertinoIcons.moon_stars,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Lifestyle & Services',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Streaming, payments, sports and daily rewards',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        WalletGradientCard(
          colors: const [
            AppColors.walletNavyDeep,
            AppColors.walletNavyMid,
            AppColors.walletBlueElectric,
          ],
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DAILY MYGP REWARD',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Daily Check-in Bonus',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dailySpinClaimed
                          ? '100 MB + 25 GP Points claimed today'
                          : 'Claim free 100 MB Data + 25 GP Points',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: dailySpinClaimed
                    ? null
                    : () {
                        final res = onClaimDailySpin();
                        _showSpinDialog(context, res.message);
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gpGreenAccent,
                  foregroundColor: Colors.white,
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                icon: const Icon(CupertinoIcons.gift_fill, size: 17),
                label: Text(dailySpinClaimed ? 'Claimed' : 'Claim'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ...List.generate(lifestyleItems.length, (index) {
          final item = lifestyleItems[index];
          final accent = accents[index % accents.length];
          final icon = icons[index % icons.length];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: WalletSurfaceCard(
              onTap: () => _showLifestyleDialog(context, item),
              borderColor: accent.withValues(alpha: 0.25),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  WalletIconBadge(
                    icon: icon,
                    tint: accent,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.badgeText != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: ShapeDecoration(
                                  shape: ContinuousRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  color: accent.withValues(alpha: 0.88),
                                ),
                                child: Text(
                                  item.badgeText!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          item.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.category}  |  ${item.priceText}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: ShapeDecoration(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      color: item.isSubscribed
                          ? AppColors.gpGreenAccent.withValues(alpha: 0.14)
                          : scheme.primaryContainer,
                    ),
                    child: Text(
                      item.isSubscribed ? 'Active' : 'Open',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: item.isSubscribed
                            ? AppColors.gpGreenAccent
                            : scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 84),
      ],
    );
  }
}

class MenuTabContent extends StatelessWidget {
  const MenuTabContent({
    super.key,
    required this.state,
    required this.onNavigateToAnalytics,
    required this.onNavigateToNetworkCare,
    required this.onNavigateToRoamingEsim,
    required this.onNavigateToBillPay,
    required this.onNavigateToGiftPack,
    required this.onNavigateToBalanceTransfer,
    required this.onNavigateToFlexiplan,
    required this.onNavigateToRecharge,
    required this.onNavigateToEmergency,
    required this.onNavigateToGpPoints,
    required this.onNavigateToHistory,
    required this.onNavigateToVas,
    required this.onNavigateToNotifications,
    required this.onNavigateToProfile,
    required this.onLogout,
  });

  final HomeState state;
  final VoidCallback onNavigateToAnalytics;
  final VoidCallback onNavigateToNetworkCare;
  final VoidCallback onNavigateToRoamingEsim;
  final VoidCallback onNavigateToBillPay;
  final VoidCallback onNavigateToGiftPack;
  final VoidCallback onNavigateToBalanceTransfer;
  final VoidCallback onNavigateToFlexiplan;
  final VoidCallback onNavigateToRecharge;
  final VoidCallback onNavigateToEmergency;
  final VoidCallback onNavigateToGpPoints;
  final VoidCallback onNavigateToHistory;
  final VoidCallback onNavigateToVas;
  final VoidCallback onNavigateToNotifications;
  final VoidCallback onNavigateToProfile;
  final VoidCallback onLogout;

  void _showSupportDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('myGP Help & Support'),
        content: const Text(
          'Helpline: Dial 121 (24/7)\n'
          'Balance Check: *566#\n'
          'Internet Balance: *121*1*4#\n'
          'Emergency Loan: *121*1*3#\n\n'
          'Tip: Use 5G Network Care, Analytics, Roaming & eSIM, and GPAY Utility Bills right from this Menu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unreadNotifs = state.notifications.where((n) => !n.isRead).length;
    final activeVas = state.vasServices.where((v) => v.isActive).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'All Features & Menu',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        WalletGradientCard(
          onTap: onNavigateToProfile,
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                alignment: Alignment.center,
                child: Text(
                  state.user.initials,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.user.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${state.user.phoneNumber}  |  ${state.user.starStatus}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onNavigateToGpPoints,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: ShapeDecoration(
                    shape: ContinuousRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: AppColors.walletGoldAccent,
                  ),
                  child: Text(
                    '${state.user.gpPoints} pts',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Smart 5G & Digital Hub',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        WalletSurfaceCard(
          child: Column(
            children: [
              _MenuRowItem(
                icon: CupertinoIcons.chart_bar_alt_fill,
                iconTint: AppColors.gpCyanPrimary,
                title: 'Usage & Spend Insights',
                subtitle: '7-day forecast, category chart & AI savings',
                badgeText: 'New',
                onTap: onNavigateToAnalytics,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.speedometer,
                iconTint: AppColors.gpGreenAccent,
                title: '5G Speed Test & Network Care',
                subtitle: 'Live speed diagnostics, VoLTE & issue ticket',
                badgeText: '5G',
                onTap: onNavigateToNetworkCare,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.globe,
                iconTint: AppColors.walletPurpleAccent,
                title: 'Roaming & Digital eSIM',
                subtitle: state.esimActive
                    ? 'eSIM Active | Global travel packs'
                    : 'QR eSIM provisioning & travel passes',
                onTap: onNavigateToRoamingEsim,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.bolt_circle,
                iconTint: AppColors.walletGoldAccent,
                title: 'GPAY Utility Bill Pay',
                subtitle: 'DESCO, Titas Gas, WASA & Broadband (0% fee)',
                onTap: onNavigateToBillPay,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Send Gifts & Share',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        WalletSurfaceCard(
          child: Column(
            children: [
              _MenuRowItem(
                icon: CupertinoIcons.gift,
                iconTint: AppColors.gpOrangeAccent,
                title: 'Send a Gift Pack',
                subtitle: 'Gift internet, minutes or combo packs to friends',
                badgeText: 'Popular',
                onTap: onNavigateToGiftPack,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.arrow_right_arrow_left,
                iconTint: AppColors.gpCyanPrimary,
                title: 'Balance Share',
                subtitle: 'Transfer Tk 10 - Tk 500 to another GP number',
                onTap: onNavigateToBalanceTransfer,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.slider_horizontal_3,
                iconTint: AppColors.gpGreenAccent,
                title: 'Custom Flexiplan Gift',
                subtitle: 'Create a custom data & voice plan for someone',
                onTap: onNavigateToFlexiplan,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Account & Payments',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        WalletSurfaceCard(
          child: Column(
            children: [
              _MenuRowItem(
                icon: CupertinoIcons.plus_circle,
                iconTint: AppColors.gpOrangeAccent,
                title: 'Top Up Balance',
                subtitle:
                    'Main balance: Tk ${state.balanceInfo.mainBalanceBdt.toStringAsFixed(2)}',
                onTap: onNavigateToRecharge,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.creditcard,
                iconTint: AppColors.gpCyanPrimary,
                title: 'Emergency Balance',
                subtitle:
                    'Current due: Tk ${state.balanceInfo.emergencyBalanceBdt.toStringAsFixed(0)}',
                onTap: onNavigateToEmergency,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.star_fill,
                iconTint: AppColors.walletGoldAccent,
                title: 'GP Points & 6 Star Levels',
                subtitle:
                    'Redeem ${state.user.gpPoints} points & unlock tiers',
                onTap: onNavigateToGpPoints,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.clock,
                iconTint: AppColors.walletPurpleAccent,
                title: 'Usage & Recharge History',
                subtitle: '${state.transactions.length} recent transactions',
                onTap: onNavigateToHistory,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'SIM, Services & Support',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        WalletSurfaceCard(
          child: Column(
            children: [
              _MenuRowItem(
                icon: CupertinoIcons.square_grid_2x2,
                iconTint: AppColors.gpCyanPrimary,
                title: 'Welcome Tune & VAS',
                subtitle: '$activeVas active services',
                onTap: onNavigateToVas,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.person_crop_circle,
                iconTint: AppColors.gpGreenAccent,
                title: 'Profile Setup & F&F Numbers',
                subtitle: '${state.fnfNumbers.length} saved F&F contacts',
                badgeText: state.user.profileCompleted ? '100%' : 'Setup',
                onTap: onNavigateToProfile,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.bell,
                iconTint: AppColors.gpOrangeAccent,
                title: 'Notifications',
                subtitle: unreadNotifs > 0
                    ? '$unreadNotifs unread alerts'
                    : 'All caught up',
                badgeText: unreadNotifs > 0 ? '$unreadNotifs' : null,
                onTap: onNavigateToNotifications,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.slider_horizontal_3,
                iconTint: AppColors.walletPurpleAccent,
                title: 'API & Gateway Settings',
                subtitle: 'BD OTP Provider, SSLCommerz & Free AI Key',
                badgeText: 'APIs',
                onTap: () => showIntegrationsSettingsSheet(context),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.question_circle,
                iconTint: AppColors.gpCyanPrimary,
                title: 'Help & Support (121)',
                subtitle: '24/7 digital assistant and FAQs',
                onTap: () => _showSupportDialog(context),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _MenuRowItem(
                icon: CupertinoIcons.square_arrow_right,
                iconTint: scheme.error,
                title: 'Log Out',
                subtitle: 'Sign out of ${state.user.phoneNumber}',
                onTap: onLogout,
              ),
            ],
          ),
        ),
        const SizedBox(height: 84),
      ],
    );
  }
}

class _MenuRowItem extends StatelessWidget {
  const _MenuRowItem({
    required this.icon,
    required this.iconTint,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeText,
  });

  final IconData icon;
  final Color iconTint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            WalletIconBadge(icon: icon, tint: iconTint, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (badgeText != null)
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: ShapeDecoration(
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: AppColors.gpOrangeAccent,
                ),
                child: Text(
                  badgeText!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
