import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mygp/controllers/home_controller.dart';
import 'package:mygp/controllers/login_controller.dart';
import 'package:mygp/models/models.dart';
import 'package:mygp/services/biometric_auth_service.dart';
import 'package:mygp/services/mygp_backend_repository.dart';

class _FakeBiometricAuthService implements BiometricAuthService {
  _FakeBiometricAuthService({
    this.outcome = const BiometricAuthOutcome(
      status: BiometricAuthStatus.authenticated,
      message: 'Fingerprint authentication successful',
    ),
  });

  final BiometricAuthOutcome outcome;

  @override
  Future<BiometricCapability> checkCapability() async =>
      const BiometricCapability(
        isDeviceSupported: true,
        canCheckBiometrics: true,
        enrolledTypes: <BiometricType>[BiometricType.fingerprint],
      );

  @override
  Future<BiometricAuthOutcome> authenticate({required String method}) async =>
      outcome;
}

void main() {
  group('LoginController', () {
    late LoginController controller;

    setUp(() {
      controller = LoginController(stepDelay: Duration.zero);
    });

    tearDown(() {
      controller.dispose();
    });

    test('onPhoneNumberChanged sanitizes input to digits only up to 11 digits',
        () {
      controller.onPhoneNumberChanged('017-123-456789');
      expect(controller.state.phoneNumber, '01712345678');
    });

    test('onOtpCodeChanged sanitizes input to 4 digits', () {
      controller.onOtpCodeChanged('12345');
      expect(controller.state.otpCode, '1234');
    });

    test('sendOtp with valid number sets isOtpSent to true', () async {
      controller.onPhoneNumberChanged('01712345678');
      await controller.sendOtp();

      expect(controller.state.isOtpSent, isTrue);
      expect(controller.state.isLoading, isFalse);
    });

    test('sendOtp with short number sets error message', () async {
      controller.onPhoneNumberChanged('017123');
      await controller.sendOtp();

      expect(controller.state.isOtpSent, isFalse);
      expect(controller.state.errorMessage, isNotNull);
    });

    test('verifyOtp with valid 4-digit code logs user in', () async {
      controller.onPhoneNumberChanged('01712345678');
      await controller.sendOtp();

      controller.onOtpCodeChanged('1234');
      await controller.verifyOtp();

      expect(controller.state.isLoggedIn, isTrue);
      expect(controller.state.user, isNotNull);
    });

    test('verifyOtp auto-registers new number and recognizes existing number',
        () async {
      controller.onPhoneNumberChanged('01799887766');
      await controller.sendOtp();
      expect(controller.state.isOtpSent, isTrue);

      controller.onOtpCodeChanged('1234');
      await controller.verifyOtp();

      expect(controller.state.isLoggedIn, isTrue);
      expect(controller.state.isNewUser, isTrue);
      expect(controller.state.user?.phoneNumber, '01799887766');
      expect(controller.state.user?.starStatus, 'Silver Star');
      expect(controller.state.user?.gpPoints, 500);

      controller.logout();
      controller.onPhoneNumberChanged('01712345678');
      await controller.sendOtp();
      controller.onOtpCodeChanged('1234');
      await controller.verifyOtp();

      expect(controller.state.isLoggedIn, isTrue);
      expect(controller.state.isNewUser, isFalse);
      expect(controller.state.user?.name, 'Arafat Hossain');
      expect(controller.state.user?.starStatus, 'Platinum Star');
    });

    test('checkBiometrics updates biometricCapability state', () async {
      final fake = _FakeBiometricAuthService();
      final bioController = LoginController(
        stepDelay: Duration.zero,
        biometricService: fake,
      );
      addTearDown(bioController.dispose);

      final capability = await bioController.checkBiometrics();
      expect(capability.hasFingerprint, isTrue);
      expect(bioController.state.biometricCapability?.hasAnyEnrolled, isTrue);
    });

    test('authenticateWithBiometric logs user in when authenticated', () async {
      final fake = _FakeBiometricAuthService();
      final bioController = LoginController(
        stepDelay: Duration.zero,
        biometricService: fake,
      );
      addTearDown(bioController.dispose);

      final outcome =
          await bioController.authenticateWithBiometric('Fingerprint');

      expect(outcome.isAuthenticated, isTrue);
      expect(bioController.state.isLoggedIn, isTrue);
      expect(bioController.state.user, isNotNull);
    });

    test('authenticateWithBiometric keeps user logged out when cancelled',
        () async {
      final fake = _FakeBiometricAuthService(
        outcome: const BiometricAuthOutcome(
          status: BiometricAuthStatus.cancelled,
          message: 'Biometric authentication cancelled',
        ),
      );
      final bioController = LoginController(
        stepDelay: Duration.zero,
        biometricService: fake,
      );
      addTearDown(bioController.dispose);

      final outcome = await bioController.authenticateWithBiometric('Face ID');

      expect(outcome.isAuthenticated, isFalse);
      expect(bioController.state.isLoggedIn, isFalse);
      expect(bioController.state.user, isNull);
    });
  });

  group('HomeController', () {
    late HomeController controller;

    setUp(() {
      controller = HomeController(
        asyncDelay: Duration.zero,
        autoLoad: false,
      );
    });

    tearDown(() {
      controller.dispose();
    });

    test('initial user and balance state', () {
      final state = controller.state;
      expect(state.user.name, 'Arafat Hossain');
      expect(state.user.starStatus, 'Platinum Star');
      expect(state.balanceInfo.mainBalanceBdt, closeTo(184.50, 0.01));
      expect(state.balanceInfo.mainBalanceExpiry, 'Valid till 28 Nov 2025');
      expect(state.balanceInfo.internetVolumeMb, closeTo(4608.0, 0.01));
      expect(state.balanceInfo.minutesRemaining, 180);
      expect(state.balanceInfo.smsRemaining, 450);
    });

    test('loadHomeData populates quickActions and packs', () async {
      await controller.loadHomeData();

      final state = controller.state;
      expect(state.isLoading, isFalse);
      expect(state.quickActions, isNotEmpty);
      expect(state.featuredPacks, isNotEmpty);
      expect(state.allPacks.length, greaterThanOrEqualTo(state.featuredPacks.length));
      expect(state.specialOffers, isNotEmpty);
      expect(state.transactions, isNotEmpty);
      expect(state.vasServices, isNotEmpty);
      expect(state.rewardOffers, isNotEmpty);
      expect(state.lifestyleItems, isNotEmpty);

      final actionIds = state.quickActions.map((a) => a.id).toList();
      expect(actionIds, contains('flexiplan'));
      expect(actionIds, contains('internet'));
      expect(actionIds, contains('history'));
      expect(actionIds, contains('points'));
      expect(actionIds, contains('emergency'));
      expect(actionIds, contains('offers'));
    });

    test('selectTab updates selectedTab state', () {
      controller.selectTab(2);
      expect(controller.state.selectedTab, 2);

      controller.selectTab(4);
      expect(controller.state.selectedTab, 4);
    });

    test('refreshBalance increases balance', () async {
      await controller.loadHomeData();
      final initialBalance = controller.state.balanceInfo.mainBalanceBdt;

      await controller.refreshBalance();

      expect(
        controller.state.balanceInfo.mainBalanceBdt,
        closeTo(initialBalance + 50.0, 0.01),
      );
      expect(controller.state.isLoading, isFalse);
    });

    test('sendGiftPack deducts balance and adds gift transaction', () async {
      await controller.loadHomeData();
      final initialBalance = controller.state.balanceInfo.mainBalanceBdt;
      final initialTxCount = controller.state.transactions.length;

      final result = controller.sendGiftPack(
        'p5',
        '01711223344',
        'Happy Birthday',
      );

      expect(result.isSuccess, isTrue);
      expect(
        controller.state.balanceInfo.mainBalanceBdt,
        closeTo(initialBalance - 98.0, 0.01),
      );
      expect(controller.state.transactions.length, initialTxCount + 1);
      expect(
        controller.state.transactions.first.type,
        TransactionType.giftSent,
      );
    });

    test('transferBalance validates and updates balance', () async {
      await controller.loadHomeData();
      final initialBalance = controller.state.balanceInfo.mainBalanceBdt;

      final badResult = controller.transferBalance('1234', 50.0);
      expect(badResult.isFailure, isTrue);

      final okResult = controller.transferBalance('01711223344', 50.0);
      expect(okResult.isSuccess, isTrue);
      expect(
        controller.state.balanceInfo.mainBalanceBdt,
        closeTo(initialBalance - 50.0, 0.01),
      );
    });

    test('redeemGpPoints deducts points and adds data', () async {
      await controller.loadHomeData();
      final initialPoints = controller.state.user.gpPoints;
      final initialDataMb = controller.state.balanceInfo.internetVolumeMb;

      final result = controller.redeemGpPoints('r1');
      expect(result.isSuccess, isTrue);
      expect(controller.state.user.gpPoints, initialPoints - 450);
      expect(
        controller.state.balanceInfo.internetVolumeMb,
        closeTo(initialDataMb + 1024.0, 0.01),
      );
    });

    test('purchaseFlexiplan for self adds resources', () async {
      await controller.loadHomeData();
      final initialData = controller.state.balanceInfo.internetVolumeMb;
      final initialMins = controller.state.balanceInfo.minutesRemaining;

      final result = controller.purchaseFlexiplan(
        dataMb: 1024,
        minutes: 50,
        sms: 50,
        validityDays: 7,
        priceBdt: 68.0,
        recipientNumber: null,
      );

      expect(result.isSuccess, isTrue);
      expect(
        controller.state.balanceInfo.internetVolumeMb,
        closeTo(initialData + 1024.0, 0.01),
      );
      expect(controller.state.balanceInfo.minutesRemaining, initialMins + 50);
    });

    test('updateProfileSetup validates and awards bonus points', () async {
      await controller.loadHomeData();
      final initialPoints = controller.state.user.gpPoints;

      final invalidEmailResult = controller.updateProfileSetup(
        name: 'Arafat',
        email: 'invalid-email',
        userType: 'Prepaid',
        avatarColorIndex: 1,
        autoPayEnabled: true,
      );
      expect(invalidEmailResult.isFailure, isTrue);

      final validResult = controller.updateProfileSetup(
        name: 'Arafat Hossain',
        email: 'arafat@mygp.com',
        userType: 'Postpaid',
        avatarColorIndex: 2,
        autoPayEnabled: true,
      );
      expect(validResult.isSuccess, isTrue);

      final updatedUser = controller.state.user;
      expect(updatedUser.email, 'arafat@mygp.com');
      expect(updatedUser.userType, 'Postpaid');
      expect(updatedUser.avatarColorIndex, 2);
      expect(updatedUser.autoPayEnabled, isTrue);
      expect(updatedUser.profileCompleted, isTrue);
      expect(updatedUser.gpPoints, initialPoints + 100);
    });

    test('payUtilityBill, activateRoamingPack, and toggleEsimProfile work',
        () async {
      await controller.loadHomeData();
      final startBal = controller.state.balanceInfo.mainBalanceBdt;

      final billRes = controller.payUtilityBill(
        biller: 'DESCO Prepaid',
        accountNumber: '44901283',
        amountBdt: 80.0,
      );
      expect(billRes.isSuccess, isTrue);
      expect(
        controller.state.balanceInfo.mainBalanceBdt,
        closeTo(startBal - 80.0, 0.01),
      );

      final esimRes = controller.toggleEsimProfile();
      expect(esimRes.isSuccess, isTrue);
      expect(controller.state.esimActive, isTrue);

      final roamRes = controller.activateRoamingPack(
        country: 'UAE',
        packTitle: 'Dubai Travel 3 GB Pass',
        priceBdt: 50.0,
      );
      expect(roamRes.isSuccess, isTrue);
      expect(controller.state.roamingEnabled, isTrue);
      expect(controller.state.roamingCountry, 'UAE');
    });

    test('model toMap/fromMap roundtrips and cloud repository syncs mutations',
        () async {
      final spyRepo = _SpyCloudBackendRepository();
      final cloudHome = HomeController(
        asyncDelay: Duration.zero,
        autoLoad: false,
        repository: spyRepo,
      );
      addTearDown(cloudHome.dispose);
      await cloudHome.loadHomeData();

      final session = await spyRepo.authenticateWithPhone('01799887766');
      cloudHome.hydrateSession(session);
      expect(cloudHome.state.user.phoneNumber, '01799887766');

      final rechargeRes = cloudHome.rechargeBalance(100.0, '01799887766', 'bKash');
      expect(rechargeRes.isSuccess, isTrue);
      expect(spyRepo.syncCount, greaterThanOrEqualTo(1));
      expect(spyRepo.recordedTransactions, hasLength(1));
      expect(spyRepo.recordedNotifications, hasLength(1));

      final userRoundtrip = User.fromMap(cloudHome.state.user.toMap());
      expect(userRoundtrip.phoneNumber, '01799887766');
      expect(userRoundtrip.gpPoints, cloudHome.state.user.gpPoints);

      final balRoundtrip = BalanceInfo.fromMap(cloudHome.state.balanceInfo.toMap());
      expect(balRoundtrip.mainBalanceBdt, cloudHome.state.balanceInfo.mainBalanceBdt);

      final txRoundtrip = TransactionItem.fromMap(
        spyRepo.recordedTransactions.first.toMap(),
      );
      expect(txRoundtrip.type, TransactionType.recharge);
      expect(txRoundtrip.recipientNumber, '01799887766');
    });
  });
}

class _SpyCloudBackendRepository extends InMemoryBackendRepository {
  int syncCount = 0;
  final List<TransactionItem> recordedTransactions = [];
  final List<NotificationItem> recordedNotifications = [];

  @override
  bool get isCloudEnabled => true;

  @override
  Future<void> syncUserState({
    required User user,
    required BalanceInfo balanceInfo,
    required List<String> fnfNumbers,
    required bool dailySpinClaimed,
    required bool esimActive,
    required bool roamingEnabled,
    required String roamingCountry,
    required List<String> vasActiveIds,
    required List<String> lifestyleSubscribedIds,
  }) async {
    syncCount++;
    await super.syncUserState(
      user: user,
      balanceInfo: balanceInfo,
      fnfNumbers: fnfNumbers,
      dailySpinClaimed: dailySpinClaimed,
      esimActive: esimActive,
      roamingEnabled: roamingEnabled,
      roamingCountry: roamingCountry,
      vasActiveIds: vasActiveIds,
      lifestyleSubscribedIds: lifestyleSubscribedIds,
    );
  }

  @override
  Future<void> recordTransaction(TransactionItem transaction) async {
    recordedTransactions.add(transaction);
  }

  @override
  Future<void> recordNotification(NotificationItem notification) async {
    recordedNotifications.add(notification);
  }
}
