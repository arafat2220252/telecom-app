import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'controllers/action_result.dart';
import 'controllers/home_controller.dart';
import 'controllers/login_controller.dart';
import 'firebase_options.dart';
import 'models/models.dart';
import 'services/ai_agent_service.dart';
import 'services/app_integrations_config.dart';
import 'services/biometric_auth_service.dart';
import 'services/mygp_backend_repository.dart';
import 'theme/app_theme.dart';
import 'ui/components/dark_mode_starfall.dart';
import 'ui/screens/ai_agent_screen.dart';
import 'ui/screens/analytics_screen.dart';
import 'ui/screens/balance_transfer_screen.dart';
import 'ui/screens/bill_pay_screen.dart';
import 'ui/screens/emergency_balance_screen.dart';
import 'ui/screens/flexiplan_screen.dart';
import 'ui/screens/gift_pack_screen.dart';
import 'ui/screens/gp_points_screen.dart';
import 'ui/screens/history_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/home_tabs_content.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/network_diagnostics_screen.dart';
import 'ui/screens/notifications_screen.dart';
import 'ui/screens/pack_detail_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'ui/screens/recharge_screen.dart';
import 'ui/screens/roaming_esim_screen.dart';
import 'ui/screens/vas_services_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppIntegrationsConfig.instance.loadFromStorage();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('[MYGP Firebase] Init skipped/fallback: $e');
  }
  runApp(const MyGpApp());
}

class MyGpApp extends StatefulWidget {
  const MyGpApp({
    super.key,
    this.loginStepDelay = const Duration(milliseconds: 800),
    this.homeAsyncDelay = const Duration(milliseconds: 500),
    this.biometricService,
    this.backendRepository,
  });

  final Duration loginStepDelay;
  final Duration homeAsyncDelay;
  final BiometricAuthService? biometricService;
  final MyGpBackendRepository? backendRepository;

  @override
  State<MyGpApp> createState() => _MyGpAppState();
}

class _MyGpAppState extends State<MyGpApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final MyGpBackendRepository _backendRepository;
  late final LoginController _loginController;
  late final HomeController _homeController;
  ThemeMode _themeMode = ThemeMode.system;
  bool _wasLoggedIn = false;

  MyGpBackendRepository _resolveRepository() {
    if (widget.backendRepository != null) {
      return widget.backendRepository!;
    }
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseBackendRepository();
      }
    } catch (_) {}
    return InMemoryBackendRepository();
  }

  @override
  void initState() {
    super.initState();
    _backendRepository = _resolveRepository();
    _loginController = LoginController(
      stepDelay: widget.loginStepDelay,
      biometricService: widget.biometricService,
      repository: _backendRepository,
    );
    _homeController = HomeController(
      asyncDelay: widget.homeAsyncDelay,
      repository: _backendRepository,
    );
    _loginController.addListener(_syncLoginUserToHome);
    _loginController.checkBiometrics();
    if (_backendRepository.isCloudEnabled) {
      _loginController.restoreExistingSession();
    }
  }

  void _syncLoginUserToHome() {
    final loginState = _loginController.state;
    if (loginState.isLoggedIn && !_wasLoggedIn) {
      _wasLoggedIn = true;
      final session = loginState.sessionData;
      if (session != null) {
        _homeController.hydrateSession(session);
      } else {
        final loggedUser = loginState.user;
        if (loggedUser != null) {
          _homeController.updateUser(
            _homeController.state.user.copyWith(
              phoneNumber: loggedUser.phoneNumber,
              name: loggedUser.name,
              email: loggedUser.email.isNotEmpty
                  ? loggedUser.email
                  : _homeController.state.user.email,
              userType: loggedUser.userType,
              starStatus: loggedUser.starStatus,
              gpPoints: loggedUser.gpPoints,
              profileCompleted: loggedUser.profileCompleted,
            ),
          );
        }
      }
      _homeController.selectTab(0);
    } else if (!loginState.isLoggedIn) {
      _wasLoggedIn = false;
    }
  }

  @override
  void dispose() {
    _loginController.removeListener(_syncLoginUserToHome);
    _loginController.dispose();
    _homeController.dispose();
    super.dispose();
  }

  void _toggleThemeMode(BuildContext context) {
    final effectiveDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    setState(() {
      _themeMode = effectiveDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void _popRoute() {
    _navigatorKey.currentState?.maybePop();
  }

  void _pushScreen(WidgetBuilder builder) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => DarkModeStarfallBackdrop(
          child: AnimatedBuilder(
            animation: _homeController,
            builder: (ctx, _) => builder(ctx),
          ),
        ),
      ),
    );
  }

  void _handleLogout() {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _loginController.logout();
    _homeController.selectTab(0);
  }

  void _openRecharge({
    double initialAmount = 100.0,
    String initialMethod = 'bKash',
  }) {
    final user = _homeController.state.user;
    _pushScreen(
      (_) => RechargeScreen(
        userPhoneNumber: user.phoneNumber,
        currentBalanceBdt: _homeController.state.balanceInfo.mainBalanceBdt,
        userName: user.name,
        userEmail: user.email,
        initialAmount: initialAmount,
        initialMethod: initialMethod,
        onRecharge: _homeController.rechargeBalance,
        onBack: _popRoute,
      ),
    );
  }

  void _openFlexiplan() {
    _pushScreen(
      (_) => FlexiplanScreen(
        mainBalanceBdt: _homeController.state.balanceInfo.mainBalanceBdt,
        fnfNumbers: _homeController.state.fnfNumbers,
        onPurchaseFlexiplan: _homeController.purchaseFlexiplan,
        onBack: _popRoute,
      ),
    );
  }

  void _openLifestyle() {
    _pushScreen(
      (_) => LifestyleScreen(
        lifestyleItems: _homeController.state.lifestyleItems,
        dailySpinClaimed: _homeController.state.dailySpinClaimed,
        onClaimDailySpin: _homeController.claimDailySpinBonus,
        onToggleLifestyle: _homeController.toggleLifestyleSubscription,
        onBack: _popRoute,
      ),
    );
  }

  void _openAnalytics() {
    _pushScreen(
      (_) => AnalyticsScreen(
        balanceInfo: _homeController.state.balanceInfo,
        transactions: _homeController.state.transactions,
        onOpenFlexiplan: () {
          _popRoute();
          _openFlexiplan();
        },
        onBack: _popRoute,
      ),
    );
  }

  void _openNetworkCare() {
    _pushScreen(
      (_) => NetworkDiagnosticsScreen(
        onBack: _popRoute,
      ),
    );
  }

  void _openRoamingEsim() {
    _pushScreen(
      (_) => RoamingEsimScreen(
        mainBalanceBdt: _homeController.state.balanceInfo.mainBalanceBdt,
        esimActive: _homeController.state.esimActive,
        roamingEnabled: _homeController.state.roamingEnabled,
        selectedCountry: _homeController.state.roamingCountry,
        onActivateRoaming: _homeController.activateRoamingPack,
        onToggleEsim: _homeController.toggleEsimProfile,
        onBack: _popRoute,
      ),
    );
  }

  void _openBillPay() {
    final user = _homeController.state.user;
    _pushScreen(
      (_) => BillPayScreen(
        mainBalanceBdt: _homeController.state.balanceInfo.mainBalanceBdt,
        userPhoneNumber: user.phoneNumber,
        userName: user.name,
        userEmail: user.email,
        onPayBill: _homeController.payUtilityBill,
        onSslCommerzBillSettled: _homeController.rechargeBalance,
        onBack: _popRoute,
      ),
    );
  }

  void _openHistory() {
    _pushScreen(
      (_) => HistoryScreen(
        transactions: _homeController.state.transactions,
        onBack: _popRoute,
      ),
    );
  }

  void _openPackDetail(String packId) {
    _pushScreen((_) {
      final homeState = _homeController.state;
      final candidates = homeState.allPacks.isNotEmpty
          ? homeState.allPacks
          : homeState.featuredPacks;
      PackItem? found;
      for (final p in candidates) {
        if (p.id == packId) {
          found = p;
          break;
        }
      }
      return PackDetailScreen(
        pack: found,
        mainBalanceBdt: homeState.balanceInfo.mainBalanceBdt,
        onBuyPack: _homeController.purchasePack,
        onSendAsGift: (id) => _openGiftPack(preselectedPackId: id),
        onBack: _popRoute,
      );
    });
  }

  void _openGiftPack({String? preselectedPackId}) {
    _pushScreen((_) {
      final homeState = _homeController.state;
      final packs = homeState.allPacks.isNotEmpty
          ? homeState.allPacks
          : homeState.featuredPacks;
      return GiftPackScreen(
        packs: packs,
        fnfNumbers: homeState.fnfNumbers,
        mainBalanceBdt: homeState.balanceInfo.mainBalanceBdt,
        preselectedPackId: preselectedPackId,
        onSendGift: _homeController.sendGiftPack,
        onBack: _popRoute,
      );
    });
  }

  void _openBalanceTransfer() {
    _pushScreen(
      (_) => BalanceTransferScreen(
        mainBalanceBdt: _homeController.state.balanceInfo.mainBalanceBdt,
        fnfNumbers: _homeController.state.fnfNumbers,
        onTransferBalance: _homeController.transferBalance,
        onBack: _popRoute,
      ),
    );
  }

  void _openGpPoints() {
    _pushScreen(
      (_) => GpPointsScreen(
        gpPoints: _homeController.state.user.gpPoints,
        starStatus: _homeController.state.user.starStatus,
        rewards: _homeController.state.rewardOffers,
        onRedeemReward: _homeController.redeemGpPoints,
        onBack: _popRoute,
      ),
    );
  }

  void _openEmergencyBalance() {
    _pushScreen(
      (_) => EmergencyBalanceScreen(
        mainBalanceBdt: _homeController.state.balanceInfo.mainBalanceBdt,
        emergencyDueBdt: _homeController.state.balanceInfo.emergencyBalanceBdt,
        onClaimLoan: _homeController.claimEmergencyBalance,
        onRepayLoan: _homeController.repayEmergencyBalance,
        onBack: _popRoute,
      ),
    );
  }

  void _openVasServices() {
    _pushScreen(
      (_) => VasServicesScreen(
        services: _homeController.state.vasServices,
        onToggleService: _homeController.toggleVasService,
        onBack: _popRoute,
      ),
    );
  }

  void _openNotifications() {
    _pushScreen(
      (_) => NotificationsScreen(
        notifications: _homeController.state.notifications,
        onMarkRead: _homeController.markNotificationRead,
        onMarkAllRead: _homeController.markAllNotificationsRead,
        onBack: _popRoute,
      ),
    );
  }

  void _openProfile() {
    _pushScreen(
      (_) => ProfileScreen(
        user: _homeController.state.user,
        fnfNumbers: _homeController.state.fnfNumbers,
        esimActive: _homeController.state.esimActive,
        roamingEnabled: _homeController.state.roamingEnabled,
        onAddFnf: _homeController.addFnfNumber,
        onRemoveFnf: _homeController.removeFnfNumber,
        onSaveProfileSetup: _homeController.updateProfileSetup,
        onLogout: _handleLogout,
        onBack: _popRoute,
      ),
    );
  }

  ActionResult _executeAiTask(AiTaskCommand task) {
    final homeState = _homeController.state;
    switch (task.type) {
      case AiTaskType.recharge:
        final amount = task.amountBdt ?? 100.0;
        final method = task.paymentMethod ?? 'SSLCommerz (Free Sandbox)';
        if (method.toLowerCase().contains('ssl')) {
          _openRecharge(initialAmount: amount, initialMethod: method);
          return ActionResult.success(
            'Opened SSLCommerz Free Sandbox checkout for Tk ${amount.toInt()}.',
          );
        }
        return _homeController.rechargeBalance(
          amount,
          task.phoneNumber ?? homeState.user.phoneNumber,
          method,
        );
      case AiTaskType.buyPack:
        return _homeController.purchasePack(task.packId ?? 'p9');
      case AiTaskType.createFlexiplan:
        final dataMb = task.dataMb ?? 5120;
        final mins = task.minutes ?? 100;
        final sms = task.sms ?? 50;
        final days = task.validityDays ?? 7;
        final price = task.amountBdt ??
            ((dataMb / 1024.0) * 22.0 + mins * 0.65 + days * 2.0);
        return _homeController.purchaseFlexiplan(
          dataMb: dataMb,
          minutes: mins,
          sms: sms,
          validityDays: days,
          priceBdt: price,
          recipientNumber: task.phoneNumber,
        );
      case AiTaskType.giftPack:
        final recipient = task.phoneNumber;
        if (recipient == null || recipient.length != 11) {
          _openGiftPack(preselectedPackId: task.packId);
          return ActionResult.success('Opened Gift Store to select recipient.');
        }
        return _homeController.sendGiftPack(
          task.packId ?? 'p5',
          recipient,
          task.note ?? 'Sent via MYGP AI Agent',
        );
      case AiTaskType.transferBalance:
        final recipient = task.phoneNumber ?? '';
        final amount = task.amountBdt ?? 50.0;
        return _homeController.transferBalance(recipient, amount);
      case AiTaskType.payBill:
        return _homeController.payUtilityBill(
          biller: task.biller ?? 'DESCO Prepaid',
          accountNumber: task.accountNumber ?? '44901283',
          amountBdt: task.amountBdt ?? 120.0,
        );
      case AiTaskType.emergencyLoan:
        return _homeController.claimEmergencyBalance(task.amountBdt ?? 20.0);
      case AiTaskType.repayEmergency:
        return _homeController.repayEmergencyBalance();
      case AiTaskType.redeemPoints:
        return _homeController.redeemGpPoints(task.rewardId ?? 'r1');
      case AiTaskType.toggleEsim:
        return _homeController.toggleEsimProfile();
      case AiTaskType.addFnf:
        return _homeController.addFnfNumber(task.phoneNumber ?? '');
      case AiTaskType.openScreen:
      case AiTaskType.none:
        return ActionResult.success('Ready.');
    }
  }

  void _openAiAgent() {
    _pushScreen(
      (_) => AiAgentScreen(
        state: _homeController.state,
        onExecuteTask: _executeAiTask,
        onNavigateAction: (actionType) {
          switch (actionType) {
            case AiQuickActionType.recharge:
              _openRecharge(initialMethod: 'SSLCommerz (Free Sandbox)');
            case AiQuickActionType.flashDeal:
              _openPackDetail('p9');
            case AiQuickActionType.giftPack:
              _openGiftPack();
            case AiQuickActionType.flexiplan:
              _openFlexiplan();
            case AiQuickActionType.gpPoints:
              _openGpPoints();
            case AiQuickActionType.emergency:
              _openEmergencyBalance();
            case AiQuickActionType.profileSetup:
              _openProfile();
          }
        },
        onBack: _popRoute,
      ),
    );
  }

  void _handleQuickAction(String actionId) {
    switch (actionId) {
      case 'flexiplan':
        _homeController.selectTab(2);
      case 'gift':
        _openGiftPack();
      case 'transfer':
        _openBalanceTransfer();
      case 'internet':
        _homeController.selectOfferCategory(PackCategory.internet);
      case 'minute':
        _homeController.selectOfferCategory(PackCategory.minute);
      case 'offers':
        _homeController.selectOfferCategory(null);
      case 'roaming':
        _openRoamingEsim();
      case 'bills':
        _openBillPay();
      case 'history':
        _openHistory();
      case 'points':
        _openGpPoints();
      case 'emergency':
        _openEmergencyBalance();
      case 'services':
        _openVasServices();
      default:
        _openProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'myGP',
      debugShowCheckedModeBanner: false,
      theme: MyGpTheme.light(),
      darkTheme: MyGpTheme.dark(),
      themeMode: _themeMode,
      navigatorKey: _navigatorKey,
      builder: (context, child) => DarkModeStarfallHost(
        child: child ?? const SizedBox.shrink(),
      ),
      home: DarkModeStarfallBackdrop(
        child: AnimatedBuilder(
          animation: Listenable.merge([_loginController, _homeController]),
          builder: (context, _) {
            final loginState = _loginController.state;
            if (!loginState.isLoggedIn) {
              return LoginScreen(
                state: loginState,
                onPhoneNumberChanged: _loginController.onPhoneNumberChanged,
                onOtpCodeChanged: _loginController.onOtpCodeChanged,
                onSendOtp: _loginController.sendOtp,
                onVerifyOtp: _loginController.verifyOtp,
                onEditPhoneNumber: _loginController.editPhoneNumber,
                onBiometricAuth: _loginController.authenticateWithBiometric,
                onToggleThemeMode: () => _toggleThemeMode(context),
                onLoginSuccess: _syncLoginUserToHome,
              );
            }

            return HomeScreen(
              state: _homeController.state,
              onActionClick: _handleQuickAction,
              onTabSelected: _homeController.selectTab,
              onToggleThemeMode: () => _toggleThemeMode(context),
              onRefreshBalance: _homeController.refreshBalance,
              onRechargeClick: _openRecharge,
              onRechargeWithMethod: (method) =>
                  _openRecharge(initialMethod: method),
              onPackClick: _openPackDetail,
              onGiftPackClick: (id) => _openGiftPack(preselectedPackId: id),
              onSelectOfferCategory: _homeController.selectOfferCategory,
              onPurchaseFlexiplan: _homeController.purchaseFlexiplan,
              onClaimDailySpin: _homeController.claimDailySpinBonus,
              onToggleLifestyle: _homeController.toggleLifestyleSubscription,
              onNavigateToAnalytics: _openAnalytics,
              onNavigateToNetworkCare: _openNetworkCare,
              onNavigateToRoamingEsim: _openRoamingEsim,
              onNavigateToBillPay: _openBillPay,
              onNavigateToLifestyle: _openLifestyle,
              onNavigateToBalanceTransfer: _openBalanceTransfer,
              onNavigateToFlexiplan: _openFlexiplan,
              onNavigateToEmergency: _openEmergencyBalance,
              onNavigateToGpPoints: _openGpPoints,
              onNavigateToHistory: _openHistory,
              onNavigateToVas: _openVasServices,
              onNavigateToNotifications: _openNotifications,
              onNavigateToProfile: _openProfile,
              onNavigateToAiAgent: _openAiAgent,
              onLogout: _handleLogout,
            );
          },
        ),
      ),
    );
  }
}
