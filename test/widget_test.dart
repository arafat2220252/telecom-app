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
  testWidgets('Lock screen renders and quick demo unlock transitions to OTP',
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
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('myGP'), findsOneWidget);
    expect(find.text('3D LOCK'), findsOneWidget);
    expect(find.text('Continue with OTP'), findsOneWidget);
    expect(find.text('Quick Demo Unlock'), findsOneWidget);

    await tester.ensureVisible(find.text('Quick Demo Unlock'));
    await tester.tap(find.text('Quick Demo Unlock'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Verify & Unlock Wallet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Fingerprint unlock signs directly into HomeScreen',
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
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('Fingerprint'));
    await tester.tap(find.text('Fingerprint'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('MYGP WALLET'), findsOneWidget);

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
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('Face ID'));
    await tester.tap(find.text('Face ID'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Face ID Setup Required'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Home screen renders wallet hero, usage gauges, services, and AI',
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
          onRefreshBalance: () {},
          onRechargeClick: () {},
          onPackClick: (_) {},
          onGiftPackClick: (_) {},
          onSelectOfferCategory: homeController.selectOfferCategory,
          onPurchaseFlexiplan: homeController.purchaseFlexiplan,
          onClaimDailySpin: homeController.claimDailySpinBonus,
          onToggleLifestyle: homeController.toggleLifestyleSubscription,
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

    expect(find.text('MYGP WALLET'), findsOneWidget);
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
