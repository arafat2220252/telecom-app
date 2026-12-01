import 'dart:async';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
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
    required this.onToggleThemeMode,
    required this.onRefreshBalance,
    required this.onRechargeClick,
    required this.onRechargeWithMethod,
    required this.onPackClick,
    required this.onGiftPackClick,
    required this.onSelectOfferCategory,
    required this.onPurchaseFlexiplan,
    required this.onClaimDailySpin,
    required this.onToggleLifestyle,
    required this.onNavigateToAnalytics,
    required this.onNavigateToNetworkCare,
    required this.onNavigateToRoamingEsim,
    required this.onNavigateToBillPay,
    required this.onNavigateToLifestyle,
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
  final VoidCallback onToggleThemeMode;
  final VoidCallback onRefreshBalance;
  final VoidCallback onRechargeClick;
  final ValueChanged<String> onRechargeWithMethod;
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
  final VoidCallback onNavigateToAnalytics;
  final VoidCallback onNavigateToNetworkCare;
  final VoidCallback onNavigateToRoamingEsim;
  final VoidCallback onNavigateToBillPay;
  final VoidCallback onNavigateToLifestyle;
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
            onNavigateToAnalytics: widget.onNavigateToAnalytics,
            onNavigateToNetworkCare: widget.onNavigateToNetworkCare,
            onNavigateToRoamingEsim: widget.onNavigateToRoamingEsim,
            onNavigateToBillPay: widget.onNavigateToBillPay,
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
            duration: const Duration(milliseconds: 360),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _HomeHeader(
                  user: state.user,
                  unreadNotificationCount:
                      state.notifications.where((n) => !n.isRead).length,
                  onToggleThemeMode: widget.onToggleThemeMode,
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
                    userType: state.user.userType,
                    onRechargeClick: widget.onRechargeClick,
                    onRechargeWithMethod: widget.onRechargeWithMethod,
                    onRefreshClick: widget.onRefreshBalance,
                    onGiftClick: () => widget.onGiftPackClick(null),
                    onShareClick: widget.onNavigateToBalanceTransfer,
                    onEmergencyClick: widget.onNavigateToEmergency,
                    onBillsClick: widget.onNavigateToBillPay,
                    onDataBoostClick: () =>
                        widget.onSelectOfferCategory(PackCategory.internet),
                    onNetworkCareClick: widget.onNavigateToNetworkCare,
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
                  child: _UsageDashboard(
                    balanceInfo: state.balanceInfo,
                    onInsightsClick: widget.onNavigateToAnalytics,
                  ),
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
                  child: _NetworkCareHighlightCard(
                    onOpenDiagnostics: widget.onNavigateToNetworkCare,
                    onOpenRoaming: widget.onNavigateToRoamingEsim,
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
                    onOpenHubClick: widget.onNavigateToLifestyle,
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
    required this.onToggleThemeMode,
    required this.onProfileClick,
    required this.onNotificationClick,
    required this.onAiClick,
  });

  final User user;
  final int unreadNotificationCount;
  final VoidCallback onToggleThemeMode;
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
    final isDark = theme.brightness == Brightness.dark;
    final firstName = user.name.trim().split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                GestureDetector(
                  key: const Key('header_live_avatar'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onProfileClick,
                  child: UserAvatarWidget(
                    user: user,
                    size: 42,
                    showLiveActivity: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}, $firstName',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: AppColors.walletGoldAccent
                                  .withValues(alpha: 0.14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  CupertinoIcons.star_fill,
                                  color: AppColors.walletGoldAccent,
                                  size: 11,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user.starStatus,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: AppColors.gpGreenAccent
                                  .withValues(alpha: 0.15),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(2),
                                    color: AppColors.gpGreenAccent,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'LIVE 5G',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gpGreenAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Tooltip(
                message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                child: InkWell(
                  key: const Key('theme_toggle_button'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: onToggleThemeMode,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.78),
                      ),
                      color: scheme.surface,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isDark ? CupertinoIcons.sun_max : CupertinoIcons.moon,
                      color: scheme.onSurfaceVariant,
                      size: 17,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onAiClick,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color:
                          AppColors.walletPurpleAccent.withValues(alpha: 0.35),
                    ),
                    color: AppColors.walletPurpleAccent.withValues(alpha: 0.14),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    CupertinoIcons.sparkles,
                    color: AppColors.walletPurpleAccent,
                    size: 17,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onNotificationClick,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.78),
                    ),
                    color: scheme.surface,
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        CupertinoIcons.bell,
                        color: scheme.onSurfaceVariant,
                        size: 17,
                      ),
                      if (unreadNotificationCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gpOrangeAccent,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              unreadNotificationCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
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

class _TopUpQuickOption {
  const _TopUpQuickOption({
    required this.id,
    required this.label,
    this.walletMethod,
    this.icon,
    this.tint,
  });

  final String id;
  final String label;
  final String? walletMethod;
  final IconData? icon;
  final Color? tint;
}

class _HeroCard extends StatefulWidget {
  const _HeroCard({
    required this.balanceInfo,
    required this.phoneNumber,
    required this.userType,
    required this.onRechargeClick,
    required this.onRechargeWithMethod,
    required this.onRefreshClick,
    required this.onGiftClick,
    required this.onShareClick,
    required this.onEmergencyClick,
    required this.onBillsClick,
    required this.onDataBoostClick,
    required this.onNetworkCareClick,
  });

  final BalanceInfo balanceInfo;
  final String phoneNumber;
  final String userType;
  final VoidCallback onRechargeClick;
  final ValueChanged<String> onRechargeWithMethod;
  final VoidCallback onRefreshClick;
  final VoidCallback onGiftClick;
  final VoidCallback onShareClick;
  final VoidCallback onEmergencyClick;
  final VoidCallback onBillsClick;
  final VoidCallback onDataBoostClick;
  final VoidCallback onNetworkCareClick;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  bool _balanceVisible = true;
  late List<_TopUpQuickOption> _quickOptions;

  static const _defaultQuickOptions = [
    _TopUpQuickOption(id: 'bkash', label: 'bKash', walletMethod: 'bKash'),
    _TopUpQuickOption(id: 'nagad', label: 'Nagad', walletMethod: 'Nagad'),
    _TopUpQuickOption(id: 'rocket', label: 'Rocket', walletMethod: 'Rocket'),
    _TopUpQuickOption(
      id: 'card',
      label: 'Card',
      walletMethod: 'Visa / Mastercard',
    ),
    _TopUpQuickOption(id: 'gpay', label: 'GPAY', walletMethod: 'GPAY'),
    _TopUpQuickOption(
      id: 'auto_topup',
      label: 'Auto Pay',
      icon: CupertinoIcons.bolt_fill,
      tint: AppColors.gpGreenAccent,
    ),
    _TopUpQuickOption(
      id: 'emergency',
      label: 'Loan Tk20',
      icon: CupertinoIcons.shield_lefthalf_fill,
      tint: AppColors.gpOrangeAccent,
    ),
    _TopUpQuickOption(
      id: 'share_bal',
      label: 'Share',
      icon: CupertinoIcons.arrow_right_arrow_left,
      tint: AppColors.walletSkyAccent,
    ),
    _TopUpQuickOption(
      id: 'pay_bills',
      label: 'Pay Bills',
      icon: CupertinoIcons.doc_text_fill,
      tint: AppColors.walletGoldAccent,
    ),
    _TopUpQuickOption(
      id: 'data_boost',
      label: 'Data Pack',
      icon: CupertinoIcons.wifi,
      tint: AppColors.walletPurpleAccent,
    ),
    _TopUpQuickOption(
      id: 'net_care',
      label: '5G Care',
      icon: CupertinoIcons.speedometer,
      tint: AppColors.gpCyanLight,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _quickOptions = List<_TopUpQuickOption>.from(_defaultQuickOptions);
  }

  void _shuffleQuickOptions() {
    setState(() {
      final copy = List<_TopUpQuickOption>.from(_quickOptions);
      copy.shuffle(math.Random());
      _quickOptions = copy;
    });
  }

  void _handleQuickOptionTap(_TopUpQuickOption option) {
    if (option.walletMethod != null) {
      widget.onRechargeWithMethod(option.walletMethod!);
      return;
    }
    switch (option.id) {
      case 'auto_topup':
        widget.onRechargeClick();
      case 'emergency':
        widget.onEmergencyClick();
      case 'share_bal':
        widget.onShareClick();
      case 'pay_bills':
        widget.onBillsClick();
      case 'data_boost':
        widget.onDataBoostClick();
      case 'net_care':
        widget.onNetworkCareClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balanceInfo = widget.balanceInfo;

    return WalletGradientCard(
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
                  const _AnimatedModernSimLogo(),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 0.9,
                      ),
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      widget.phoneNumber,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: widget.onRefreshClick,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        CupertinoIcons.refresh,
                        size: 15,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 0.9,
                  ),
                  color: Colors.white.withValues(alpha: 0.12),
                ),
                child: Text(
                  '${widget.userType.toUpperCase()}  |  5G',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
                    fontWeight: FontWeight.w700,
                    fontSize: 32,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () =>
                    setState(() => _balanceVisible = !_balanceVisible),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    _balanceVisible
                        ? CupertinoIcons.eye
                        : CupertinoIcons.eye_slash,
                    color: Colors.white.withValues(alpha: 0.80),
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
                  color: Colors.white.withValues(alpha: 0.76),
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: WalletPillAction(
                  label: 'Top Up',
                  icon: CupertinoIcons.add,
                  onTap: widget.onRechargeClick,
                  containerColor: AppColors.gpOrangeAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: WalletPillAction(
                  label: 'Gift',
                  icon: CupertinoIcons.gift,
                  onTap: widget.onGiftClick,
                  containerColor: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: WalletPillAction(
                  label: 'Share',
                  icon: CupertinoIcons.arrow_right_arrow_left,
                  onTap: widget.onShareClick,
                  containerColor: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.85,
              ),
              color: Colors.white.withValues(alpha: 0.09),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TOP UP VIA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.76),
                      ),
                    ),
                    GestureDetector(
                      key: const Key('topup_shuffle_button'),
                      onTap: _shuffleQuickOptions,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              CupertinoIcons.shuffle,
                              size: 11,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Shuffle',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickOptions.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: InkWell(
                          onTap: () => _handleQuickOptionTap(item),
                          borderRadius: BorderRadius.circular(9),
                          child: SizedBox(
                            width: 52,
                            child: Column(
                              children: [
                                if (item.walletMethod != null)
                                  PaymentWalletLogo(
                                    method: item.walletMethod!,
                                    size: 32,
                                  )
                                else
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.2),
                                        width: 0.85,
                                      ),
                                      color: (item.tint ??
                                              AppColors.walletSkyAccent)
                                          .withValues(alpha: 0.28),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      item.icon ?? CupertinoIcons.sparkles,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  item.label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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

class _AnimatedModernSimLogo extends StatefulWidget {
  const _AnimatedModernSimLogo();

  @override
  State<_AnimatedModernSimLogo> createState() => _AnimatedModernSimLogoState();
}

class _AnimatedModernSimLogoState extends State<_AnimatedModernSimLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: const Size(34, 22),
          painter: _ModernSimLogoPainter(phase: _controller.value),
        );
      },
    );
  }
}

class _ModernSimLogoPainter extends CustomPainter {
  const _ModernSimLogoPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Chamfered modern 5G SIM silhouette
    final simPath = Path()
      ..moveTo(3, 0)
      ..lineTo(w - 7, 0)
      ..lineTo(w, 6)
      ..lineTo(w, h - 3)
      ..lineTo(w - 3, h)
      ..lineTo(3, h)
      ..lineTo(0, h - 3)
      ..lineTo(0, 3)
      ..close();

    canvas.drawPath(
      simPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.24),
            AppColors.walletSkyAccent.withValues(alpha: 0.36),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      simPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Animated signal scan wave across SIM
    final pulse = math.sin(phase * 2 * math.pi);
    final sweepX = w * (0.2 + 0.6 * ((phase * 1.5) % 1.0));
    canvas.drawLine(
      Offset(sweepX, 3),
      Offset(sweepX, h - 3),
      Paint()
        ..color = AppColors.gpPrimaryDark.withValues(
          alpha: 0.35 + 0.35 * pulse.abs(),
        )
        ..strokeWidth = 1.6,
    );

    // Crisp micro-circuit bars & active 5G node
    final barPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.80)
      ..strokeWidth = 1.1;
    canvas.drawLine(Offset(5, h * 0.34), Offset(13, h * 0.34), barPaint);
    canvas.drawLine(Offset(5, h * 0.66), Offset(16, h * 0.66), barPaint);

    canvas.drawCircle(
      Offset(w * 0.72, h * 0.54),
      2.3 + 0.6 * pulse.abs(),
      Paint()..color = const Color(0xFF7BE3D0),
    );
  }

  @override
  bool shouldRepaint(covariant _ModernSimLogoPainter oldDelegate) =>
      oldDelegate.phase != phase;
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
    final accent =
        user.profileCompleted ? AppColors.gpGreenAccent : scheme.primary;

    return WalletSurfaceCard(
      onTap: onSetupClick,
      borderColor: accent.withValues(alpha: 0.28),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              WalletIconBadge(
                icon: CupertinoIcons.person_crop_circle_badge_checkmark,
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
                decoration: ShapeDecoration(
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  color: accent.withValues(alpha: 0.12),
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
            duration: const Duration(milliseconds: 500),
            builder: (context, val, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 5,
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

// Modern USA Neobank / Apple Card Style Usage Dashboard
class _UsageDashboard extends StatelessWidget {
  const _UsageDashboard({
    required this.balanceInfo,
    required this.onInsightsClick,
  });

  final BalanceInfo balanceInfo;
  final VoidCallback onInsightsClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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

    final dataRemainingGb =
        (balanceInfo.internetVolumeMb / 1024.0).toStringAsFixed(1);
    final totalDataGb =
        (balanceInfo.totalInternetMb / 1024.0).toStringAsFixed(0);
    final overallHealthPct =
        (((internetRatio + minuteRatio + smsRatio) / 3.0) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Usage Dashboard',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: onInsightsClick,
              iconAlignment: IconAlignment.end,
              icon: const Icon(CupertinoIcons.chevron_right, size: 14),
              label: Text(
                'Insights',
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CYCLE ALLOWANCES',
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$overallHealthPct% Remaining Reserve',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      color: AppColors.gpGreenAccent.withValues(alpha: 0.14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gpGreenAccent,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'On Track',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.gpGreenAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Apple Card / US Fintech Multi-Segment Allocation Strip
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      Expanded(
                        flex: math.max(1, (internetRatio * 100).round()),
                        child: Container(color: AppColors.gpCyanPrimary),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        flex: math.max(1, (minuteRatio * 100).round()),
                        child: Container(color: AppColors.gpGreenAccent),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        flex: math.max(1, (smsRatio * 100).round()),
                        child: Container(color: AppColors.gpOrangeAccent),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _BankAllowanceRow(
                icon: CupertinoIcons.wifi,
                label: 'Internet Data',
                valueText: '$dataRemainingGb GB',
                subText: 'of $totalDataGb GB  |  ${balanceInfo.internetExpiry}',
                progress: internetRatio,
                tint: AppColors.gpCyanPrimary,
              ),
              Divider(
                height: 22,
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
              _BankAllowanceRow(
                icon: CupertinoIcons.phone,
                label: 'Voice Minutes',
                valueText: '${balanceInfo.minutesRemaining} min',
                subText:
                    'of ${balanceInfo.totalMinutes} min  |  ${balanceInfo.minutesExpiry}',
                progress: minuteRatio,
                tint: AppColors.gpGreenAccent,
              ),
              Divider(
                height: 22,
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
              _BankAllowanceRow(
                icon: CupertinoIcons.chat_bubble_2,
                label: 'SMS Bundle',
                valueText: '${balanceInfo.smsRemaining}',
                subText:
                    'of ${balanceInfo.totalSms} SMS  |  ${balanceInfo.smsExpiry}',
                progress: smsRatio,
                tint: AppColors.gpOrangeAccent,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BankAllowanceRow extends StatelessWidget {
  const _BankAllowanceRow({
    required this.icon,
    required this.label,
    required this.valueText,
    required this.subText,
    required this.progress,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String valueText;
  final String subText;
  final double progress;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pct = (progress * 100).round();

    return Column(
      children: [
        Row(
          children: [
            WalletIconBadge(icon: icon, tint: tint, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subText,
                    style: theme.textTheme.labelSmall?.copyWith(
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
                  valueText,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '$pct% left',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: tint,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: progress),
          duration: const Duration(milliseconds: 550),
          builder: (context, val, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: val,
                minHeight: 4.5,
                color: tint,
                backgroundColor: tint.withValues(alpha: 0.13),
              ),
            );
          },
        ),
      ],
    );
  }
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
      badgeText: '6 Lvls',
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
      title: 'Roaming & eSIM',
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
            mainAxisSpacing: 12,
            mainAxisExtent: 98,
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
        return CupertinoIcons.slider_horizontal_3;
      case 'cardgiftcard':
      case 'gift':
        return CupertinoIcons.gift;
      case 'swaphoriz':
      case 'swap_horiz':
      case 'transfer':
        return CupertinoIcons.arrow_right_arrow_left;
      case 'language':
      case 'internet':
      case 'wifi':
        return CupertinoIcons.wifi;
      case 'history':
        return CupertinoIcons.clock;
      case 'stars':
      case 'star':
      case 'points':
        return CupertinoIcons.star;
      case 'accountbalancewallet':
      case 'wallet':
      case 'emergency':
      case 'creditcard':
        return CupertinoIcons.creditcard;
      case 'localoffer':
      case 'offers':
        return CupertinoIcons.tag;
      case 'call':
      case 'minute':
        return CupertinoIcons.phone;
      case 'gridon':
      case 'services':
      case 'vas':
        return CupertinoIcons.square_grid_2x2;
      case 'receipt':
      case 'bills':
        return CupertinoIcons.bolt_circle;
      case 'public':
      case 'roaming':
        return CupertinoIcons.globe;
      default:
        return CupertinoIcons.squares_below_rectangle;
    }
  }

  Color _tintFor(String actionId) {
    switch (actionId.toLowerCase()) {
      case 'flexiplan':
        return AppColors.gpCyanPrimary;
      case 'gift':
        return AppColors.gpOrangeAccent;
      case 'transfer':
        return AppColors.gpGreenAccent;
      case 'internet':
        return AppColors.walletSkyAccent;
      case 'offers':
        return AppColors.walletPurpleAccent;
      case 'minute':
        return AppColors.softSlateTint;
      case 'points':
        return AppColors.walletGoldAccent;
      case 'emergency':
        return AppColors.softRoseTint;
      case 'history':
        return AppColors.walletPurpleAccent;
      case 'services':
        return AppColors.gpCyanPrimary;
      case 'bills':
        return AppColors.gpGreenAccent;
      case 'roaming':
        return AppColors.softSlateTint;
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
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
              width: 0.85,
            ),
            color: scheme.surface.withValues(alpha: 0.94),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    WalletIconBadge(icon: icon, tint: tint, size: 38),
                    const SizedBox(height: 6),
                    Text(
                      widget.action.title,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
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
                  right: 3,
                  top: 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: tint.withValues(alpha: 0.92),
                    ),
                    child: Text(
                      widget.action.badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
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

class _NetworkCareHighlightCard extends StatelessWidget {
  const _NetworkCareHighlightCard({
    required this.onOpenDiagnostics,
    required this.onOpenRoaming,
  });

  final VoidCallback onOpenDiagnostics;
  final VoidCallback onOpenRoaming;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: WalletSurfaceCard(
            onTap: onOpenDiagnostics,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const WalletIconBadge(
                  icon: CupertinoIcons.speedometer,
                  tint: AppColors.gpGreenAccent,
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '5G Speed Test',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Diagnostics',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: WalletSurfaceCard(
            onTap: onOpenRoaming,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const WalletIconBadge(
                  icon: CupertinoIcons.qrcode,
                  tint: AppColors.walletPurpleAccent,
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Digital eSIM',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '& Roaming',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
      duration: const Duration(milliseconds: 4000),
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
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 11,
            ),
            decoration: ShapeDecoration(
              shape: ContinuousRectangleBorder(
                borderRadius: BorderRadius.circular(36),
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.28),
                  width: 0.9,
                ),
              ),
              gradient: const LinearGradient(
                colors: [
                  AppColors.walletNavyDeep,
                  AppColors.walletNavyMid,
                  AppColors.walletBlueElectric,
                ],
              ),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(24, 24),
                        painter: _FabOrbitPainter(phase: phase),
                      ),
                      const Icon(
                        CupertinoIcons.sparkles,
                        color: Colors.white,
                        size: 13,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Ask AI',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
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
        ..color = Colors.white.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    final dotX = center.dx + math.cos(phase) * radius;
    final dotY = center.dy + math.sin(phase) * radius;
    canvas.drawCircle(
      Offset(dotX, dotY),
      2.5,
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
        Color(0xFF28262B),
        Color(0xFF3E3538),
        Color(0xFF5C4540),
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
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.bolt_fill,
                      color: AppColors.walletGoldAccent,
                      size: 13,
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
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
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
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '15 Days Validity  |  Now Tk 299 (Reg Tk 499)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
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
                  foregroundColor: const Color(0xFF1D1D1F),
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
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
    [Color(0xFF1A2422), Color(0xFF2E4743)],
    [Color(0xFF23252A), Color(0xFF3E4652)],
    [Color(0xFF282430), Color(0xFF47415A)],
    [Color(0xFF1D2E27), Color(0xFF35594A)],
    [Color(0xFF332624), Color(0xFF5D433C)],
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
                icon: const Icon(CupertinoIcons.chevron_right, size: 14),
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
          height: 146,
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
                            decoration: ShapeDecoration(
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              color: Colors.white.withValues(alpha: 0.16),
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
                            CupertinoIcons.arrow_right,
                            color: Colors.white.withValues(alpha: 0.80),
                            size: 15,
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
          CupertinoIcons.checkmark_alt_circle_fill,
          color: AppColors.gpGreenAccent,
        ),
        title: const Text('Daily Bonus'),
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
                icon: CupertinoIcons.gift_fill,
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
                      '$starStatus  |  $gpPoints GP Points (6 Levels)',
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
                    shape: ContinuousRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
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
                    shape: ContinuousRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Levels & Redeem',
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
    AppColors.gpCyanPrimary,
    AppColors.gpOrangeAccent,
    AppColors.gpGreenAccent,
    AppColors.walletPurpleAccent,
    AppColors.softSlateTint,
  ];
  static const _icons = [
    CupertinoIcons.play_rectangle,
    CupertinoIcons.film,
    CupertinoIcons.bolt_circle,
    CupertinoIcons.sportscourt,
    CupertinoIcons.heart,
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
                icon: const Icon(CupertinoIcons.chevron_right, size: 14),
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
              final icon = _icons[index % _icons.length];
              return SizedBox(
                width: 172,
                child: WalletSurfaceCard(
                  onTap: onOpenHubClick,
                  borderColor: color.withValues(alpha: 0.25),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          WalletIconBadge(
                            icon: icon,
                            tint: color,
                            size: 38,
                          ),
                          if (item.badgeText != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: ShapeDecoration(
                                shape: ContinuousRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                color: color.withValues(alpha: 0.85),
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
              icon: const Icon(CupertinoIcons.chevron_right, size: 14),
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
                                ? CupertinoIcons.gift
                                : CupertinoIcons.clock,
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
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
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
              icon: const Icon(CupertinoIcons.chevron_right, size: 14),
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
                            decoration: ShapeDecoration(
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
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
                      CupertinoIcons.gift,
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
          'Share referral code MYGP-ARAFAT with any friend. When they join myGP, both of you receive 500 MB bonus data!',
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
      borderColor: scheme.outlineVariant.withValues(alpha: 0.7),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const WalletIconBadge(
            icon: CupertinoIcons.person_2,
            tint: AppColors.walletPurpleAccent,
            size: 42,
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
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Reverted rounded top-corner bottom bar with 3-bar corner Menu tab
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const items = [
      (label: 'Home', icon: CupertinoIcons.house_fill),
      (label: 'Offers', icon: CupertinoIcons.tag_fill),
      (label: 'Flexiplan', icon: CupertinoIcons.slider_horizontal_3),
      (label: 'Lifestyle', icon: CupertinoIcons.compass_fill),
      (label: 'Menu', icon: Icons.menu_rounded),
    ];

    final activeIndex = selectedTab.clamp(0, items.length - 1);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
            width: 0.9,
          ),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: NavigationBar(
          selectedIndex: activeIndex,
          onDestinationSelected: onTabSelected,
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: scheme.primaryContainer,
          indicatorShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          destinations: List.generate(items.length, (i) {
            final item = items[i];
            final selected = activeIndex == i;
            return NavigationDestination(
              icon: AnimatedScale(
                scale: selected ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: Icon(
                  item.icon,
                  size: 21,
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
