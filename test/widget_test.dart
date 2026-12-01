import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mygp/controllers/home_controller.dart';
import 'package:mygp/main.dart';
import 'package:mygp/services/biometric_auth_service.dart';
import 'package:mygp/theme/app_theme.dart';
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
      'Entry screen shows separate Log In and Sign Up options without Quick Demo or 3D text',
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

    expect(find.text('myGP'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.textContaining('Quick Demo'), findsNothing);
    expect(find.textContaining('3D'), findsNothing);
    expect(find.textContaining('Wallet'), findsNothing);

    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Log In to myGP'), findsOneWidget);
    expect(find.text('Continue with OTP'), findsOneWidget);
    expect(find.text('Fingerprint'), findsOneWidget);
    expect(find.text('Face ID'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Sign Up'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Create myGP Account'), findsOneWidget);
    expect(find.text('Send Verification OTP'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Sign Up flow creates account and opens HomeScreen',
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

    await tester.tap(find.text('Sign Up'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.enterText(
      find.widgetWithText(TextField, 'Full Name'),
      'Nadia Rahman',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Mobile Number'),
      '01712345678',
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('Send Verification OTP'));
    await tester.tap(find.text('Send Verification OTP'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Create Account'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).last,
      '1234',
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Nadia'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Offers'), findsOneWidget);
    expect(find.text('Flexiplan'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Fingerprint unlock from Log In signs directly into HomeScreen',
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

    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('myGP'), findsOneWidget);
    expect(find.text('Usage Dashboard'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Offers'), findsOneWidget);
    expect(find.text('Flexiplan'), findsOneWidget);
    expect(find.text('Lifestyle'), findsNothing);
    expect(find.text('Menu'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Not-enrolled biometric shows setup guidance dialog',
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

    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Face ID'));
    await tester.tap(find.text('Face ID'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Face ID Setup Required'), findsOneWidget);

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

    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump(const Duration(milliseconds: 500));

    final toggleFinder = find.byKey(const Key('theme_toggle_button'));
    expect(toggleFinder, findsOneWidget);

    final initialBrightness =
        Theme.of(tester.element(toggleFinder)).brightness;
    expect(initialBrightness, Brightness.light);

    await tester.tap(toggleFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final toggledBrightness =
        Theme.of(tester.element(toggleFinder)).brightness;
    expect(toggledBrightness, Brightness.dark);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Home screen renders hero, usage gauges, services, and AI',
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
          onPackClick: (_) {},
          onGiftPackClick: (_) {},
          onSelectOfferCategory: homeController.selectOfferCategory,
          onPurchaseFlexiplan: homeController.purchaseFlexiplan,
          onClaimDailySpin: homeController.claimDailySpinBonus,
          onToggleLifestyle: homeController.toggleLifestyleSubscription,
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

    expect(find.text('myGP'), findsOneWidget);
    expect(find.text('Usage Dashboard'), findsOneWidget);
    expect(find.textContaining('Profile Setup'), findsOneWidget);
    expect(find.text('Ask AI'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Quick Services'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
