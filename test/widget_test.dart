import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygp/controllers/home_controller.dart';
import 'package:mygp/main.dart';
import 'package:mygp/theme/app_theme.dart';
import 'package:mygp/ui/screens/home_screen.dart';

void main() {
  testWidgets('Lock screen renders and quick demo unlock transitions to OTP',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MyGpApp(
        loginStepDelay: Duration.zero,
        homeAsyncDelay: Duration.zero,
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
