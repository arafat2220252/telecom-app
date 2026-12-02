import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mygp/controllers/home_controller.dart';
import 'package:mygp/main.dart';
import 'package:mygp/services/biometric_auth_service.dart';
import 'package:mygp/theme/app_theme.dart';
import 'package:mygp/ui/screens/gp_points_screen.dart';
import 'package:mygp/ui/screens/home_screen.dart';

class _TestBiometricAuthService implements BiometricAuthService {
  _TestBiometricAuthService({
    required this.outcome,
    this.capability = const BiometricCapability(
      isDeviceSupported: true,
      canCheckBiometrics: true,
      enrolledTypes: <BiometricType>[BiometricType.fingerprint],
    ),
  });

  final BiometricAuthOutcome outcome;
  final BiometricCapability capability;

  @override
  Future<BiometricCapability> checkCapability() async => capability;

  @override
  Future<BiometricAuthOutcome> authenticate({required String method}) async =>
      outcome;
}

void main() {
  testWidgets(
      'Single-page login supports 1 phone number OTP login and auto-signup without popups',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.cancelled,
            message: 'Cancelled',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('MYGP'), findsOneWidget);
    expect(find.text('Welcome'), findsNothing);
    expect(find.text('WELCOME TO'), findsNothing);
    expect(find.byKey(const Key('login_theme_toggle_button')), findsOneWidget);
    expect(find.text('LOG IN / SIGN UP'), findsOneWidget);
    expect(find.text('Fingerprint'), findsOneWidget);
    expect(find.text('Face ID'), findsOneWidget);

    // Toggle dark mode directly on login screen and verify starfall backdrop
    expect(find.byKey(const Key('dark_mode_starfall_layer')), findsNothing);
    await tester.tap(find.byKey(const Key('login_theme_toggle_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('dark_mode_starfall_layer')), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Mobile Number'),
      '01799887766',
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('LOG IN / SIGN UP'));
    await tester.tap(find.text('LOG IN / SIGN UP'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('VERIFY & LOG IN'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('otp_hidden_input')),
      '1234',
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('VERIFY & LOG IN'));
    await tester.tap(find.text('VERIFY & LOG IN'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Usage Dashboard'), findsOneWidget);
    expect(find.text('CYCLE ALLOWANCES'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Offers'), findsOneWidget);
    expect(find.text('Flexiplan'), findsOneWidget);
    expect(find.text('Lifestyle'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Fingerprint unlock signs directly into HomeScreen with Menu tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.authenticated,
            message: 'Fingerprint authentication successful',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('01712345678'), findsOneWidget);
    expect(find.text('LIVE 5G'), findsOneWidget);
    expect(find.byKey(const Key('header_live_avatar')), findsOneWidget);
    expect(find.text('TOP UP VIA'), findsOneWidget);
    expect(find.byKey(const Key('topup_swipe_pager')), findsOneWidget);
    expect(find.text('bKash'), findsOneWidget);
    expect(find.text('Nagad'), findsOneWidget);
    expect(find.text('Rocket'), findsOneWidget);
    expect(find.text('GPAY'), findsOneWidget);

    // Swipe Top-Up shortcut pager to Quick Shortcuts page
    await tester.ensureVisible(find.byKey(const Key('topup_swipe_pager')));
    await tester.fling(
      find.byKey(const Key('topup_swipe_pager')),
      const Offset(-500, 0),
      1200,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('QUICK SHORTCUTS'), findsOneWidget);
    expect(find.text('Auto Pay'), findsOneWidget);

    // Open 3-bar Menu corner tab
    await tester.tap(find.text('Menu'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('All Features & Menu'), findsOneWidget);
    expect(find.text('5G Speed Test & Network Care'), findsOneWidget);
    expect(find.text('Roaming & Digital eSIM'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Not-enrolled biometric shows inline notice instead of popup',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          capability: const BiometricCapability(
            isDeviceSupported: false,
            canCheckBiometrics: false,
            enrolledTypes: <BiometricType>[],
          ),
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.notEnrolled,
            message: 'No biometrics enrolled.',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Face ID'));
    await tester.tap(find.text('Face ID'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(const Key('login_inline_notice')), findsOneWidget);
    expect(find.textContaining('Face ID setup required'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
      'Home screen dark mode toggle icon switches between light and dark theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.authenticated,
            message: 'Fingerprint authentication successful',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump(const Duration(milliseconds: 500));

    final toggleFinder = find.byKey(const Key('theme_toggle_button'));
    expect(toggleFinder, findsOneWidget);

    final initialBrightness =
        Theme.of(tester.element(toggleFinder)).brightness;
    expect(initialBrightness, Brightness.light);
    expect(find.byKey(const Key('dark_mode_starfall_layer')), findsNothing);

    await tester.tap(toggleFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final toggledBrightness =
        Theme.of(tester.element(toggleFinder)).brightness;
    expect(toggledBrightness, Brightness.dark);
    expect(find.byKey(const Key('dark_mode_starfall_layer')), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).scaffoldBackgroundColor,
      Colors.transparent,
    );

    // Pushed screen in dark mode also gets the starfall backdrop
    await tester.tap(find.text('Menu'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('5G Speed Test & Network Care'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const Key('dark_mode_starfall_layer')),
      findsAtLeastNWidgets(1),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('GP Points screen displays 6 loyalty levels',
      (WidgetTester tester) async {
    final homeController = HomeController(
      asyncDelay: Duration.zero,
      autoLoad: false,
    );
    addTearDown(homeController.dispose);
    await homeController.loadHomeData();

    await tester.pumpWidget(
      MaterialApp(
        theme: MyGpTheme.light(),
        home: GpPointsScreen(
          gpPoints: homeController.state.user.gpPoints,
          starStatus: homeController.state.user.starStatus,
          rewards: homeController.state.rewardOffers,
          onRedeemReward: homeController.redeemGpPoints,
          onBack: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('GP Star Loyalty Levels'), findsOneWidget);
    expect(find.text('L1 - Bronze Member'), findsOneWidget);
    expect(find.text('L2 - Silver Star'), findsOneWidget);
    expect(find.text('L3 - Gold Star'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('L4 - Platinum Star'), findsOneWidget);
    expect(find.text('L5 - Signature Black'), findsOneWidget);
    expect(find.text('L6 - Diamond Elite'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Home screen renders US-bank usage dashboard and services',
      (WidgetTester tester) async {
    final homeController = HomeController(
      asyncDelay: Duration.zero,
      autoLoad: false,
    );
    addTearDown(homeController.dispose);
    await homeController.loadHomeData();

    await tester.pumpWidget(
      MaterialApp(
        theme: MyGpTheme.light(),
        home: HomeScreen(
          state: homeController.state,
          onActionClick: (_) {},
          onTabSelected: homeController.selectTab,
          onToggleThemeMode: () {},
          onRefreshBalance: () {},
          onRechargeClick: () {},
          onRechargeWithMethod: (_) {},
          onPackClick: (_) {},
          onGiftPackClick: (_) {},
          onSelectOfferCategory: homeController.selectOfferCategory,
          onPurchaseFlexiplan: homeController.purchaseFlexiplan,
          onClaimDailySpin: homeController.claimDailySpinBonus,
          onToggleLifestyle: homeController.toggleLifestyleSubscription,
          onNavigateToAnalytics: () {},
          onNavigateToNetworkCare: () {},
          onNavigateToRoamingEsim: () {},
          onNavigateToBillPay: () {},
          onNavigateToLifestyle: () {},
          onNavigateToBalanceTransfer: () {},
          onNavigateToFlexiplan: () {},
          onNavigateToEmergency: () {},
          onNavigateToGpPoints: () {},
          onNavigateToHistory: () {},
          onNavigateToVas: () {},
          onNavigateToNotifications: () {},
          onNavigateToProfile: () {},
          onNavigateToAiAgent: () {},
          onLogout: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('01700000000'), findsOneWidget);
    expect(find.text('Usage Dashboard'), findsOneWidget);
    expect(find.text('CYCLE ALLOWANCES'), findsOneWidget);
    expect(find.text('Ask AI'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Quick Services'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Profile Avatar Studio supports Profile Photo and AI Avatar setup',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.authenticated,
            message: 'Fingerprint authentication successful',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.byKey(const Key('header_live_avatar')));
    await tester.tap(find.byKey(const Key('header_live_avatar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Profile & Avatar Studio'), findsOneWidget);
    expect(find.text('Profile Photo'), findsOneWidget);
    expect(find.text('AI Avatar'), findsOneWidget);

    await tester.tap(find.text('AI Avatar'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('generate_ai_avatar_button')));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('Generated AI avatar variant'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('SIM, Security & Useful Details'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('LoginScreen detects BD operators and displays OTP gateway pill',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.cancelled,
            message: 'Cancelled',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const Key('login_otp_gateway_button')), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Mobile Number'),
      '01812345678',
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('ROBI'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Mobile Number'),
      '01912345678',
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('BL'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('AiAgentScreen executes tasks and RechargeScreen shows SSLCommerz',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
        biometricService: _TestBiometricAuthService(
          outcome: const BiometricAuthOutcome(
            status: BiometricAuthStatus.authenticated,
            message: 'Fingerprint authentication successful',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Open Recharge screen via Top Up and verify SSLCommerz (Free Sandbox) option
    await tester.tap(find.text('Top Up'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('SSLCommerz (Free Sandbox)'), findsOneWidget);

    // Pop back to Home
    await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Open AI Agent screen
    await tester.tap(find.text('Ask AI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('ai_api_settings_button')), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Pay DESCO bill 150 tk',
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Pay DESCO Prepaid Tk 150'), findsOneWidget);
    await tester.tap(find.text('Pay DESCO Prepaid Tk 150'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('Task completed:'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
