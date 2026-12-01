import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../controllers/home_controller.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';
import 'flexiplan_screen.dart';
import 'home_tabs_content.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onActionClick,
    required this.onTabSelected,
    required this.onRefreshBalance,
    required this.onRechargeClick,
    required this.onPackClick,
    required this.onGiftPackClick,
    required this.onSelectOfferCategory,
    required this.onPurchaseFlexiplan,
    required this.onClaimDailySpin,
    required this.onToggleLifestyle,
    required this.onNavigateToBalanceTransfer,
    required this.onNavigateToFlexiplan,
    required this.onNavigateToEmergency,
    required this.onNavigateToGpPoints,
    required this.onNavigateToHistory,
    required this.onNavigateToVas,
    required this.onNavigateToNotifications,
    required this.onNavigateToProfile,
    required this.onNavigateToAiAgent,
    required this.onLogout,
  });

  final HomeState state;
  final ValueChanged<String> onActionClick;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onRefreshBalance;
  final VoidCallback onRechargeClick;
  final ValueChanged<String> onPackClick;
  final ValueChanged<String?> onGiftPackClick;
  final ValueChanged<PackCategory?> onSelectOfferCategory;
  final ActionResult Function({
    required int dataMb,
    required int minutes,
    required int sms,
    required int validityDays,
    required double priceBdt,
    String? recipientNumber,
  }) onPurchaseFlexiplan;
  final ActionResult Function() onClaimDailySpin;
  final ValueChanged<String> onToggleLifestyle;
  final VoidCallback onNavigateToBalanceTransfer;
  final VoidCallback onNavigateToFlexiplan;
  final VoidCallback onNavigateToEmergency;
  final VoidCallback onNavigateToGpPoints;
  final VoidCallback onNavigateToHistory;
  final VoidCallback onNavigateToVas;
  final VoidCallback onNavigateToNotifications;
  final VoidCallback onNavigateToProfile;
  final VoidCallback onNavigateToAiAgent;
  final VoidCallback onLogout;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _entered = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return Scaffold(
      floatingActionButton: _MyGpAiAgentFab(
        onTap: widget.onNavigateToAiAgent,
      ),
      bottomNavigationBar: _MyGpBottomNavBar(
        selectedTab: state.selectedTab,
        onTabSelected: widget.onTabSelected,
      ),
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _buildTabBody(state),
        ),
      ),
    );
  }

  Widget _buildTabBody(HomeState state) {
    switch (state.selectedTab) {
      case 1:
        final displayPacks =
            state.allPacks.isNotEmpty ? state.allPacks : state.featuredPacks;
        return KeyedSubtree(
          key: const ValueKey('tab_offers'),
          child: OffersTabContent(
            packs: displayPacks,
            specialOffers: state.specialOffers,
            selectedCategory: state.selectedOfferCategory,
            onCategorySelected: widget.onSelectOfferCategory,
            onPackClick: widget.onPackClick,
            onGiftPackClick: (packId) => widget.onGiftPackClick(packId),
          ),
        );
      case 2:
        return KeyedSubtree(
          key: const ValueKey('tab_flexiplan'),
          child: FlexiplanContent(
            mainBalanceBdt: state.balanceInfo.mainBalanceBdt,
            fnfNumbers: state.fnfNumbers,
            onPurchaseFlexiplan: widget.onPurchaseFlexiplan,
          ),
        );
      case 3:
        return KeyedSubtree(
          key: const ValueKey('tab_lifestyle'),
          child: LifestyleTabContent(
            lifestyleItems: state.lifestyleItems,
            dailySpinClaimed: state.dailySpinClaimed,
            onClaimDailySpin: widget.onClaimDailySpin,
            onToggleLifestyle: widget.onToggleLifestyle,
          ),
        );
      case 4:
        return KeyedSubtree(
          key: const ValueKey('tab_menu'),
          child: MenuTabContent(
            state: state,
            onNavigateToGiftPack: () => widget.onGiftPackClick(null),
            onNavigateToBalanceTransfer: widget.onNavigateToBalanceTransfer,
            onNavigateToFlexiplan: widget.onNavigateToFlexiplan,
            onNavigateToRecharge: widget.onRechargeClick,
            onNavigateToEmergency: widget.onNavigateToEmergency,
            onNavigateToGpPoints: widget.onNavigateToGpPoints,
            onNavigateToHistory: widget.onNavigateToHistory,
            onNavigateToVas: widget.onNavigateToVas,
            onNavigateToNotifications: widget.onNavigateToNotifications,
            onNavigateToProfile: widget.onNavigateToProfile,
            onLogout: widget.onLogout,
          ),
        );
      default:
        return KeyedSubtree(
          key: const ValueKey('tab_home'),
          child: AnimatedOpacity(
            opacity: _entered ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 420),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _HomeHeader(
                  user: state.user,
                  unreadNotificationCount:
                      state.notifications.where((n) => !n.isRead).length,
                  onProfileClick: widget.onNavigateToProfile,
                  onNotificationClick: widget.onNavigateToNotifications,
                  onAiClick: widget.onNavigateToAiAgent,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _HeroCard(
                    balanceInfo: state.balanceInfo,
                    phoneNumber: state.user.phoneNumber,
                    onRechargeClick: widget.onRechargeClick,
                    onRefreshClick: widget.onRefreshBalance,
                    onGiftClick: () => widget.onGiftPackClick(null),
                    onShareClick: widget.onNavigateToBalanceTransfer,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ProfileSetupBanner(
                    user: state.user,
                    onSetupClick: widget.onNavigateToProfile,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _UsageDashboard(balanceInfo: state.balanceInfo),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _QuickServices(
                    quickActions: state.quickActions,
                    onActionClick: widget.onActionClick,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _FlashDealBanner(
                    onGrabDealClick: () => widget.onPackClick('p9'),
                  ),
                ),
                if (state.specialOffers.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _PromoOffersCarousel(
                    offers: state.specialOffers,
                    onOfferClick: (offer) {
                      if (offer.packId != null) {
                        widget.onPackClick(offer.packId!);
                      } else {
                        widget.onTabSelected(1);
                      }
                    },
                    onSeeAllClick: () => widget.onTabSelected(1),
                  ),
                ],
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _DailyBonusAndRewardsCard(
                    gpPoints: state.user.gpPoints,
                    starStatus: state.user.starStatus,
                    dailySpinClaimed: state.dailySpinClaimed,
                    onClaimDailyBonus: widget.onClaimDailySpin,
                    onRedeemClick: widget.onNavigateToGpPoints,
                  ),
                ),
                if (state.lifestyleItems.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _LifestyleSpotlightSection(
                    items: state.lifestyleItems,
                    onOpenHubClick: () => widget.onTabSelected(3),
                  ),
                ],
                if (state.transactions.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _RecentActivityPreview(
                      transactions: state.transactions,
                      onSeeAllClick: widget.onNavigateToHistory,
                    ),
                  ),
                ],
                if (state.featuredPacks.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _FeaturedPacksSection(
                      packs: state.featuredPacks,
                      onPackClick: widget.onPackClick,
                      onGiftPackClick: (packId) =>
                          widget.onGiftPackClick(packId),
                      onSeeAllClick: () => widget.onTabSelected(1),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ReferAndEarnCard(
                    onGiftFriendClick: () => widget.onGiftPackClick(null),
                  ),
                ),
                const SizedBox(height: 92),
              ],
            ),
          ),
        );
    }
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.user,
    required this.unreadNotificationCount,
    required this.onProfileClick,
    required this.onNotificationClick,
    required this.onAiClick,
  });

  final User user;
  final int unreadNotificationCount;
  final VoidCallback onProfileClick;
  final VoidCallback onNotificationClick;
  final VoidCallback onAiClick;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour <= 11) return 'Good morning';
    if (hour >= 12 && hour <= 16) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final firstName = user.name.trim().split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                GestureDetector(
                  onTap: onProfileClick,
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.walletBlueElectric,
                                AppColors.walletSkyAccent,
                                AppColors.walletPurpleAccent,
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.walletBlueElectric
                                    .withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            user.initials,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 13,
                            height: 13,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.scaffoldBackgroundColor,
                            ),
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.gpGreenAccent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}, $firstName',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.walletGoldAccent
                              .withValues(alpha: 0.16),
                          border: Border.all(
                            color: AppColors.walletGoldAccent
                                .withValues(alpha: 0.45),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.walletGoldAccent,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              user.starStatus,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onAiClick,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.walletPurpleAccent.withValues(alpha: 0.14),
                    border: Border.all(
                      color:
                          AppColors.walletPurpleAccent.withValues(alpha: 0.45),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.walletPurpleAccent,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onNotificationClick,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surface,
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.notifications_rounded,
                        color: scheme.onSurface,
                      ),
                      if (unreadNotificationCount > 0)
                        Positioned(
                          right: -5,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gpOrangeAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadNotificationCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatefulWidget {
  const _HeroCard({
    required this.balanceInfo,
    required this.phoneNumber,
    required this.onRechargeClick,
    required this.onRefreshClick,
    required this.onGiftClick,
    required this.onShareClick,
  });

  final BalanceInfo balanceInfo;
  final String phoneNumber;
  final VoidCallback onRechargeClick;
  final VoidCallback onRefreshClick;
  final VoidCallback onGiftClick;
  final VoidCallback onShareClick;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tiltController;
  bool _balanceVisible = true;

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _tiltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balanceInfo = widget.balanceInfo;

    return AnimatedBuilder(
      animation: _tiltController,
      builder: (context, child) {
        final phase = _tiltController.value * 2 * math.pi;
        final rotX = math.sin(phase) * 0.032;
        final rotY = math.sin(phase * 0.7) * 0.044;
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0008)
          ..rotateX(rotX)
          ..rotateY(rotY);
        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: child,
        );
      },
      child: WalletGradientCard(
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
                    CustomPaint(
                      size: const Size(30, 22),
                      painter: _EmvChipPainter(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'MYGP WALLET',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: widget.onRefreshClick,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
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
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white.withValues(alpha: 0.16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'PREPAID  |  ${widget.phoneNumber}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _balanceVisible
                        ? 'Tk ${balanceInfo.mainBalanceBdt.toStringAsFixed(2)}'
                        : 'Tk ****.**',
                    key: ValueKey<bool>(_balanceVisible),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 32,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () =>
                      setState(() => _balanceVisible = !_balanceVisible),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      _balanceVisible
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: Colors.white.withValues(alpha: 0.85),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  balanceInfo.mainBalanceExpiry,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                if (balanceInfo.emergencyBalanceBdt > 0)
                  Text(
                    'Due: Tk ${balanceInfo.emergencyBalanceBdt.toStringAsFixed(0)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.gpOrangeAccent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: WalletPillAction(
                    label: 'Top Up',
                    icon: Icons.add_rounded,
                    onTap: widget.onRechargeClick,
                    containerColor: AppColors.gpOrangeAccent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: WalletPillAction(
                    label: 'Gift',
                    icon: Icons.card_giftcard_rounded,
                    onTap: widget.onGiftClick,
                    containerColor: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: WalletPillAction(
                    label: 'Share',
                    icon: Icons.swap_horiz_rounded,
                    onTap: widget.onShareClick,
                    containerColor: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmvChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFDF8E),
            AppColors.walletGoldAccent,
            Color(0xFFC98212),
          ],
        ).createShader(rect),
    );
    final linePaint = Paint()
      ..color = const Color(0xFF7D4E00).withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      linePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ProfileSetupBanner extends StatelessWidget {
  const _ProfileSetupBanner({
    required this.user,
    required this.onSetupClick,
  });

  final User user;
  final VoidCallback onSetupClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final completedSteps = [
      user.name.trim().length >= 2,
      user.phoneNumber.isNotEmpty,
      user.email.trim().contains('@'),
      user.autoPayEnabled || user.profileCompleted,
    ].where((v) => v).length;
    final progressTarget = (completedSteps / 4.0).clamp(0.25, 1.0);
    final percent = (progressTarget * 100).round();
    final accent = user.profileCompleted
        ? AppColors.gpGreenAccent
        : AppColors.walletBlueElectric;

    return WalletSurfaceCard(
      onTap: onSetupClick,
      borderColor: accent.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              WalletIconBadge(
                icon: Icons.manage_accounts_rounded,
                tint: accent,
                size: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.profileCompleted
                          ? 'Profile Setup Complete ($percent%)'
                          : 'Profile Setup ($percent%)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.profileCompleted
                          ? 'Email & Auto-Pay verified'
                          : 'Add email & Auto-Pay for +100 GP Points',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: accent.withValues(alpha: 0.14),
                ),
                child: Text(
                  user.profileCompleted ? 'Edit' : 'Setup',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progressTarget),
            duration: const Duration(milliseconds: 600),
            builder: (context, val, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 6,
                  color: accent,
                  backgroundColor: accent.withValues(alpha: 0.14),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _UsageDashboard extends StatelessWidget {
  const _UsageDashboard({required this.balanceInfo});

  final BalanceInfo balanceInfo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final internetRatio = balanceInfo.totalInternetMb > 0
        ? (balanceInfo.internetVolumeMb / balanceInfo.totalInternetMb)
            .clamp(0.0, 1.0)
        : 0.45;
    final minuteRatio = balanceInfo.totalMinutes > 0
        ? (balanceInfo.minutesRemaining / balanceInfo.totalMinutes)
            .clamp(0.0, 1.0)
        : 0.60;
    final smsRatio = balanceInfo.totalSms > 0
        ? (balanceInfo.smsRemaining / balanceInfo.totalSms).clamp(0.0, 1.0)
        : 0.90;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Usage Dashboard',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _UsageMetricCard(
                title: 'Data',
                valueText:
                    '${(balanceInfo.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB',
                totalText: '/ 10 GB',
                expiryText: balanceInfo.internetExpiry,
                progress: internetRatio,
                progressColor: AppColors.gpCyanPrimary,
                icon: Icons.language_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _UsageMetricCard(
                title: 'Voice',
                valueText: balanceInfo.minutesRemaining.toString(),
                totalText: '/ ${balanceInfo.totalMinutes} Mins',
                expiryText: balanceInfo.minutesExpiry,
                progress: minuteRatio,
                progressColor: AppColors.gpGreenAccent,
                icon: Icons.call_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _UsageMetricCard(
                title: 'SMS',
                valueText: balanceInfo.smsRemaining.toString(),
                totalText: '/ ${balanceInfo.totalSms} SMS',
                expiryText: balanceInfo.smsExpiry,
                progress: smsRatio,
                progressColor: AppColors.gpOrangeAccent,
                icon: Icons.local_offer_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UsageMetricCard extends StatelessWidget {
  const _UsageMetricCard({
    required this.title,
    required this.valueText,
    required this.totalText,
    required this.expiryText,
    required this.progress,
    required this.progressColor,
    required this.icon,
  });

  final String title;
  final String valueText;
  final String totalText;
  final String expiryText;
  final double progress;
  final Color progressColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return WalletSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress),
            duration: const Duration(milliseconds: 800),
            builder: (context, animatedProgress, _) {
              return SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(68, 68),
                      painter: _GaugeTrackPainter(
                        color: progressColor,
                        progress: animatedProgress,
                      ),
                    ),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: progressColor.withValues(alpha: 0.14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.65),
                          width: 0.8,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, color: progressColor, size: 20),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            valueText,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            totalText,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            expiryText,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: scheme.primary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GaugeTrackPainter extends CustomPainter {
  const _GaugeTrackPainter({required this.color, required this.progress});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 3.25;

    canvas.drawCircle(
      center,
      size.shortestSide * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.14), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6.5,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugeTrackPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _QuickServices extends StatelessWidget {
  const _QuickServices({
    required this.quickActions,
    required this.onActionClick,
  });

  final List<QuickAction> quickActions;
  final ValueChanged<String> onActionClick;

  static const _fallbackActions = [
    QuickAction(
      id: 'flexiplan',
      title: 'Flexiplan',
      iconName: 'Tune',
      badgeText: 'Custom',
    ),
    QuickAction(
      id: 'gift',
      title: 'Send Gift',
      iconName: 'CardGiftcard',
      badgeText: 'New',
    ),
    QuickAction(
      id: 'transfer',
      title: 'Balance Share',
      iconName: 'SwapHoriz',
    ),
    QuickAction(
      id: 'internet',
      title: 'Internet Packs',
      iconName: 'Language',
      badgeText: 'Packs',
    ),
    QuickAction(
      id: 'offers',
      title: 'Offers / Packs',
      iconName: 'LocalOffer',
      badgeText: 'Hot',
    ),
    QuickAction(id: 'minute', title: 'Voice Packs', iconName: 'Call'),
    QuickAction(
      id: 'points',
      title: 'GP Points',
      iconName: 'Stars',
      badgeText: '2.4K',
    ),
    QuickAction(
      id: 'emergency',
      title: 'Emergency Bal',
      iconName: 'AccountBalanceWallet',
      badgeText: 'Tk 20',
    ),
    QuickAction(id: 'history', title: 'History', iconName: 'History'),
    QuickAction(id: 'services', title: 'VAS', iconName: 'GridOn'),
    QuickAction(
      id: 'bills',
      title: 'Pay Bills',
      iconName: 'Receipt',
      badgeText: '0 Fee',
    ),
    QuickAction(
      id: 'roaming',
      title: 'Roaming',
      iconName: 'Public',
      badgeText: '5G',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display =
        quickActions.isNotEmpty ? quickActions : _fallbackActions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Services',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: display.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 106,
          ),
          itemBuilder: (context, index) {
            final action = display[index];
            return _QuickServiceTile(
              action: action,
              onTap: () => onActionClick(action.id),
            );
          },
        ),
      ],
    );
  }
}

class _QuickServiceTile extends StatefulWidget {
  const _QuickServiceTile({required this.action, required this.onTap});

  final QuickAction action;
  final VoidCallback onTap;

  @override
  State<_QuickServiceTile> createState() => _QuickServiceTileState();
}

class _QuickServiceTileState extends State<_QuickServiceTile> {
  bool _pressed = false;

  IconData _iconFor(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'tune':
      case 'flexiplan':
        return Icons.tune_rounded;
      case 'cardgiftcard':
      case 'gift':
        return Icons.card_giftcard_rounded;
      case 'swaphoriz':
      case 'swap_horiz':
      case 'transfer':
        return Icons.swap_horiz_rounded;
      case 'language':
      case 'internet':
      case 'wifi':
        return Icons.language_rounded;
      case 'history':
        return Icons.history_rounded;
      case 'stars':
      case 'star':
      case 'points':
        return Icons.star_rounded;
      case 'accountbalancewallet':
      case 'wallet':
      case 'emergency':
      case 'creditcard':
        return Icons.account_balance_wallet_rounded;
      case 'localoffer':
      case 'offers':
        return Icons.local_offer_rounded;
      case 'call':
      case 'minute':
        return Icons.call_rounded;
      case 'gridon':
      case 'services':
      case 'vas':
        return Icons.grid_on_rounded;
      case 'receipt':
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'public':
      case 'roaming':
        return Icons.public_rounded;
      default:
        return Icons.widgets_rounded;
    }
  }

  Color _tintFor(String actionId) {
    switch (actionId.toLowerCase()) {
      case 'flexiplan':
        return AppColors.walletBlueElectric;
      case 'gift':
        return AppColors.gpOrangeAccent;
      case 'transfer':
        return AppColors.gpGreenAccent;
      case 'internet':
        return AppColors.walletSkyAccent;
      case 'offers':
        return AppColors.walletPurpleAccent;
      case 'minute':
        return const Color(0xFF0EA5E9);
      case 'points':
        return AppColors.walletGoldAccent;
      case 'emergency':
        return const Color(0xFFEF4444);
      case 'history':
        return const Color(0xFF6366F1);
      case 'services':
        return const Color(0xFF14B8A6);
      case 'bills':
        return const Color(0xFF10B981);
      case 'roaming':
        return const Color(0xFF3B82F6);
      default:
        return AppColors.gpCyanPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = _tintFor(widget.action.id);
    final icon = _iconFor(widget.action.iconName);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: scheme.surface,
            border: Border.all(
              color: tint.withValues(alpha: 0.25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    WalletIconBadge(icon: icon, tint: tint, size: 42),
                    const SizedBox(height: 6),
                    Text(
                      widget.action.title,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10.5,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (widget.action.badgeText != null)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: tint,
                    ),
                    child: Text(
                      widget.action.badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyGpAiAgentFab extends StatefulWidget {
  const _MyGpAiAgentFab({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_MyGpAiAgentFab> createState() => _MyGpAiAgentFabState();
}

class _MyGpAiAgentFabState extends State<_MyGpAiAgentFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final phase = _controller.value * 2 * math.pi;
        final floatY = math.sin(phase) * 3.5;
        final pulse = 0.97 + 0.04 * (0.5 + 0.5 * math.sin(phase * 1.5));
        return Transform.translate(
          offset: Offset(0, floatY),
          child: Transform.scale(
            scale: pulse,
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.walletNavyDeep,
                      AppColors.walletPurpleAccent,
                      AppColors.walletBlueElectric,
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.72),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.walletPurpleAccent
                          .withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(26, 26),
                            painter: _FabOrbitPainter(phase: phase),
                          ),
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ask AI',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FabOrbitPainter extends CustomPainter {
  const _FabOrbitPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final dotX = center.dx + math.cos(phase) * radius;
    final dotY = center.dy + math.sin(phase) * radius;
    canvas.drawCircle(
      Offset(dotX, dotY),
      2.8,
      Paint()..color = AppColors.gpGreenAccent,
    );
  }

  @override
  bool shouldRepaint(covariant _FabOrbitPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

class _FlashDealBanner extends StatefulWidget {
  const _FlashDealBanner({required this.onGrabDealClick});

  final VoidCallback onGrabDealClick;

  @override
  State<_FlashDealBanner> createState() => _FlashDealBannerState();
}

class _FlashDealBannerState extends State<_FlashDealBanner> {
  int _secondsLeft = 4 * 3600 + 29 * 60 + 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hrs = (_secondsLeft ~/ 3600).toString().padLeft(2, '0');
    final mins = ((_secondsLeft % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    return WalletGradientCard(
      onTap: widget.onGrabDealClick,
      colors: const [
        AppColors.walletNavyDeep,
        AppColors.walletPurpleAccent,
        AppColors.gpOrangeAccent,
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
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.walletGoldAccent,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'FLASH DEAL  |  40% OFF',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Ends $hrs:$mins:$secs',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '50 GB Flash Deal Pack',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '15 Days Validity  |  Now Tk 299 (Reg Tk 499)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: widget.onGrabDealClick,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.walletNavyDeep,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Grab',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromoOffersCarousel extends StatelessWidget {
  const _PromoOffersCarousel({
    required this.offers,
    required this.onOfferClick,
    required this.onSeeAllClick,
  });

  final List<OfferItem> offers;
  final ValueChanged<OfferItem> onOfferClick;
  final VoidCallback onSeeAllClick;

  static const _palettes = [
    [
      AppColors.walletNavyDeep,
      AppColors.walletNavyMid,
      AppColors.walletBlueElectric,
    ],
    [Color(0xFF0A3D62), Color(0xFF0088FF)],
    [Color(0xFF1B1464), Color(0xFF6C5CE7)],
    [Color(0xFF0D3B36), Color(0xFF00A884)],
    [Color(0xFF4A1942), Color(0xFFFF6B4A)],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hot Promos & Deals',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: onSeeAllClick,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(
                  'All Offers',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: offers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final offer = offers[index];
              final palette = _palettes[index % _palettes.length];
              return SizedBox(
                width: 256,
                child: WalletGradientCard(
                  colors: palette,
                  padding: const EdgeInsets.all(16),
                  onTap: () => onOfferClick(offer),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                            child: Text(
                              offer.discountTag,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white.withValues(alpha: 0.85),
                            size: 16,
                          ),
                        ],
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
                          color: Colors.white.withValues(alpha: 0.85),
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
    );
  }
}

class _DailyBonusAndRewardsCard extends StatelessWidget {
  const _DailyBonusAndRewardsCard({
    required this.gpPoints,
    required this.starStatus,
    required this.dailySpinClaimed,
    required this.onClaimDailyBonus,
    required this.onRedeemClick,
  });

  final int gpPoints;
  final String starStatus;
  final bool dailySpinClaimed;
  final ActionResult Function() onClaimDailyBonus;
  final VoidCallback onRedeemClick;

  void _showClaimDialog(BuildContext context, String msg) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.gpGreenAccent,
        ),
        title: const Text('Daily Wallet Bonus'),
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

    return WalletSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const WalletIconBadge(
                icon: Icons.casino_rounded,
                tint: AppColors.gpGreenAccent,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Check-in & Star Rewards',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$starStatus  |  $gpPoints GP Points',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.walletGoldAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: dailySpinClaimed
                      ? null
                      : () {
                          final res = onClaimDailyBonus();
                          _showClaimDialog(context, res.message);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.gpGreenAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    dailySpinClaimed ? '100 MB Claimed' : 'Claim 100 MB',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: onRedeemClick,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Redeem Points',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LifestyleSpotlightSection extends StatelessWidget {
  const _LifestyleSpotlightSection({
    required this.items,
    required this.onOpenHubClick,
  });

  final List<LifestyleItem> items;
  final VoidCallback onOpenHubClick;

  static const _colors = [
    AppColors.walletBlueElectric,
    AppColors.gpOrangeAccent,
    AppColors.gpGreenAccent,
    AppColors.walletPurpleAccent,
    AppColors.walletSkyAccent,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spotlight = items.take(5).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Entertainment & Lifestyle',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: onOpenHubClick,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(
                  'Explore',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 122,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: spotlight.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = spotlight[index];
              final color = _colors[index % _colors.length];
              return SizedBox(
                width: 172,
                child: WalletSurfaceCard(
                  onTap: onOpenHubClick,
                  borderColor: color.withValues(alpha: 0.3),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          WalletIconBadge(
                            icon: Icons.explore_rounded,
                            tint: color,
                            size: 40,
                          ),
                          if (item.badgeText != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: color,
                              ),
                              child: Text(
                                item.badgeText!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${item.category} | ${item.priceText}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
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
    );
  }
}

class _RecentActivityPreview extends StatelessWidget {
  const _RecentActivityPreview({
    required this.transactions,
    required this.onSeeAllClick,
  });

  final List<TransactionItem> transactions;
  final VoidCallback onSeeAllClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final preview = transactions.take(3).toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: onSeeAllClick,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(
                'See All',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        WalletSurfaceCard(
          child: Column(
            children: List.generate(preview.length, (index) {
              final tx = preview[index];
              final isCredit = tx.type == TransactionType.recharge ||
                  tx.type == TransactionType.emergencyLoan;
              final amountColor =
                  isCredit ? AppColors.gpGreenAccent : scheme.onSurface;
              final prefix = isCredit ? '+' : '-';

              return Column(
                children: [
                  InkWell(
                    onTap: onSeeAllClick,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          WalletIconBadge(
                            icon: tx.type == TransactionType.giftSent
                                ? Icons.card_giftcard_rounded
                                : Icons.history_rounded,
                            tint: isCredit
                                ? AppColors.gpGreenAccent
                                : AppColors.gpCyanPrimary,
                            size: 40,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  tx.dateText,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (tx.amountBdt > 0)
                            Text(
                              '${prefix}Tk ${tx.amountBdt.toStringAsFixed(0)}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: amountColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (index < preview.length - 1)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _FeaturedPacksSection extends StatelessWidget {
  const _FeaturedPacksSection({
    required this.packs,
    required this.onPackClick,
    required this.onGiftPackClick,
    required this.onSeeAllClick,
  });

  final List<PackItem> packs;
  final ValueChanged<String> onPackClick;
  final ValueChanged<String> onGiftPackClick;
  final VoidCallback onSeeAllClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final topPacks = packs.take(3).toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Featured Packs',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: onSeeAllClick,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(
                'See All',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...topPacks.map((pack) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: WalletSurfaceCard(
              onTap: () => onPackClick(pack.id),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (pack.tagText != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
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
                        Text(
                          pack.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pack.volumeText}  |  ${pack.validityText}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Tk ${pack.priceBdt.toStringAsFixed(0)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.gpCyanPrimary,
                        ),
                      ),
                      if (pack.originalPriceBdt != null)
                        Text(
                          'Reg Tk ${pack.originalPriceBdt!.toStringAsFixed(0)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => onGiftPackClick(pack.id),
                    icon: const Icon(
                      Icons.card_giftcard_rounded,
                      color: AppColors.gpOrangeAccent,
                    ),
                    tooltip: 'Gift Pack',
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ReferAndEarnCard extends StatelessWidget {
  const _ReferAndEarnCard({required this.onGiftFriendClick});

  final VoidCallback onGiftFriendClick;

  void _showInviteDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Refer a Friend'),
        content: const Text(
          'Share referral code MYGP-ARAFAT with any friend. When they join MyGP Wallet, both of you receive 500 MB bonus data!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onGiftFriendClick();
            },
            child: const Text('Send Gift Instead'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return WalletSurfaceCard(
      borderColor: AppColors.gpCyanPrimary.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const WalletIconBadge(
            icon: Icons.share_rounded,
            tint: AppColors.walletPurpleAccent,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invite & Earn 500 MB',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Code: MYGP-ARAFAT | Gift or invite friends',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _showInviteDialog(context),
            child: Text(
              'Invite',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.gpCyanPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyGpBottomNavBar extends StatelessWidget {
  const _MyGpBottomNavBar({
    required this.selectedTab,
    required this.onTabSelected,
  });

  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const items = [
      (label: 'Home', icon: Icons.home_rounded),
      (label: 'Offers', icon: Icons.local_offer_rounded),
      (label: 'Flexiplan', icon: Icons.tune_rounded),
      (label: 'Lifestyle', icon: Icons.explore_rounded),
      (label: 'Menu', icon: Icons.menu_rounded),
    ];

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
            width: 0.8,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: NavigationBar(
          selectedIndex: selectedTab.clamp(0, items.length - 1),
          onDestinationSelected: onTabSelected,
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: scheme.primaryContainer,
          destinations: List.generate(items.length, (i) {
            final item = items[i];
            final selected = selectedTab == i;
            return NavigationDestination(
              icon: AnimatedScale(
                scale: selected ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: Icon(
                  item.icon,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              label: item.label,
            );
          }),
        ),
      ),
    );
  }
}
