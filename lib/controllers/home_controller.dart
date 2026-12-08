import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/mygp_backend_repository.dart';
import '../services/profile_photo_picker_service.dart';
import 'action_result.dart';

class HomeState {
  const HomeState({
    this.isLoading = false,
    this.user = const User(
      phoneNumber: '01700000000',
      name: 'Arafat Hossain',
      userType: 'Prepaid',
      starStatus: 'Platinum Star',
      gpPoints: 2450,
    ),
    this.balanceInfo = const BalanceInfo(
      mainBalanceBdt: 184.50,
      mainBalanceExpiry: 'Valid till 28 Nov 2025',
      internetVolumeMb: 4608.0,
      internetVolumeFormatted: '4.5 GB / 10 GB',
      internetExpiry: '7 Days left',
      minutesRemaining: 180,
      minutesExpiry: '10 Days left',
      smsRemaining: 450,
      smsExpiry: '30 Days left',
      emergencyBalanceBdt: 20.0,
      totalInternetMb: 10240.0,
      totalMinutes: 300,
      totalSms: 500,
    ),
    this.quickActions = const [],
    this.featuredPacks = const [],
    this.allPacks = const [],
    this.specialOffers = const [],
    this.transactions = const [],
    this.notifications = const [],
    this.vasServices = const [],
    this.rewardOffers = const [],
    this.lifestyleItems = const [],
    this.fnfNumbers = const ['01711223344', '01755667788'],
    this.selectedTab = 0,
    this.selectedOfferCategory,
    this.dailySpinClaimed = false,
    this.esimActive = false,
    this.roamingEnabled = false,
    this.roamingCountry = 'Saudi Arabia',
    this.errorMessage,
  });

  final bool isLoading;
  final User user;
  final BalanceInfo balanceInfo;
  final List<QuickAction> quickActions;
  final List<PackItem> featuredPacks;
  final List<PackItem> allPacks;
  final List<OfferItem> specialOffers;
  final List<TransactionItem> transactions;
  final List<NotificationItem> notifications;
  final List<VasService> vasServices;
  final List<RewardOffer> rewardOffers;
  final List<LifestyleItem> lifestyleItems;
  final List<String> fnfNumbers;
  final int selectedTab;
  final PackCategory? selectedOfferCategory;
  final bool dailySpinClaimed;
  final bool esimActive;
  final bool roamingEnabled;
  final String roamingCountry;
  final String? errorMessage;

  HomeState copyWith({
    bool? isLoading,
    User? user,
    BalanceInfo? balanceInfo,
    List<QuickAction>? quickActions,
    List<PackItem>? featuredPacks,
    List<PackItem>? allPacks,
    List<OfferItem>? specialOffers,
    List<TransactionItem>? transactions,
    List<NotificationItem>? notifications,
    List<VasService>? vasServices,
    List<RewardOffer>? rewardOffers,
    List<LifestyleItem>? lifestyleItems,
    List<String>? fnfNumbers,
    int? selectedTab,
    PackCategory? selectedOfferCategory,
    bool clearOfferCategory = false,
    bool? dailySpinClaimed,
    bool? esimActive,
    bool? roamingEnabled,
    String? roamingCountry,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      balanceInfo: balanceInfo ?? this.balanceInfo,
      quickActions: quickActions ?? this.quickActions,
      featuredPacks: featuredPacks ?? this.featuredPacks,
      allPacks: allPacks ?? this.allPacks,
      specialOffers: specialOffers ?? this.specialOffers,
      transactions: transactions ?? this.transactions,
      notifications: notifications ?? this.notifications,
      vasServices: vasServices ?? this.vasServices,
      rewardOffers: rewardOffers ?? this.rewardOffers,
      lifestyleItems: lifestyleItems ?? this.lifestyleItems,
      fnfNumbers: fnfNumbers ?? this.fnfNumbers,
      selectedTab: selectedTab ?? this.selectedTab,
      selectedOfferCategory: clearOfferCategory
          ? null
          : (selectedOfferCategory ?? this.selectedOfferCategory),
      dailySpinClaimed: dailySpinClaimed ?? this.dailySpinClaimed,
      esimActive: esimActive ?? this.esimActive,
      roamingEnabled: roamingEnabled ?? this.roamingEnabled,
      roamingCountry: roamingCountry ?? this.roamingCountry,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HomeController extends ChangeNotifier {
  HomeController({
    this.asyncDelay = const Duration(milliseconds: 500),
    bool autoLoad = true,
    MyGpBackendRepository? repository,
  }) : _repository = repository ?? InMemoryBackendRepository() {
    if (autoLoad) {
      loadHomeData();
    }
  }

  final Duration asyncDelay;
  final MyGpBackendRepository _repository;
  HomeState _state = const HomeState();
  StreamSubscription<List<RealtimeGiftEvent>>? _giftSub;
  final Set<String> _processedGiftIds = <String>{};

  HomeState get state => _state;

  @override
  void dispose() {
    _giftSub?.cancel();
    super.dispose();
  }

  void hydrateSession(BackendSessionData session) {
    final activeVasIds = session.vasActiveIds.toSet();
    final subscribedLifestyleIds = session.lifestyleSubscribedIds.toSet();
    _state = _state.copyWith(
      user: session.user,
      balanceInfo: session.balanceInfo,
      fnfNumbers: session.fnfNumbers,
      dailySpinClaimed: session.dailySpinClaimed,
      esimActive: session.esimActive,
      roamingEnabled: session.roamingEnabled,
      roamingCountry: session.roamingCountry,
      transactions: session.transactions.isNotEmpty
          ? session.transactions
          : _state.transactions,
      notifications: session.notifications.isNotEmpty
          ? session.notifications
          : _state.notifications,
      vasServices: _state.vasServices
          .map(
            (vas) => vas.copyWith(isActive: activeVasIds.contains(vas.id)),
          )
          .toList(),
      lifestyleItems: _state.lifestyleItems
          .map(
            (item) => item.copyWith(
              isSubscribed: subscribedLifestyleIds.contains(item.id),
            ),
          )
          .toList(),
    );
    notifyListeners();
    _startGiftListener(session.user.phoneNumber);
    if (session.user.avatarPhotoBase64.isEmpty &&
        session.user.avatarStyle == 'photo') {
      unawaited(_restoreLocalProfilePhoto(session.user.phoneNumber));
    }
  }

  Future<void> _restoreLocalProfilePhoto(String phoneNumber) async {
    final bytes = await const ProfilePhotoPickerService()
        .loadLocalProfilePhoto(phoneNumber);
    if (bytes == null || bytes.isEmpty) return;
    if (_state.user.phoneNumber != phoneNumber) return;
    _state = _state.copyWith(
      user: _state.user.copyWith(
        avatarStyle: 'photo',
        avatarPhotoBase64: base64Encode(bytes),
      ),
    );
    notifyListeners();
  }

  void _startGiftListener(String phoneNumber) {
    _giftSub?.cancel();
    _giftSub = _repository.watchIncomingGifts(phoneNumber).listen(
      _handleIncomingGifts,
      onError: (e) {
        debugPrint('[MYGP Firebase] Gift stream skipped: $e');
      },
    );
  }

  void _handleIncomingGifts(List<RealtimeGiftEvent> gifts) {
    for (final gift in gifts) {
      if (gift.id.isEmpty || _processedGiftIds.contains(gift.id)) continue;
      _processedGiftIds.add(gift.id);

      final updatedBalance = gift.giftType == 'balance'
          ? _state.balanceInfo.copyWith(
              mainBalanceBdt: _state.balanceInfo.mainBalanceBdt + gift.amountBdt,
            )
          : _state.balanceInfo.copyWith(
              internetVolumeMb: _state.balanceInfo.internetVolumeMb + gift.dataMb,
              totalInternetMb: math.max(
                _state.balanceInfo.totalInternetMb,
                _state.balanceInfo.internetVolumeMb + gift.dataMb,
              ),
              minutesRemaining:
                  _state.balanceInfo.minutesRemaining + gift.minutes,
              totalMinutes: math.max(
                _state.balanceInfo.totalMinutes,
                _state.balanceInfo.minutesRemaining + gift.minutes,
              ),
              smsRemaining: _state.balanceInfo.smsRemaining + gift.sms,
              totalSms: math.max(
                _state.balanceInfo.totalSms,
                _state.balanceInfo.smsRemaining + gift.sms,
              ),
            );

      final newNotif = NotificationItem(
        id: 'n_gift_${gift.id}',
        title: 'Gift Received: ${gift.title}',
        message:
            'From ${gift.senderName} (${gift.senderPhone}): "${gift.note}"',
        timeText: 'Just now',
        category: 'Gift',
        isRead: false,
      );

      final newTx = TransactionItem(
        id: 'tx_gift_${gift.id}',
        title: 'Gift Received: ${gift.title}',
        subtitle: 'From ${gift.senderPhone} - "${gift.note}"',
        amountBdt: gift.amountBdt,
        dateText: 'Just now',
        type: gift.giftType == 'balance'
            ? TransactionType.balanceTransfer
            : TransactionType.giftSent,
        status: 'Received',
        recipientNumber: gift.senderPhone,
      );

      _state = _state.copyWith(
        balanceInfo: updatedBalance,
        notifications: [newNotif, ..._state.notifications],
        transactions: [newTx, ..._state.transactions],
      );
      _persistState(transaction: newTx, notification: newNotif);
      unawaited(_repository.markGiftClaimed(gift.id));
      notifyListeners();
    }
  }

  void _persistState({
    TransactionItem? transaction,
    NotificationItem? notification,
  }) {
    if (!_repository.isCloudEnabled) return;
    final vasIds = _state.vasServices
        .where((vas) => vas.isActive)
        .map((vas) => vas.id)
        .toList();
    final lifestyleIds = _state.lifestyleItems
        .where((item) => item.isSubscribed)
        .map((item) => item.id)
        .toList();

    unawaited(
      _repository.syncUserState(
        user: _state.user,
        balanceInfo: _state.balanceInfo,
        fnfNumbers: _state.fnfNumbers,
        dailySpinClaimed: _state.dailySpinClaimed,
        esimActive: _state.esimActive,
        roamingEnabled: _state.roamingEnabled,
        roamingCountry: _state.roamingCountry,
        vasActiveIds: vasIds,
        lifestyleSubscribedIds: lifestyleIds,
      ),
    );
    if (transaction != null) {
      unawaited(_repository.recordTransaction(transaction));
    }
    if (notification != null) {
      unawaited(_repository.recordNotification(notification));
    }
  }

  Future<void> loadHomeData() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    if (asyncDelay > Duration.zero) {
      await Future<void>.delayed(asyncDelay);
    }

    const actions = [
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
      QuickAction(
        id: 'minute',
        title: 'Voice Packs',
        iconName: 'Call',
      ),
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
      QuickAction(
        id: 'history',
        title: 'History',
        iconName: 'History',
      ),
      QuickAction(
        id: 'services',
        title: 'VAS',
        iconName: 'GridOn',
      ),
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

    const packs = [
      PackItem(
        id: 'p1',
        title: '15 GB Regular Pack',
        volumeText: '15 GB',
        validityText: '7 Days',
        priceBdt: 199.0,
        originalPriceBdt: 249.0,
        category: PackCategory.internet,
        tagText: 'Best Value',
        gpPointsEarned: 50,
      ),
      PackItem(
        id: 'p2',
        title: '30 GB Mega Pack',
        volumeText: '30 GB',
        validityText: '30 Days',
        priceBdt: 499.0,
        originalPriceBdt: 599.0,
        category: PackCategory.internet,
        tagText: 'Popular',
        gpPointsEarned: 120,
      ),
      PackItem(
        id: 'p3',
        title: '300 Mins Voice Pack',
        volumeText: '300 Mins',
        validityText: '30 Days',
        priceBdt: 197.0,
        category: PackCategory.minute,
        tagText: 'Hot Deal',
        gpPointsEarned: 40,
      ),
      PackItem(
        id: 'p4',
        title: 'Combo Super Bundle',
        volumeText: '10 GB + 200 Mins',
        validityText: '15 Days',
        priceBdt: 349.0,
        category: PackCategory.bundle,
        tagText: 'Recommended',
        gpPointsEarned: 80,
      ),
    ];

    final extendedPacks = [
      ...packs,
      const PackItem(
        id: 'p5',
        title: '5 GB Social & Browsing',
        volumeText: '5 GB',
        validityText: '7 Days',
        priceBdt: 98.0,
        originalPriceBdt: 119.0,
        category: PackCategory.internet,
        tagText: 'Weekly',
        gpPointsEarned: 25,
      ),
      const PackItem(
        id: 'p6',
        title: '100 Mins Quick Talk',
        volumeText: '100 Mins',
        validityText: '7 Days',
        priceBdt: 67.0,
        category: PackCategory.minute,
        tagText: 'Value',
        gpPointsEarned: 15,
      ),
      const PackItem(
        id: 'p7',
        title: 'Friday Super Saver',
        volumeText: '8 GB + 100 Mins',
        validityText: '7 Days',
        priceBdt: 229.0,
        originalPriceBdt: 279.0,
        category: PackCategory.specialOffer,
        tagText: 'My Offer',
        gpPointsEarned: 65,
      ),
      const PackItem(
        id: 'p8',
        title: '1.5 GB Night Stream',
        volumeText: '1.5 GB',
        validityText: '3 Days',
        priceBdt: 39.0,
        category: PackCategory.internet,
        tagText: 'Gift Choice',
        gpPointsEarned: 10,
      ),
      const PackItem(
        id: 'p9',
        title: '50 GB Flash Deal Pack',
        volumeText: '50 GB',
        validityText: '15 Days',
        priceBdt: 299.0,
        originalPriceBdt: 499.0,
        category: PackCategory.specialOffer,
        tagText: 'Flash 40% Off',
        gpPointsEarned: 100,
      ),
    ];

    const offers = [
      OfferItem(
        id: 'o1',
        title: '50% Bonus Data on Recharge',
        description:
            'Recharge 100 BDT or more and get 50% extra internet volume',
        discountTag: '50% Extra',
        packId: 'p1',
      ),
      OfferItem(
        id: 'o2',
        title: 'Friday Special Unlimited Bundle',
        description: 'Unlimited minutes and 5 GB internet valid for 3 days',
        discountTag: 'Special',
        packId: 'p4',
      ),
      OfferItem(
        id: 'o3',
        title: 'Platinum Star Cashback Offer',
        description: 'Get 15% cashback on 30 GB Mega Pack via myGP',
        discountTag: '15% Back',
        packId: 'p2',
      ),
      OfferItem(
        id: 'o4',
        title: 'Weekend 2x Gift Points',
        description: 'Send any gift pack to friends and earn double GP Points',
        discountTag: '2x Points',
        packId: 'p5',
      ),
      OfferItem(
        id: 'o5',
        title: '40% Off Flash 50 GB Pack',
        description:
            'Limited time offer: 50 GB valid for 15 days at Tk 299',
        discountTag: 'Flash Deal',
        packId: 'p9',
      ),
    ];

    const demoTransactions = [
      TransactionItem(
        id: 'tx1',
        title: 'bKash Recharge',
        subtitle: 'Self Recharge - 01700000000',
        amountBdt: 200.0,
        dateText: 'Today, 10:15 AM',
        type: TransactionType.recharge,
        status: 'Success',
      ),
      TransactionItem(
        id: 'tx2',
        title: 'Gift Sent: 5 GB Social',
        subtitle: 'Sent to 01711223344',
        amountBdt: 98.0,
        dateText: 'Yesterday, 06:40 PM',
        type: TransactionType.giftSent,
        status: 'Delivered',
        recipientNumber: '01711223344',
      ),
      TransactionItem(
        id: 'tx3',
        title: '15 GB Regular Pack',
        subtitle: '7 Days Validity - Main Balance',
        amountBdt: 199.0,
        dateText: '18 Nov, 02:10 PM',
        type: TransactionType.packPurchase,
        status: 'Active',
      ),
      TransactionItem(
        id: 'tx4',
        title: 'Flexiplan Custom Bundle',
        subtitle: '3 GB + 100 Mins + 50 SMS (7 Days)',
        amountBdt: 148.0,
        dateText: '14 Nov, 09:05 AM',
        type: TransactionType.flexiplan,
        status: 'Completed',
      ),
      TransactionItem(
        id: 'tx5',
        title: 'Balance Share',
        subtitle: 'Transferred to 01755667788',
        amountBdt: 50.0,
        dateText: '10 Nov, 04:22 PM',
        type: TransactionType.balanceTransfer,
        status: 'Success',
        recipientNumber: '01755667788',
      ),
    ];

    const demoNotifications = [
      NotificationItem(
        id: 'n1',
        title: 'Gift Pack Available',
        message:
            'Surprise your friends and family with instant Data or Voice gift packs.',
        timeText: '10m ago',
        category: 'Offer',
        isRead: false,
      ),
      NotificationItem(
        id: 'n2',
        title: 'Platinum Star Reward',
        message:
            'You have 2,450 GP Points ready to redeem for free GB and partner deals.',
        timeText: '2h ago',
        category: 'Rewards',
        isRead: false,
      ),
      NotificationItem(
        id: 'n3',
        title: 'Recharge Successful',
        message: 'Tk 200.00 added to your prepaid balance via bKash.',
        timeText: '1d ago',
        category: 'Account',
        isRead: true,
      ),
    ];

    const demoVas = [
      VasService(
        id: 'vas1',
        title: 'Welcome Tune',
        description:
            'Play music for your callers while they wait for you to answer.',
        priceText: 'Tk 35 / month',
        category: 'Caller Tune',
        isActive: true,
      ),
      VasService(
        id: 'vas2',
        title: 'Missed Call Alert',
        description: 'Get instant SMS alerts for calls missed when unreachable.',
        priceText: 'Tk 15 / month',
        category: 'Utility',
        isActive: true,
      ),
      VasService(
        id: 'vas3',
        title: 'Cricket Live SMS Alert',
        description: 'Ball-by-ball score updates for international matches.',
        priceText: 'Tk 10 / week',
        category: 'Sports',
        isActive: false,
      ),
      VasService(
        id: 'vas4',
        title: 'Breaking News Digest',
        description: 'Daily top national and business headlines via SMS.',
        priceText: 'Tk 20 / month',
        category: 'News',
        isActive: false,
      ),
    ];

    const demoRewards = [
      RewardOffer(
        id: 'r1',
        title: '1 GB Bonus Internet',
        description: 'Valid for 3 days on all 4G/5G networks.',
        pointsCost: 450,
        benefitText: '+1 GB Data',
        category: 'Internet',
        bonusDataMb: 1024.0,
      ),
      RewardOffer(
        id: 'r2',
        title: '50 Any-Net Minutes',
        description: 'Talk to any local operator for 7 days.',
        pointsCost: 600,
        benefitText: '+50 Mins',
        category: 'Voice',
        bonusMinutes: 50,
      ),
      RewardOffer(
        id: 'r3',
        title: 'Bioscope 7-Day Pass',
        description: 'Ad-free live TV, dramas, and movies on Bioscope.',
        pointsCost: 800,
        benefitText: '7 Days VIP',
        category: 'Entertainment',
      ),
      RewardOffer(
        id: 'r4',
        title: 'Coffee & Cafe Tk 150 Voucher',
        description: 'Gold & Platinum Star partner discount at select cafes.',
        pointsCost: 1200,
        benefitText: 'Tk 150 Off',
        category: 'Partner',
      ),
      RewardOffer(
        id: 'r5',
        title: '5G Turbo Boost Pass',
        description: 'Unlock 2 GB high-priority 5G NR speed for 48 hours.',
        pointsCost: 350,
        benefitText: '+2 GB 5G',
        category: '5G Speed',
        bonusDataMb: 2048.0,
      ),
      RewardOffer(
        id: 'r6',
        title: 'Global Roaming Tk 250 Credit',
        description: 'Signature & Diamond travel discount on any roaming pack.',
        pointsCost: 1800,
        benefitText: 'Tk 250 Travel',
        category: 'Roaming',
      ),
    ];

    const demoLifestyle = [
      LifestyleItem(
        id: 'l1',
        title: 'Bioscope Live TV',
        subtitle: 'Watch 80+ live TV channels, dramas and movies on the go.',
        category: 'Streaming',
        badgeText: 'Popular',
        priceText: 'Tk 25 / week',
        isSubscribed: true,
      ),
      LifestyleItem(
        id: 'l2',
        title: 'Chorki Originals',
        subtitle: 'Stream exclusive Bangla series and cinema packs.',
        category: 'Streaming',
        badgeText: 'New',
        priceText: 'Tk 49 / month',
        isSubscribed: false,
      ),
      LifestyleItem(
        id: 'l3',
        title: 'GPAY Utility Bills',
        subtitle: 'Pay electricity, gas, water and internet bills instantly.',
        category: 'Payments',
        badgeText: '0 Fee',
        priceText: 'Instant',
        isSubscribed: false,
      ),
      LifestyleItem(
        id: 'l4',
        title: 'CricLive Match Hub',
        subtitle: 'Live match scorecard, highlights and fantasy trivia.',
        category: 'Sports',
        badgeText: 'Live',
        priceText: 'Free',
        isSubscribed: true,
      ),
      LifestyleItem(
        id: 'l5',
        title: 'GP Tonic Health',
        subtitle: '24/7 video doctor consultation and pharmacy discounts.',
        category: 'Health',
        badgeText: 'Care',
        priceText: 'Tk 30 / month',
        isSubscribed: false,
      ),
      LifestyleItem(
        id: 'l6',
        title: 'Islamic Life',
        subtitle: 'Prayer times, Qibla compass and daily verses.',
        category: 'Community',
        priceText: 'Free',
        isSubscribed: false,
      ),
    ];

    _state = _state.copyWith(
      isLoading: false,
      quickActions: actions,
      featuredPacks: packs,
      allPacks: extendedPacks,
      specialOffers: offers,
      transactions: _state.transactions.isNotEmpty
          ? _state.transactions
          : demoTransactions,
      notifications: _state.notifications.isNotEmpty
          ? _state.notifications
          : demoNotifications,
      vasServices: demoVas,
      rewardOffers: demoRewards,
      lifestyleItems: demoLifestyle,
    );
    notifyListeners();

    if (_repository.isCloudEnabled) {
      final catalog = await _repository.fetchCatalog();
      if (catalog != null) {
        final hasUpdates = catalog.packs.isNotEmpty ||
            catalog.offers.isNotEmpty ||
            catalog.rewards.isNotEmpty ||
            catalog.vasServices.isNotEmpty ||
            catalog.lifestyleItems.isNotEmpty;
        if (hasUpdates) {
          _state = _state.copyWith(
            allPacks: catalog.packs.isNotEmpty
                ? catalog.packs
                : _state.allPacks,
            featuredPacks: catalog.packs.isNotEmpty
                ? catalog.packs.take(4).toList()
                : _state.featuredPacks,
            specialOffers: catalog.offers.isNotEmpty
                ? catalog.offers
                : _state.specialOffers,
            rewardOffers: catalog.rewards.isNotEmpty
                ? catalog.rewards
                : _state.rewardOffers,
            vasServices: catalog.vasServices.isNotEmpty
                ? catalog.vasServices
                : _state.vasServices,
            lifestyleItems: catalog.lifestyleItems.isNotEmpty
                ? catalog.lifestyleItems
                : _state.lifestyleItems,
          );
          notifyListeners();
        }
      }
    }
  }

  void selectTab(int tabIndex) {
    _state = _state.copyWith(selectedTab: tabIndex);
    notifyListeners();
  }

  void selectOfferCategory(PackCategory? category) {
    _state = _state.copyWith(
      selectedOfferCategory: category,
      clearOfferCategory: category == null,
      selectedTab: 1,
    );
    notifyListeners();
  }

  void updateUser(User user) {
    _state = _state.copyWith(user: user);
    notifyListeners();
  }

  ActionResult updateProfileSetup({
    required String name,
    required String email,
    required String userType,
    required int avatarColorIndex,
    required bool autoPayEnabled,
    String? avatarStyle,
    int? avatarSeed,
    String? avatarPhotoBase64,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (cleanName.length < 2) {
      return ActionResult.failure(
        'Please enter your full name (at least 2 characters)',
      );
    }
    if (cleanEmail.isNotEmpty &&
        (!cleanEmail.contains('@') || !cleanEmail.contains('.'))) {
      return ActionResult.failure('Please enter a valid email address');
    }

    final completed = cleanName.isNotEmpty && cleanEmail.isNotEmpty;
    final bonusPoints =
        (completed && !_state.user.profileCompleted) ? 100 : 0;

    _state = _state.copyWith(
      user: _state.user.copyWith(
        name: cleanName,
        email: cleanEmail,
        userType: userType,
        avatarColorIndex: avatarColorIndex.clamp(0, 3),
        avatarStyle: avatarStyle ?? _state.user.avatarStyle,
        avatarSeed: avatarSeed ?? _state.user.avatarSeed,
        avatarPhotoBase64: avatarPhotoBase64 ?? _state.user.avatarPhotoBase64,
        autoPayEnabled: autoPayEnabled,
        profileCompleted: completed,
        gpPoints: _state.user.gpPoints + bonusPoints,
      ),
    );
    _persistState();
    notifyListeners();

    if (bonusPoints > 0) {
      return ActionResult.success(
        'Profile setup completed! +100 bonus GP Points added.',
      );
    }
    return ActionResult.success('Profile settings updated successfully.');
  }

  Future<void> refreshBalance() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    if (asyncDelay > Duration.zero) {
      await Future<void>.delayed(asyncDelay);
    }

    _state = _state.copyWith(
      isLoading: false,
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt + 50.0,
      ),
    );
    _persistState();
    notifyListeners();
  }

  ActionResult rechargeBalance(
    double amountBdt,
    String targetNumber,
    String method,
  ) {
    final cleanPhone = targetNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.length != 11 || !cleanPhone.startsWith('01')) {
      return ActionResult.failure(
        'Enter a valid 11-digit mobile number starting with 01',
      );
    }
    if (amountBdt < 10.0) {
      return ActionResult.failure('Minimum recharge amount is Tk 10');
    }

    final isSelf = cleanPhone == _state.user.phoneNumber;
    final earnedPoints = math.max(1, (amountBdt / 10.0).toInt());
    final nowId = DateTime.now().microsecondsSinceEpoch;

    final newBalance = isSelf
        ? _state.balanceInfo.mainBalanceBdt + amountBdt
        : _state.balanceInfo.mainBalanceBdt;

    final newTx = TransactionItem(
      id: 'tx_$nowId',
      title: '$method Recharge',
      subtitle:
          isSelf ? 'Self Recharge - $cleanPhone' : 'Recharge to $cleanPhone',
      amountBdt: amountBdt,
      dateText: 'Just now',
      type: TransactionType.recharge,
      status: 'Success',
      recipientNumber: cleanPhone,
    );

    final newNotif = NotificationItem(
      id: 'n_$nowId',
      title: 'Recharge Successful',
      message:
          'Tk ${amountBdt.toStringAsFixed(2)} recharged to $cleanPhone via $method.',
      timeText: 'Just now',
      category: 'Account',
      isRead: false,
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(mainBalanceBdt: newBalance),
      user: _state.user.copyWith(gpPoints: _state.user.gpPoints + earnedPoints),
      transactions: [newTx, ..._state.transactions],
      notifications: [newNotif, ..._state.notifications],
    );
    _persistState(transaction: newTx, notification: newNotif);
    notifyListeners();

    return ActionResult.success(
      'Tk ${amountBdt.toStringAsFixed(0)} recharged to $cleanPhone (+$earnedPoints GP Points)',
    );
  }

  ActionResult purchasePack(String packId) {
    final pack = _findPack(packId);
    if (pack == null) {
      return ActionResult.failure('Pack not found');
    }
    if (_state.balanceInfo.mainBalanceBdt < pack.priceBdt) {
      return ActionResult.failure(
        'Insufficient balance. Please recharge first.',
      );
    }

    final addedDataMb = _parseDataMb(pack.volumeText);
    final addedMinutes = _parseMinutes(pack.volumeText);
    final updatedDataMb = _state.balanceInfo.internetVolumeMb + addedDataMb;
    final updatedTotalDataMb =
        math.max(_state.balanceInfo.totalInternetMb, updatedDataMb);
    final updatedMinutes = _state.balanceInfo.minutesRemaining + addedMinutes;
    final updatedTotalMinutes =
        math.max(_state.balanceInfo.totalMinutes, updatedMinutes);

    final newTx = TransactionItem(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: pack.title,
      subtitle: '${pack.validityText} Validity - Main Balance',
      amountBdt: pack.priceBdt,
      dateText: 'Just now',
      type: TransactionType.packPurchase,
      status: 'Active',
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - pack.priceBdt,
        internetVolumeMb: updatedDataMb,
        totalInternetMb: updatedTotalDataMb,
        minutesRemaining: updatedMinutes,
        totalMinutes: updatedTotalMinutes,
      ),
      user: _state.user.copyWith(
        gpPoints: _state.user.gpPoints + pack.gpPointsEarned,
      ),
      transactions: [newTx, ..._state.transactions],
    );
    _persistState(transaction: newTx);
    notifyListeners();

    return ActionResult.success(
      '${pack.title} activated! (+${pack.gpPointsEarned} GP Points)',
    );
  }

  ActionResult sendGiftPack(
    String packId,
    String recipientNumber,
    String giftNote,
  ) {
    final cleanPhone = recipientNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.length != 11 || !cleanPhone.startsWith('01')) {
      return ActionResult.failure(
        'Enter a valid 11-digit GP number starting with 01',
      );
    }
    if (cleanPhone == _state.user.phoneNumber) {
      return ActionResult.failure('Cannot send a gift to your own number');
    }
    final pack = _findPack(packId);
    if (pack == null) {
      return ActionResult.failure('Selected gift pack not found');
    }
    if (_state.balanceInfo.mainBalanceBdt < pack.priceBdt) {
      return ActionResult.failure('Insufficient balance to send this gift');
    }

    final trimmed = giftNote.trim();
    final noteText = trimmed.isEmpty ? 'Enjoy your MyGP gift!' : trimmed;
    final nowId = DateTime.now().microsecondsSinceEpoch;

    final newTx = TransactionItem(
      id: 'tx_$nowId',
      title: 'Gift Sent: ${pack.title}',
      subtitle: 'To $cleanPhone - "$noteText"',
      amountBdt: pack.priceBdt,
      dateText: 'Just now',
      type: TransactionType.giftSent,
      status: 'Delivered',
      recipientNumber: cleanPhone,
    );

    final newNotif = NotificationItem(
      id: 'n_$nowId',
      title: 'Gift Delivered',
      message: 'Your gift (${pack.title}) was sent to $cleanPhone.',
      timeText: 'Just now',
      category: 'Gift',
      isRead: false,
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - pack.priceBdt,
      ),
      user: _state.user.copyWith(
        gpPoints: _state.user.gpPoints + pack.gpPointsEarned,
      ),
      transactions: [newTx, ..._state.transactions],
      notifications: [newNotif, ..._state.notifications],
    );
    _persistState(transaction: newTx, notification: newNotif);
    unawaited(
      _repository.sendRealtimeGift(
        RealtimeGiftEvent(
          id: 'gift_$nowId',
          senderUid: _repository.currentUid ?? 'local_${_state.user.phoneNumber}',
          senderPhone: _state.user.phoneNumber,
          senderName: _state.user.name,
          recipientPhone: cleanPhone,
          giftType: 'pack',
          title: pack.title,
          note: noteText,
          amountBdt: pack.priceBdt,
          dataMb: _parseDataMb(pack.volumeText).toInt(),
          minutes: _parseMinutes(pack.volumeText),
          sms: 0,
          claimed: false,
        ),
      ),
    );
    notifyListeners();

    return ActionResult.success(
      'Gift (${pack.title}) delivered via Firebase to $cleanPhone!',
    );
  }

  ActionResult transferBalance(String recipientNumber, double amountBdt) {
    final cleanPhone = recipientNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.length != 11 || !cleanPhone.startsWith('01')) {
      return ActionResult.failure('Enter a valid 11-digit recipient number');
    }
    if (cleanPhone == _state.user.phoneNumber) {
      return ActionResult.failure('Cannot transfer balance to your own number');
    }
    if (amountBdt < 10.0 || amountBdt > 500.0) {
      return ActionResult.failure('Transfer limit is Tk 10 to Tk 500');
    }
    if (_state.balanceInfo.mainBalanceBdt < amountBdt) {
      return ActionResult.failure('Insufficient balance for transfer');
    }

    final nowId = DateTime.now().microsecondsSinceEpoch;
    final newTx = TransactionItem(
      id: 'tx_$nowId',
      title: 'Balance Share',
      subtitle: 'Transferred to $cleanPhone',
      amountBdt: amountBdt,
      dateText: 'Just now',
      type: TransactionType.balanceTransfer,
      status: 'Success',
      recipientNumber: cleanPhone,
    );
    final newNotif = NotificationItem(
      id: 'n_$nowId',
      title: 'Balance Shared',
      message:
          'Tk ${amountBdt.toStringAsFixed(0)} sent to $cleanPhone via Firebase.',
      timeText: 'Just now',
      category: 'Gift',
      isRead: false,
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - amountBdt,
      ),
      transactions: [newTx, ..._state.transactions],
      notifications: [newNotif, ..._state.notifications],
    );
    _persistState(transaction: newTx, notification: newNotif);
    unawaited(
      _repository.sendRealtimeGift(
        RealtimeGiftEvent(
          id: 'share_$nowId',
          senderUid: _repository.currentUid ?? 'local_${_state.user.phoneNumber}',
          senderPhone: _state.user.phoneNumber,
          senderName: _state.user.name,
          recipientPhone: cleanPhone,
          giftType: 'balance',
          title: 'Tk ${amountBdt.toStringAsFixed(0)} Balance Share',
          note: 'Instant Balance Share',
          amountBdt: amountBdt,
          dataMb: 0,
          minutes: 0,
          sms: 0,
          claimed: false,
        ),
      ),
    );
    notifyListeners();

    return ActionResult.success(
      'Tk ${amountBdt.toStringAsFixed(0)} shared with $cleanPhone',
    );
  }

  ActionResult purchaseFlexiplan({
    required int dataMb,
    required int minutes,
    required int sms,
    required int validityDays,
    required double priceBdt,
    String? recipientNumber,
  }) {
    if (dataMb == 0 && minutes == 0 && sms == 0) {
      return ActionResult.failure(
        'Select at least one resource (Data, Minutes, or SMS)',
      );
    }

    String? cleanRecipient;
    if (recipientNumber != null) {
      final digits = recipientNumber.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.isNotEmpty) {
        cleanRecipient = digits;
      }
    }

    if (cleanRecipient != null &&
        (cleanRecipient.length != 11 || !cleanRecipient.startsWith('01'))) {
      return ActionResult.failure('Enter a valid 11-digit gift number');
    }
    if (_state.balanceInfo.mainBalanceBdt < priceBdt) {
      return ActionResult.failure('Insufficient balance for this Flexiplan');
    }

    final earnedPoints = math.max(5, (priceBdt / 5.0).toInt());
    final dataLabel =
        dataMb >= 1024 ? '${dataMb ~/ 1024} GB' : '$dataMb MB';
    final summary = '$dataLabel + $minutes Mins + $sms SMS ($validityDays Days)';
    final isGift = cleanRecipient != null;

    final BalanceInfo newBalanceInfo;
    if (isGift) {
      newBalanceInfo = _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - priceBdt,
      );
    } else {
      final updatedData = _state.balanceInfo.internetVolumeMb + dataMb;
      final updatedMins = _state.balanceInfo.minutesRemaining + minutes;
      final updatedSms = _state.balanceInfo.smsRemaining + sms;
      newBalanceInfo = _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - priceBdt,
        internetVolumeMb: updatedData,
        totalInternetMb:
            math.max(_state.balanceInfo.totalInternetMb, updatedData),
        minutesRemaining: updatedMins,
        totalMinutes: math.max(_state.balanceInfo.totalMinutes, updatedMins),
        smsRemaining: updatedSms,
        totalSms: math.max(_state.balanceInfo.totalSms, updatedSms),
      );
    }

    final nowId = DateTime.now().microsecondsSinceEpoch;
    final newTx = TransactionItem(
      id: 'tx_$nowId',
      title: isGift ? 'Flexiplan Gift' : 'Flexiplan Custom Bundle',
      subtitle: isGift ? 'To $cleanRecipient - $summary' : summary,
      amountBdt: priceBdt,
      dateText: 'Just now',
      type: isGift ? TransactionType.giftSent : TransactionType.flexiplan,
      status: isGift ? 'Delivered' : 'Active',
      recipientNumber: cleanRecipient,
    );
    final newNotif = isGift
        ? NotificationItem(
            id: 'n_$nowId',
            title: 'Flexiplan Gift Delivered',
            message: 'Sent $summary to $cleanRecipient via Firebase.',
            timeText: 'Just now',
            category: 'Gift',
            isRead: false,
          )
        : null;

    _state = _state.copyWith(
      balanceInfo: newBalanceInfo,
      user: _state.user.copyWith(gpPoints: _state.user.gpPoints + earnedPoints),
      transactions: [newTx, ..._state.transactions],
      notifications: newNotif != null
          ? [newNotif, ..._state.notifications]
          : _state.notifications,
    );
    _persistState(transaction: newTx, notification: newNotif);
    if (cleanRecipient != null) {
      unawaited(
        _repository.sendRealtimeGift(
          RealtimeGiftEvent(
            id: 'flexigift_$nowId',
            senderUid:
                _repository.currentUid ?? 'local_${_state.user.phoneNumber}',
            senderPhone: _state.user.phoneNumber,
            senderName: _state.user.name,
            recipientPhone: cleanRecipient,
            giftType: 'flexiplan',
            title: 'Flexiplan Gift ($dataLabel)',
            note: summary,
            amountBdt: priceBdt,
            dataMb: dataMb,
            minutes: minutes,
            sms: sms,
            claimed: false,
          ),
        ),
      );
    }
    notifyListeners();

    if (cleanRecipient != null) {
      return ActionResult.success(
        'Flexiplan gift sent to $cleanRecipient! (+$earnedPoints GP Points)',
      );
    }
    return ActionResult.success(
      'Flexiplan activated: $summary (+$earnedPoints GP Points)',
    );
  }

  ActionResult redeemGpPoints(String rewardId) {
    RewardOffer? reward;
    for (final item in _state.rewardOffers) {
      if (item.id == rewardId) {
        reward = item;
        break;
      }
    }
    if (reward == null) {
      return ActionResult.failure('Reward not found');
    }
    if (_state.user.gpPoints < reward.pointsCost) {
      return ActionResult.failure('Not enough GP Points for this reward');
    }

    final updatedData = _state.balanceInfo.internetVolumeMb + reward.bonusDataMb;
    final updatedMins = _state.balanceInfo.minutesRemaining + reward.bonusMinutes;
    final newTx = TransactionItem(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Points Redeemed: ${reward.title}',
      subtitle: '${reward.pointsCost} GP Points - ${reward.benefitText}',
      amountBdt: 0.0,
      dateText: 'Just now',
      type: TransactionType.pointsRedeem,
      status: 'Claimed',
    );

    _state = _state.copyWith(
      user: _state.user.copyWith(
        gpPoints: _state.user.gpPoints - reward.pointsCost,
      ),
      balanceInfo: _state.balanceInfo.copyWith(
        internetVolumeMb: updatedData,
        totalInternetMb:
            math.max(_state.balanceInfo.totalInternetMb, updatedData),
        minutesRemaining: updatedMins,
        totalMinutes: math.max(_state.balanceInfo.totalMinutes, updatedMins),
      ),
      transactions: [newTx, ..._state.transactions],
    );
    _persistState(transaction: newTx);
    notifyListeners();

    return ActionResult.success(
      'Redeemed ${reward.title} (${reward.benefitText})!',
    );
  }

  ActionResult claimEmergencyBalance(double amountBdt) {
    if (_state.balanceInfo.emergencyBalanceBdt >= 100.0) {
      return ActionResult.failure(
        'Emergency loan limit (Tk 100) reached. Please repay first.',
      );
    }

    final newTx = TransactionItem(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Emergency Balance Loan',
      subtitle: 'Added to main balance',
      amountBdt: amountBdt,
      dateText: 'Just now',
      type: TransactionType.emergencyLoan,
      status: 'Credited',
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt + amountBdt,
        emergencyBalanceBdt:
            _state.balanceInfo.emergencyBalanceBdt + amountBdt,
      ),
      transactions: [newTx, ..._state.transactions],
    );
    _persistState(transaction: newTx);
    notifyListeners();

    return ActionResult.success(
      'Tk ${amountBdt.toStringAsFixed(0)} Emergency Balance added!',
    );
  }

  ActionResult repayEmergencyBalance() {
    final due = _state.balanceInfo.emergencyBalanceBdt;
    if (due <= 0.0) {
      return ActionResult.failure('No emergency balance due');
    }
    if (_state.balanceInfo.mainBalanceBdt < due) {
      return ActionResult.failure(
        'Insufficient main balance to repay Tk ${due.toInt()}',
      );
    }

    final newTx = TransactionItem(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Emergency Loan Repaid',
      subtitle: 'Cleared from main balance',
      amountBdt: due,
      dateText: 'Just now',
      type: TransactionType.emergencyLoan,
      status: 'Cleared',
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - due,
        emergencyBalanceBdt: 0.0,
      ),
      transactions: [newTx, ..._state.transactions],
    );
    _persistState(transaction: newTx);
    notifyListeners();

    return ActionResult.success(
      'Emergency due Tk ${due.toStringAsFixed(0)} cleared!',
    );
  }

  void toggleVasService(String serviceId) {
    _state = _state.copyWith(
      vasServices: _state.vasServices
          .map(
            (vas) => vas.id == serviceId
                ? vas.copyWith(isActive: !vas.isActive)
                : vas,
          )
          .toList(),
    );
    _persistState();
    notifyListeners();
  }

  void toggleLifestyleSubscription(String itemId) {
    _state = _state.copyWith(
      lifestyleItems: _state.lifestyleItems
          .map(
            (item) => item.id == itemId
                ? item.copyWith(isSubscribed: !item.isSubscribed)
                : item,
          )
          .toList(),
    );
    _persistState();
    notifyListeners();
  }

  ActionResult claimDailySpinBonus() {
    if (_state.dailySpinClaimed) {
      return ActionResult.failure('Daily bonus already claimed today');
    }

    final updatedData = _state.balanceInfo.internetVolumeMb + 100.0;
    _state = _state.copyWith(
      dailySpinClaimed: true,
      balanceInfo: _state.balanceInfo.copyWith(
        internetVolumeMb: updatedData,
        totalInternetMb:
            math.max(_state.balanceInfo.totalInternetMb, updatedData),
      ),
      user: _state.user.copyWith(gpPoints: _state.user.gpPoints + 25),
    );
    _persistState();
    notifyListeners();

    return ActionResult.success(
      'You won 100 MB Bonus Data + 25 GP Points!',
    );
  }

  ActionResult payUtilityBill({
    required String biller,
    required String accountNumber,
    required double amountBdt,
  }) {
    final cleanAccount = accountNumber.trim();
    if (cleanAccount.length < 5) {
      return ActionResult.failure(
        'Enter a valid meter or account ID (at least 5 characters)',
      );
    }
    if (amountBdt < 50.0) {
      return ActionResult.failure('Minimum utility bill payment is Tk 50');
    }
    if (_state.balanceInfo.mainBalanceBdt < amountBdt) {
      return ActionResult.failure(
        'Insufficient balance to pay Tk ${amountBdt.toStringAsFixed(0)}',
      );
    }

    final earnedPoints = math.max(10, (amountBdt / 20.0).round());
    final nowId = DateTime.now().microsecondsSinceEpoch;
    final newTx = TransactionItem(
      id: 'tx_$nowId',
      title: 'GPAY Bill: $biller',
      subtitle: 'Acct $cleanAccount - Zero Fee',
      amountBdt: amountBdt,
      dateText: 'Just now',
      type: TransactionType.packPurchase,
      status: 'Paid',
    );
    final newNotif = NotificationItem(
      id: 'n_$nowId',
      title: 'Utility Bill Paid',
      message:
          'Tk ${amountBdt.toStringAsFixed(0)} paid to $biller ($cleanAccount). Earned +$earnedPoints GP Points.',
      timeText: 'Just now',
      category: 'GPAY',
      isRead: false,
    );

    _state = _state.copyWith(
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - amountBdt,
      ),
      user: _state.user.copyWith(gpPoints: _state.user.gpPoints + earnedPoints),
      transactions: [newTx, ..._state.transactions],
      notifications: [newNotif, ..._state.notifications],
    );
    _persistState(transaction: newTx, notification: newNotif);
    notifyListeners();
    return ActionResult.success(
      'Tk ${amountBdt.toStringAsFixed(0)} paid to $biller! (+$earnedPoints GP Points)',
    );
  }

  ActionResult activateRoamingPack({
    required String country,
    required String packTitle,
    required double priceBdt,
  }) {
    if (_state.balanceInfo.mainBalanceBdt < priceBdt) {
      return ActionResult.failure(
        'Insufficient balance for $country roaming pass',
      );
    }

    final earnedPoints = math.max(15, (priceBdt / 10.0).round());
    final nowId = DateTime.now().microsecondsSinceEpoch;
    final newTx = TransactionItem(
      id: 'tx_$nowId',
      title: 'Roaming: $country',
      subtitle: packTitle,
      amountBdt: priceBdt,
      dateText: 'Just now',
      type: TransactionType.packPurchase,
      status: 'Active',
    );

    _state = _state.copyWith(
      roamingEnabled: true,
      roamingCountry: country,
      balanceInfo: _state.balanceInfo.copyWith(
        mainBalanceBdt: _state.balanceInfo.mainBalanceBdt - priceBdt,
      ),
      user: _state.user.copyWith(gpPoints: _state.user.gpPoints + earnedPoints),
      transactions: [newTx, ..._state.transactions],
    );
    _persistState(transaction: newTx);
    notifyListeners();
    return ActionResult.success(
      '$packTitle activated for $country! (+$earnedPoints GP Points)',
    );
  }

  ActionResult toggleEsimProfile() {
    final nextState = !_state.esimActive;
    _state = _state.copyWith(esimActive: nextState);
    _persistState();
    notifyListeners();
    return ActionResult.success(
      nextState
          ? 'Digital eSIM profile activated and ready for dual-SIM 5G.'
          : 'Digital eSIM profile paused. Physical SIM remains active.',
    );
  }

  void markNotificationRead(String id) {
    _state = _state.copyWith(
      notifications: _state.notifications
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList(),
    );
    if (_repository.isCloudEnabled) {
      unawaited(_repository.markNotificationRead(id));
    }
    notifyListeners();
  }

  void markAllNotificationsRead() {
    final unreadIds = _state.notifications
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList();
    _state = _state.copyWith(
      notifications:
          _state.notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
    if (_repository.isCloudEnabled && unreadIds.isNotEmpty) {
      unawaited(_repository.markAllNotificationsRead(unreadIds));
    }
    notifyListeners();
  }

  ActionResult addFnfNumber(String number) {
    final clean = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length != 11 || !clean.startsWith('01')) {
      return ActionResult.failure('Enter a valid 11-digit number');
    }
    if (_state.fnfNumbers.contains(clean)) {
      return ActionResult.failure('Number already in F&F list');
    }
    if (_state.fnfNumbers.length >= 5) {
      return ActionResult.failure('Maximum 5 F&F numbers allowed');
    }

    _state = _state.copyWith(fnfNumbers: [..._state.fnfNumbers, clean]);
    _persistState();
    notifyListeners();
    return ActionResult.success('$clean added to F&F list');
  }

  void removeFnfNumber(String number) {
    _state = _state.copyWith(
      fnfNumbers: _state.fnfNumbers.where((n) => n != number).toList(),
    );
    _persistState();
    notifyListeners();
  }

  PackItem? _findPack(String packId) {
    for (final p in _state.allPacks) {
      if (p.id == packId) return p;
    }
    for (final p in _state.featuredPacks) {
      if (p.id == packId) return p;
    }
    return null;
  }

  double _parseDataMb(String volumeText) {
    final gbMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*GB',
      caseSensitive: false,
    ).firstMatch(volumeText);
    if (gbMatch != null) {
      return (double.tryParse(gbMatch.group(1) ?? '') ?? 0.0) * 1024.0;
    }
    final mbMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*MB',
      caseSensitive: false,
    ).firstMatch(volumeText);
    if (mbMatch != null) {
      return double.tryParse(mbMatch.group(1) ?? '') ?? 0.0;
    }
    return 0.0;
  }

  int _parseMinutes(String volumeText) {
    final minMatch = RegExp(
      r'(\d+)\s*Mins?',
      caseSensitive: false,
    ).firstMatch(volumeText);
    if (minMatch != null) {
      return int.tryParse(minMatch.group(1) ?? '') ?? 0;
    }
    return 0;
  }
}
