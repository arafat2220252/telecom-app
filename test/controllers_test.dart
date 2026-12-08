import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mygp/controllers/home_controller.dart';
import 'package:mygp/controllers/login_controller.dart';
import 'package:mygp/models/models.dart';
import 'package:mygp/services/ai_agent_service.dart';
import 'package:mygp/services/app_integrations_config.dart';
import 'package:mygp/services/bd_telecom_helper.dart';
import 'package:mygp/services/biometric_auth_service.dart';
import 'package:mygp/services/mygp_backend_repository.dart';
import 'package:mygp/services/otp_gateway_service.dart';
import 'package:mygp/services/profile_photo_picker_service.dart';
import 'package:mygp/services/sslcommerz_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('BD Telecom, OTP Gateway, SSLCommerz & AI Service', () {
    test('BdTelecomHelper detects all Bangladesh mobile operators', () {
      expect(
        BdTelecomHelper.detectOperator('01785776559')?.name,
        'Grameenphone',
      );
      expect(
        BdTelecomHelper.detectOperator('01311223344')?.name,
        'Grameenphone',
      );
      expect(BdTelecomHelper.detectOperator('01812345678')?.name, 'Robi');
      expect(BdTelecomHelper.detectOperator('01612345678')?.name, 'Airtel');
      expect(
        BdTelecomHelper.detectOperator('01912345678')?.name,
        'Banglalink',
      );
      expect(
        BdTelecomHelper.detectOperator('01412345678')?.name,
        'Banglalink',
      );
      expect(BdTelecomHelper.detectOperator('01512345678')?.name, 'Teletalk');

      expect(
        BdTelecomHelper.sanitizeLocalPhone('+8801812345678'),
        '01812345678',
      );
      expect(BdTelecomHelper.toE164('01812345678'), '+8801812345678');
      expect(
        BdTelecomHelper.isValidBdNumber('01812345678'),
        isTrue,
      );
      expect(BdTelecomHelper.isValidBdNumber('01112345678'), isFalse);
    });

    test('OtpGatewayService sends and verifies 6-digit OTP via BulkSMSBD & GreenWeb',
        () async {
      String capturedBulkOtp = '';
      final bulkClient = MockClient((request) async {
        expect(request.url.host, 'bulksmsbd.net');
        final msg = request.bodyFields['message'] ?? '';
        final match = RegExp(r'\b(\d{6})\b').firstMatch(msg);
        capturedBulkOtp = match?.group(1) ?? '';
        return http.Response(jsonEncode({'response_code': 202}), 200);
      });

      final gateway = MultiProviderOtpGatewayService(httpClient: bulkClient);
      final sendRes = await gateway.sendOtp(
        phoneNumber: '01812345678',
        provider: OtpProviderMode.bulkSmsBd,
        apiKey: 'demo_key',
      );
      expect(sendRes.success, isTrue);
      expect(sendRes.otpLength, 6);
      expect(capturedBulkOtp, hasLength(6));

      final badVerify = await gateway.verifyOtp(
        phoneNumber: '01812345678',
        otpCode: '000000',
        provider: OtpProviderMode.bulkSmsBd,
      );
      expect(badVerify.success, isFalse);

      final goodVerify = await gateway.verifyOtp(
        phoneNumber: '01812345678',
        otpCode: capturedBulkOtp,
        provider: OtpProviderMode.bulkSmsBd,
      );
      expect(goodVerify.success, isTrue);

      String capturedGreenOtp = '';
      final greenClient = MockClient((request) async {
        expect(request.url.host, 'api.bdbulksms.net');
        final msg = request.bodyFields['message'] ?? '';
        capturedGreenOtp = RegExp(r'\b(\d{6})\b').firstMatch(msg)?.group(1) ?? '';
        return http.Response(
          jsonEncode([
            {'status': 'SENT', 'statusmsg': 'SMS Sent'},
          ]),
          200,
        );
      });
      final greenGateway =
          MultiProviderOtpGatewayService(httpClient: greenClient);
      final greenSend = await greenGateway.sendOtp(
        phoneNumber: '01912345678',
        provider: OtpProviderMode.greenWebSms,
        apiKey: 'demo_token',
      );
      expect(greenSend.success, isTrue);
      final greenVerify = await greenGateway.verifyOtp(
        phoneNumber: '01912345678',
        otpCode: capturedGreenOtp,
        provider: OtpProviderMode.greenWebSms,
      );
      expect(greenVerify.success, isTrue);

      String capturedAlphaOtp = '';
      final alphaClient = MockClient((request) async {
        expect(request.url.host, 'api.sms.net.bd');
        expect(request.url.path, '/sendsms');
        expect(request.bodyFields['to'], '8801785776559');
        expect(request.bodyFields['api_key'], isNotEmpty);
        final msg = request.bodyFields['msg'] ?? '';
        capturedAlphaOtp = RegExp(r'\b(\d{6})\b').firstMatch(msg)?.group(1) ?? '';
        return http.Response(
          jsonEncode({
            'error': 0,
            'msg': 'Request successfully submitted',
            'data': {'request_id': 12345},
          }),
          200,
        );
      });
      final alphaGateway =
          MultiProviderOtpGatewayService(httpClient: alphaClient);
      final alphaKey = AppIntegrationsConfig.instance
          .apiKeyForProvider(OtpProviderMode.alphaSms);
      expect(alphaKey, isNotEmpty);
      final alphaSend = await alphaGateway.sendOtp(
        phoneNumber: '01785776559',
        provider: OtpProviderMode.alphaSms,
        apiKey: alphaKey,
      );
      expect(alphaSend.success, isTrue);
      expect(alphaSend.otpLength, 6);
      final alphaVerify = await alphaGateway.verifyOtp(
        phoneNumber: '01785776559',
        otpCode: capturedAlphaOtp,
        provider: OtpProviderMode.alphaSms,
      );
      expect(alphaVerify.success, isTrue);
    });

    test('SslCommerzService initiates Sandbox session and validates transaction',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('gwprocess/v4/api.php')) {
          expect(request.bodyFields['store_id'], 'testbox');
          expect(request.bodyFields['currency'], 'BDT');
          return http.Response(
            jsonEncode({
              'status': 'SUCCESS',
              'sessionkey': 'SESS_ABC123',
              'GatewayPageURL':
                  'https://sandbox.sslcommerz.com/EasyCheckOut/testbox123',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'status': 'VALID',
            'val_id': 'VAL_999',
            'tran_id': 'MYGP_100',
            'amount': '150.00',
            'card_type': 'VISA-Dutch Bangla',
          }),
          200,
        );
      });

      final ssl = SslCommerzService(httpClient: mockClient);
      final session = await ssl.initSession(
        amountBdt: 150.0,
        customerName: 'Arafat Hossain',
        customerEmail: 'arafat@mygp.com',
        customerPhone: '01785776559',
        productName: 'MYGP Recharge Tk 150',
      );
      expect(session.isSuccess, isTrue);
      expect(
        session.gatewayPageUrl,
        'https://sandbox.sslcommerz.com/EasyCheckOut/testbox123',
      );

      final validation = await ssl.validateTransaction(
        valId: 'VAL_999',
        tranId: 'MYGP_100',
      );
      expect(validation.isValid, isTrue);
      expect(validation.cardType, 'VISA-Dutch Bangla');
      expect(validation.amount, closeTo(150.0, 0.01));
    });

    test('AiAgentService parses Gemini/Groq JSON tasks and local NLP tasks',
        () async {
      final home = HomeController(asyncDelay: Duration.zero, autoLoad: false);
      addTearDown(home.dispose);
      await home.loadHomeData();

      final parsed = AiAgentService.parseStructuredAiOutput(
        rawText: '''```json
{"reply":"Recharging Tk 200 via SSLCommerz.","task":{"type":"recharge","actionLabel":"Pay Tk 200 via SSLCommerz","amountBdt":200,"phoneNumber":"01812345678","paymentMethod":"SSLCommerz (Free Sandbox)"}}
```''',
        providerUsed: 'Gemini',
        fallbackState: home.state,
        originalQuery: 'recharge 200',
      );
      expect(parsed.providerUsed, 'Gemini');
      expect(parsed.task?.type, AiTaskType.recharge);
      expect(parsed.task?.amountBdt, 200);
      expect(parsed.task?.phoneNumber, '01812345678');

      final billReply = AiAgentService.buildLocalSmartReply(
        'Pay DESCO bill 150 tk',
        home.state,
      );
      expect(billReply.task?.type, AiTaskType.payBill);
      expect(billReply.task?.biller, 'DESCO Prepaid');
      expect(billReply.task?.amountBdt, 150);

      final flexiReply = AiAgentService.buildLocalSmartReply(
        'Make flexiplan 5 GB 100 mins 7 days',
        home.state,
      );
      expect(flexiReply.task?.type, AiTaskType.createFlexiplan);
      expect(flexiReply.task?.dataMb, 5120);
      expect(flexiReply.task?.minutes, 100);
    });

    test(
        'Real-time Firebase/repository gift delivery credits recipient and creates notification',
        () async {
      final sharedRepo = InMemoryBackendRepository();

      final senderHome = HomeController(
        asyncDelay: Duration.zero,
        autoLoad: false,
        repository: sharedRepo,
      );
      final recipientHome = HomeController(
        asyncDelay: Duration.zero,
        autoLoad: false,
        repository: sharedRepo,
      );
      addTearDown(senderHome.dispose);
      addTearDown(recipientHome.dispose);

      await senderHome.loadHomeData();
      await recipientHome.loadHomeData();

      final senderSession =
          await sharedRepo.authenticateWithPhone('01712345678');
      senderHome.hydrateSession(senderSession);

      final recipientSession =
          await sharedRepo.authenticateWithPhone('01785776559');
      recipientHome.hydrateSession(recipientSession);

      final startDataMb = recipientHome.state.balanceInfo.internetVolumeMb;
      final startNotifs = recipientHome.state.notifications.length;

      final res = senderHome.sendGiftPack(
        'p5', // 5 GB Social & Browsing (98 BDT)
        '01785776559',
        'Enjoy 5GB gift!',
      );
      expect(res.isSuccess, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(
        recipientHome.state.balanceInfo.internetVolumeMb,
        closeTo(startDataMb + 5120.0, 0.01),
      );
      expect(recipientHome.state.notifications.length, startNotifs + 1);
      expect(
        recipientHome.state.notifications.first.title,
        contains('Gift Received: 5 GB Social & Browsing'),
      );
      expect(recipientHome.state.notifications.first.category, 'Gift');
      expect(recipientHome.state.notifications.first.isRead, isFalse);
    });

    test('ProfilePhotoPickerService persists and loads local device photo bytes',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      const service = ProfilePhotoPickerService();
      final sampleBytes = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);

      await service.saveLocalProfilePhoto('01785776559', sampleBytes);
      final loaded = await service.loadLocalProfilePhoto('01785776559');
      expect(loaded, isNotNull);
      expect(loaded, orderedEquals(sampleBytes));

      await service.clearLocalProfilePhoto('01785776559');
      final afterClear = await service.loadLocalProfilePhoto('01785776559');
      expect(afterClear, isNull);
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

