import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'bd_telecom_helper.dart';

class RealtimeGiftEvent {
  const RealtimeGiftEvent({
    required this.id,
    required this.senderUid,
    required this.senderPhone,
    required this.senderName,
    required this.recipientPhone,
    required this.giftType,
    required this.title,
    required this.note,
    required this.amountBdt,
    required this.dataMb,
    required this.minutes,
    required this.sms,
    required this.claimed,
  });

  final String id;
  final String senderUid;
  final String senderPhone;
  final String senderName;
  final String recipientPhone;
  final String giftType;
  final String title;
  final String note;
  final double amountBdt;
  final int dataMb;
  final int minutes;
  final int sms;
  final bool claimed;

  factory RealtimeGiftEvent.fromMap(Map<String, dynamic> map) {
    return RealtimeGiftEvent(
      id: map['id'] as String? ?? '',
      senderUid: map['senderUid'] as String? ?? '',
      senderPhone: map['senderPhone'] as String? ?? '',
      senderName: map['senderName'] as String? ?? 'MYGP Friend',
      recipientPhone: map['recipientPhone'] as String? ?? '',
      giftType: map['giftType'] as String? ?? 'pack',
      title: map['title'] as String? ?? 'Gift Pack',
      note: map['note'] as String? ?? '',
      amountBdt: (map['amountBdt'] as num?)?.toDouble() ?? 0.0,
      dataMb: (map['dataMb'] as num?)?.toInt() ?? 0,
      minutes: (map['minutes'] as num?)?.toInt() ?? 0,
      sms: (map['sms'] as num?)?.toInt() ?? 0,
      claimed: map['claimed'] as bool? ?? false,
    );
  }
}

class BackendSessionData {
  const BackendSessionData({
    required this.uid,
    required this.isNewUser,
    required this.user,
    required this.balanceInfo,
    required this.fnfNumbers,
    required this.dailySpinClaimed,
    required this.esimActive,
    required this.roamingEnabled,
    required this.roamingCountry,
    required this.vasActiveIds,
    required this.lifestyleSubscribedIds,
    required this.transactions,
    required this.notifications,
  });

  final String uid;
  final bool isNewUser;
  final User user;
  final BalanceInfo balanceInfo;
  final List<String> fnfNumbers;
  final bool dailySpinClaimed;
  final bool esimActive;
  final bool roamingEnabled;
  final String roamingCountry;
  final List<String> vasActiveIds;
  final List<String> lifestyleSubscribedIds;
  final List<TransactionItem> transactions;
  final List<NotificationItem> notifications;
}

class BackendCatalogData {
  const BackendCatalogData({
    this.packs = const [],
    this.offers = const [],
    this.rewards = const [],
    this.vasServices = const [],
    this.lifestyleItems = const [],
  });

  final List<PackItem> packs;
  final List<OfferItem> offers;
  final List<RewardOffer> rewards;
  final List<VasService> vasServices;
  final List<LifestyleItem> lifestyleItems;
}

abstract class MyGpBackendRepository {
  bool get isCloudEnabled;
  String? get currentUid;

  Future<BackendSessionData> authenticateWithPhone(String phoneNumber);
  Future<BackendSessionData> authenticateForBiometric(String preferredPhone);
  Future<BackendSessionData?> fetchCurrentSession();
  Future<BackendCatalogData?> fetchCatalog();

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
  });

  Future<void> recordTransaction(TransactionItem transaction);
  Future<void> recordNotification(NotificationItem notification);
  Future<void> markNotificationRead(String notificationId);
  Future<void> markAllNotificationsRead(List<String> notificationIds);
  Future<void> sendRealtimeGift(RealtimeGiftEvent gift);
  Stream<List<RealtimeGiftEvent>> watchIncomingGifts(String phoneNumber);
  Future<void> markGiftClaimed(String giftId);
  Future<void> signOut();
}

class InMemoryBackendRepository implements MyGpBackendRepository {
  static const Set<String> _existingDemoNumbers = {
    '01700000000',
    '01712345678',
  };

  final Map<String, BackendSessionData> _sessions = {};
  final List<RealtimeGiftEvent> _giftQueue = [];
  final StreamController<String> _giftUpdates =
      StreamController<String>.broadcast();
  String? _currentUid;

  @override
  bool get isCloudEnabled => false;

  @override
  String? get currentUid => _currentUid;

  @override
  Future<BackendSessionData> authenticateWithPhone(String phoneNumber) async {
    final existing = _sessions[phoneNumber];
    _currentUid = 'local_$phoneNumber';
    if (existing != null) {
      return existing;
    }

    final isKnownDemo = _existingDemoNumbers.contains(phoneNumber);
    final session = _buildDefaultSession(
      uid: _currentUid!,
      phoneNumber: phoneNumber,
      isNewUser: !isKnownDemo,
      isKnownDemo: isKnownDemo,
    );
    _sessions[phoneNumber] = session;
    return session;
  }

  @override
  Future<BackendSessionData> authenticateForBiometric(
    String preferredPhone,
  ) async {
    final phone = preferredPhone.length == 11 ? preferredPhone : '01712345678';
    _currentUid = 'local_$phone';
    final existing = _sessions[phone];
    if (existing != null) {
      return existing;
    }
    final session = _buildDefaultSession(
      uid: _currentUid!,
      phoneNumber: phone,
      isNewUser: false,
      isKnownDemo: true,
    );
    _sessions[phone] = session;
    return session;
  }

  @override
  Future<BackendSessionData?> fetchCurrentSession() async {
    if (_currentUid == null) return null;
    final phone = _currentUid!.replaceFirst('local_', '');
    return _sessions[phone];
  }

  @override
  Future<BackendCatalogData?> fetchCatalog() async => null;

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
    final existing = _sessions[user.phoneNumber];
    _sessions[user.phoneNumber] = BackendSessionData(
      uid: _currentUid ?? 'local_${user.phoneNumber}',
      isNewUser: false,
      user: user,
      balanceInfo: balanceInfo,
      fnfNumbers: fnfNumbers,
      dailySpinClaimed: dailySpinClaimed,
      esimActive: esimActive,
      roamingEnabled: roamingEnabled,
      roamingCountry: roamingCountry,
      vasActiveIds: vasActiveIds,
      lifestyleSubscribedIds: lifestyleSubscribedIds,
      transactions: existing?.transactions ?? const [],
      notifications: existing?.notifications ?? const [],
    );
  }

  @override
  Future<void> recordTransaction(TransactionItem transaction) async {}

  @override
  Future<void> recordNotification(NotificationItem notification) async {}

  @override
  Future<void> markNotificationRead(String notificationId) async {}

  @override
  Future<void> markAllNotificationsRead(List<String> notificationIds) async {}

  @override
  Future<void> sendRealtimeGift(RealtimeGiftEvent gift) async {
    _giftQueue.add(gift);
    _giftUpdates.add(gift.recipientPhone);
  }

  @override
  Stream<List<RealtimeGiftEvent>> watchIncomingGifts(String phoneNumber) async* {
    List<RealtimeGiftEvent> currentForPhone() => _giftQueue
        .where((g) => g.recipientPhone == phoneNumber && !g.claimed)
        .toList();

    yield currentForPhone();
    await for (final updatedPhone in _giftUpdates.stream) {
      if (updatedPhone == phoneNumber) {
        yield currentForPhone();
      }
    }
  }

  @override
  Future<void> markGiftClaimed(String giftId) async {
    for (var i = 0; i < _giftQueue.length; i++) {
      final g = _giftQueue[i];
      if (g.id == giftId) {
        _giftQueue[i] = RealtimeGiftEvent(
          id: g.id,
          senderUid: g.senderUid,
          senderPhone: g.senderPhone,
          senderName: g.senderName,
          recipientPhone: g.recipientPhone,
          giftType: g.giftType,
          title: g.title,
          note: g.note,
          amountBdt: g.amountBdt,
          dataMb: g.dataMb,
          minutes: g.minutes,
          sms: g.sms,
          claimed: true,
        );
      }
    }
  }

  @override
  Future<void> signOut() async {
    _currentUid = null;
  }
}

class FirebaseBackendRepository implements MyGpBackendRepository {
  FirebaseBackendRepository({
    fb_auth.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? fb_auth.FirebaseAuth.instance,
       _firestore =
           firestore ??
           FirebaseFirestore.instanceFor(
             app: Firebase.app(),
             databaseId: firestoreDatabaseId,
           );

  static const String firestoreDatabaseId = 'mygp-db';
  static const Set<String> _existingDemoNumbers = {
    '01700000000',
    '01712345678',
  };

  final fb_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  bool get isCloudEnabled => true;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _transactionsRef(String uid) =>
      _userDoc(uid).collection('transactions');

  CollectionReference<Map<String, dynamic>> _notificationsRef(String uid) =>
      _userDoc(uid).collection('notifications');

  String _syntheticEmailForPhone(String phoneNumber) =>
      'u$phoneNumber@mygp.arafat.app';

  String _syntheticPasswordForPhone(String phoneNumber) =>
      'MyGP#2026!$phoneNumber';

  Future<fb_auth.User> _ensureFirebaseAuthUser(String phoneNumber) async {
    final email = _syntheticEmailForPhone(phoneNumber);
    final password = _syntheticPasswordForPhone(phoneNumber);
    final e164 = BdTelecomHelper.toE164(phoneNumber);

    final current = _auth.currentUser;
    if (current != null &&
        (current.email == email || current.phoneNumber == e164)) {
      return current;
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        debugPrint('[MYGP Firebase] Signed in existing Auth user ${cred.user!.uid}');
        return cred.user!;
      }
    } on fb_auth.FirebaseAuthException catch (e) {
      debugPrint('[MYGP Firebase] Email signIn code=${e.code}, creating/fallback');
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        try {
          final created = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          if (created.user != null) {
            debugPrint('[MYGP Firebase] Created new Auth user ${created.user!.uid}');
            return created.user!;
          }
        } on fb_auth.FirebaseAuthException catch (createErr) {
          debugPrint('[MYGP Firebase] Create user fallback code=${createErr.code}');
        }
      }
    }

    final anon = await _auth.signInAnonymously();
    debugPrint('[MYGP Firebase] Signed in anonymously ${anon.user?.uid}');
    return anon.user!;
  }

  @override
  Future<BackendSessionData> authenticateWithPhone(String phoneNumber) async {
    final authUser = await _ensureFirebaseAuthUser(phoneNumber);
    return _loadOrSeedUserSession(
      uid: authUser.uid,
      phoneNumber: phoneNumber,
    );
  }

  @override
  Future<BackendSessionData> authenticateForBiometric(
    String preferredPhone,
  ) async {
    final current = _auth.currentUser;
    final hasExplicitPhone = preferredPhone.length == 11;
    if (current != null && !hasExplicitPhone) {
      final existingSnap = await _userDoc(current.uid).get();
      if (existingSnap.exists && existingSnap.data() != null) {
        final storedPhone =
            existingSnap.data()!['phoneNumber'] as String? ?? '01712345678';
        return _hydrateSessionFromSnapshot(
          uid: current.uid,
          data: existingSnap.data()!,
          fallbackPhone: storedPhone,
        );
      }
    }

    final phone = hasExplicitPhone ? preferredPhone : '01712345678';
    return authenticateWithPhone(phone);
  }

  @override
  Future<BackendSessionData?> fetchCurrentSession() async {
    final uid = currentUid;
    if (uid == null) return null;
    final snap = await _userDoc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    final data = snap.data()!;
    final phone = data['phoneNumber'] as String? ?? '01700000000';
    return _hydrateSessionFromSnapshot(
      uid: uid,
      data: data,
      fallbackPhone: phone,
    );
  }

  @override
  Future<BackendCatalogData?> fetchCatalog() async {
    try {
      final results = await Future.wait([
        _firestore.collection('packs').get(),
        _firestore.collection('offers').get(),
        _firestore.collection('rewards').get(),
        _firestore.collection('vas_services').get(),
        _firestore.collection('lifestyle_items').get(),
      ]);

      final packs = results[0].docs
          .map((doc) => PackItem.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      final offers = results[1].docs
          .map((doc) => OfferItem.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      final rewards = results[2].docs
          .map((doc) => RewardOffer.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      final vasServices = results[3].docs
          .map((doc) => VasService.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      final lifestyleItems = results[4].docs
          .map((doc) => LifestyleItem.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      return BackendCatalogData(
        packs: packs,
        offers: offers,
        rewards: rewards,
        vasServices: vasServices,
        lifestyleItems: lifestyleItems,
      );
    } catch (e) {
      debugPrint('[MYGP Firebase] Catalog fetch skipped/fallback: $e');
      return null;
    }
  }

  Future<BackendSessionData> _loadOrSeedUserSession({
    required String uid,
    required String phoneNumber,
  }) async {
    final docRef = _userDoc(uid);
    final snapshot = await docRef.get();
    if (snapshot.exists && snapshot.data() != null) {
      debugPrint('[MYGP Firebase] Loaded user doc users/$uid from mygp-db');
      return _hydrateSessionFromSnapshot(
        uid: uid,
        data: snapshot.data()!,
        fallbackPhone: phoneNumber,
      );
    }

    final isKnownDemo = _existingDemoNumbers.contains(phoneNumber);
    final starter = _buildDefaultSession(
      uid: uid,
      phoneNumber: phoneNumber,
      isNewUser: !isKnownDemo,
      isKnownDemo: isKnownDemo,
    );

    final batch = _firestore.batch();
    batch.set(
      docRef,
      _buildUserPayload(
        uid: uid,
        user: starter.user,
        balanceInfo: starter.balanceInfo,
        fnfNumbers: starter.fnfNumbers,
        dailySpinClaimed: starter.dailySpinClaimed,
        esimActive: starter.esimActive,
        roamingEnabled: starter.roamingEnabled,
        roamingCountry: starter.roamingCountry,
        vasActiveIds: starter.vasActiveIds,
        lifestyleSubscribedIds: starter.lifestyleSubscribedIds,
        includeCreatedAt: true,
      ),
    );

    for (final tx in starter.transactions) {
      batch.set(_transactionsRef(uid).doc(tx.id), {
        'uid': uid,
        ...tx.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    for (final notif in starter.notifications) {
      batch.set(_notificationsRef(uid).doc(notif.id), {
        'uid': uid,
        ...notif.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    debugPrint('[MYGP Firebase] Seeded user doc & ledgers at users/$uid');
    return starter;
  }

  Future<BackendSessionData> _hydrateSessionFromSnapshot({
    required String uid,
    required Map<String, dynamic> data,
    required String fallbackPhone,
  }) async {
    final userMap = Map<String, dynamic>.from(data);
    userMap['phoneNumber'] = userMap['phoneNumber'] ?? fallbackPhone;
    final user = User.fromMap(userMap);

    final balanceRaw = data['balance'];
    final balanceInfo = balanceRaw is Map
        ? BalanceInfo.fromMap(Map<String, dynamic>.from(balanceRaw))
        : _defaultBalance();

    final fnfRaw = data['fnfNumbers'];
    final fnfNumbers = fnfRaw is List
        ? fnfRaw.whereType<String>().toList()
        : const <String>['01711223344', '01755667788'];

    final vasRaw = data['vasActiveIds'];
    final vasActiveIds = vasRaw is List
        ? vasRaw.whereType<String>().toList()
        : const <String>['vas1', 'vas2'];

    final lifestyleRaw = data['lifestyleSubscribedIds'];
    final lifestyleSubscribedIds = lifestyleRaw is List
        ? lifestyleRaw.whereType<String>().toList()
        : const <String>['l1', 'l4'];

    final txSnap = await _transactionsRef(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    final transactions = txSnap.docs
        .map((doc) => TransactionItem.fromMap({...doc.data(), 'id': doc.id}))
        .toList();

    final notifSnap = await _notificationsRef(uid)
        .orderBy('createdAt', descending: true)
        .limit(30)
        .get();
    final notifications = notifSnap.docs
        .map((doc) => NotificationItem.fromMap({...doc.data(), 'id': doc.id}))
        .toList();

    return BackendSessionData(
      uid: uid,
      isNewUser: false,
      user: user,
      balanceInfo: balanceInfo,
      fnfNumbers: fnfNumbers,
      dailySpinClaimed: data['dailySpinClaimed'] as bool? ?? false,
      esimActive: data['esimActive'] as bool? ?? false,
      roamingEnabled: data['roamingEnabled'] as bool? ?? false,
      roamingCountry: data['roamingCountry'] as String? ?? 'Saudi Arabia',
      vasActiveIds: vasActiveIds,
      lifestyleSubscribedIds: lifestyleSubscribedIds,
      transactions: transactions,
      notifications: notifications,
    );
  }

  Map<String, dynamic> _buildUserPayload({
    required String uid,
    required User user,
    required BalanceInfo balanceInfo,
    required List<String> fnfNumbers,
    required bool dailySpinClaimed,
    required bool esimActive,
    required bool roamingEnabled,
    required String roamingCountry,
    required List<String> vasActiveIds,
    required List<String> lifestyleSubscribedIds,
    required bool includeCreatedAt,
  }) {
    final safePhoto = user.avatarPhotoBase64.length <= 350000
        ? user.avatarPhotoBase64
        : '';
    final sanitizedUser = user.copyWith(avatarPhotoBase64: safePhoto);

    return {
      if (includeCreatedAt) 'uid': uid,
      if (includeCreatedAt) 'phoneNumber': sanitizedUser.phoneNumber,
      'name': sanitizedUser.name,
      'email': sanitizedUser.email,
      'userType': sanitizedUser.userType,
      'starStatus': sanitizedUser.starStatus,
      'gpPoints': sanitizedUser.gpPoints,
      'isEmergencyBalanceAvailable': sanitizedUser.isEmergencyBalanceAvailable,
      'avatarColorIndex': sanitizedUser.avatarColorIndex.clamp(0, 3),
      'avatarStyle': sanitizedUser.avatarStyle,
      'avatarSeed': sanitizedUser.avatarSeed.clamp(0, 1000000),
      'avatarPhotoBase64': sanitizedUser.avatarPhotoBase64,
      'autoPayEnabled': sanitizedUser.autoPayEnabled,
      'nidVerified': sanitizedUser.nidVerified,
      'profileCompleted': sanitizedUser.profileCompleted,
      'balance': balanceInfo.toMap(),
      'fnfNumbers': fnfNumbers.take(5).toList(),
      'dailySpinClaimed': dailySpinClaimed,
      'esimActive': esimActive,
      'roamingEnabled': roamingEnabled,
      'roamingCountry': roamingCountry,
      'vasActiveIds': vasActiveIds,
      'lifestyleSubscribedIds': lifestyleSubscribedIds,
      if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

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
    final uid = currentUid;
    if (uid == null) return;
    try {
      await _userDoc(uid).update(
        _buildUserPayload(
          uid: uid,
          user: user,
          balanceInfo: balanceInfo,
          fnfNumbers: fnfNumbers,
          dailySpinClaimed: dailySpinClaimed,
          esimActive: esimActive,
          roamingEnabled: roamingEnabled,
          roamingCountry: roamingCountry,
          vasActiveIds: vasActiveIds,
          lifestyleSubscribedIds: lifestyleSubscribedIds,
          includeCreatedAt: false,
        ),
      );
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to sync user state: $e');
    }
  }

  @override
  Future<void> recordTransaction(TransactionItem transaction) async {
    final uid = currentUid;
    if (uid == null) return;
    try {
      await _transactionsRef(uid).doc(transaction.id).set({
        'uid': uid,
        ...transaction.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to record transaction: $e');
    }
  }

  @override
  Future<void> recordNotification(NotificationItem notification) async {
    final uid = currentUid;
    if (uid == null) return;
    try {
      await _notificationsRef(uid).doc(notification.id).set({
        'uid': uid,
        ...notification.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to record notification: $e');
    }
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    final uid = currentUid;
    if (uid == null) return;
    try {
      await _notificationsRef(uid).doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to mark notification read: $e');
    }
  }

  @override
  Future<void> markAllNotificationsRead(List<String> notificationIds) async {
    final uid = currentUid;
    if (uid == null || notificationIds.isEmpty) return;
    try {
      final batch = _firestore.batch();
      for (final id in notificationIds) {
        batch.update(_notificationsRef(uid).doc(id), {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to mark all notifications read: $e');
    }
  }

  @override
  Future<void> sendRealtimeGift(RealtimeGiftEvent gift) async {
    final uid = currentUid;
    if (uid == null) return;
    try {
      await _firestore.collection('gifts').doc(gift.id).set({
        'id': gift.id,
        'senderUid': uid,
        'senderPhone': gift.senderPhone,
        'senderName': gift.senderName,
        'recipientPhone': gift.recipientPhone,
        'giftType': gift.giftType,
        'title': gift.title,
        'note': gift.note,
        'amountBdt': gift.amountBdt,
        'dataMb': gift.dataMb,
        'minutes': gift.minutes,
        'sms': gift.sms,
        'claimed': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to send realtime gift: $e');
    }
  }

  @override
  Stream<List<RealtimeGiftEvent>> watchIncomingGifts(String phoneNumber) {
    return _firestore
        .collection('gifts')
        .where('recipientPhone', isEqualTo: phoneNumber)
        .where('claimed', isEqualTo: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => RealtimeGiftEvent.fromMap({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  @override
  Future<void> markGiftClaimed(String giftId) async {
    try {
      await _firestore.collection('gifts').doc(giftId).update({
        'claimed': true,
      });
    } catch (e) {
      debugPrint('[MYGP Firebase] Failed to mark gift claimed: $e');
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

BalanceInfo _defaultBalance() {
  return const BalanceInfo(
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
  );
}

BackendSessionData _buildDefaultSession({
  required String uid,
  required String phoneNumber,
  required bool isNewUser,
  required bool isKnownDemo,
}) {
  final user = User(
    phoneNumber: phoneNumber,
    name: isKnownDemo ? 'Arafat Hossain' : 'GP Member',
    userType: 'Prepaid',
    starStatus: isKnownDemo ? 'Platinum Star' : 'Silver Star',
    gpPoints: isKnownDemo ? 2450 : 500,
    profileCompleted: isKnownDemo,
  );

  final transactions = [
    TransactionItem(
      id: 'tx1',
      title: 'bKash Recharge',
      subtitle: 'Self Recharge - $phoneNumber',
      amountBdt: 200.0,
      dateText: 'Today, 10:15 AM',
      type: TransactionType.recharge,
      status: 'Success',
      recipientNumber: phoneNumber,
    ),
    const TransactionItem(
      id: 'tx2',
      title: 'Gift Sent: 5 GB Social',
      subtitle: 'Sent to 01711223344',
      amountBdt: 98.0,
      dateText: 'Yesterday, 06:40 PM',
      type: TransactionType.giftSent,
      status: 'Delivered',
      recipientNumber: '01711223344',
    ),
    const TransactionItem(
      id: 'tx3',
      title: '15 GB Regular Pack',
      subtitle: '7 Days Validity - Main Balance',
      amountBdt: 199.0,
      dateText: '18 Nov, 02:10 PM',
      type: TransactionType.packPurchase,
      status: 'Active',
    ),
    const TransactionItem(
      id: 'tx4',
      title: 'Flexiplan Custom Bundle',
      subtitle: '3 GB + 100 Mins + 50 SMS (7 Days)',
      amountBdt: 148.0,
      dateText: '14 Nov, 09:05 AM',
      type: TransactionType.flexiplan,
      status: 'Completed',
    ),
    const TransactionItem(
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

  const notifications = [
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

  return BackendSessionData(
    uid: uid,
    isNewUser: isNewUser,
    user: user,
    balanceInfo: _defaultBalance(),
    fnfNumbers: const ['01711223344', '01755667788'],
    dailySpinClaimed: false,
    esimActive: false,
    roamingEnabled: false,
    roamingCountry: 'Saudi Arabia',
    vasActiveIds: const ['vas1', 'vas2'],
    lifestyleSubscribedIds: const ['l1', 'l4'],
    transactions: transactions,
    notifications: notifications,
  );
}
