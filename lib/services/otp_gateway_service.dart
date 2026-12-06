import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'app_integrations_config.dart';
import 'bd_telecom_helper.dart';

class OtpSendResult {
  const OtpSendResult({
    required this.success,
    required this.message,
    required this.provider,
    required this.otpLength,
    this.verificationId,
    this.resendToken,
    this.autoVerifiedCredential,
    this.debugHintCode,
  });

  final bool success;
  final String message;
  final OtpProviderMode provider;
  final int otpLength;
  final String? verificationId;
  final int? resendToken;
  final fb_auth.PhoneAuthCredential? autoVerifiedCredential;
  final String? debugHintCode;
}

class OtpVerifyResult {
  const OtpVerifyResult({
    required this.success,
    required this.message,
    this.firebasePhoneUser,
  });

  final bool success;
  final String message;
  final fb_auth.User? firebasePhoneUser;
}

class _PendingGatewayOtp {
  const _PendingGatewayOtp({
    required this.phoneNumber,
    required this.code,
    required this.expiresAt,
    required this.provider,
  });

  final String phoneNumber;
  final String code;
  final DateTime expiresAt;
  final OtpProviderMode provider;
}

abstract class OtpGatewayService {
  Future<OtpSendResult> sendOtp({
    required String phoneNumber,
    required OtpProviderMode provider,
    String apiKey = '',
    String senderId = '',
    int? forceResendToken,
  });

  Future<OtpVerifyResult> verifyOtp({
    required String phoneNumber,
    required String otpCode,
    required OtpProviderMode provider,
    String? verificationId,
    fb_auth.PhoneAuthCredential? autoCredential,
  });
}

class MultiProviderOtpGatewayService implements OtpGatewayService {
  MultiProviderOtpGatewayService({
    http.Client? httpClient,
    this._firebaseAuth,
  }) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final fb_auth.FirebaseAuth? _firebaseAuth;
  final Random _random = Random.secure();
  _PendingGatewayOtp? _pendingOtp;

  String _generate6DigitCode() {
    final n = 100000 + _random.nextInt(900000);
    return n.toString();
  }

  fb_auth.FirebaseAuth? _resolveFirebaseAuth() {
    if (_firebaseAuth != null) return _firebaseAuth;
    try {
      if (Firebase.apps.isNotEmpty) {
        return fb_auth.FirebaseAuth.instance;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<OtpSendResult> sendOtp({
    required String phoneNumber,
    required OtpProviderMode provider,
    String apiKey = '',
    String senderId = '',
    int? forceResendToken,
  }) async {
    final cleanPhone = BdTelecomHelper.sanitizeLocalPhone(phoneNumber);
    final op = BdTelecomHelper.detectOperator(cleanPhone);
    final opLabel = op != null ? op.name : 'Bangladesh Mobile';

    switch (provider) {
      case OtpProviderMode.sandbox:
        _pendingOtp = _PendingGatewayOtp(
          phoneNumber: cleanPhone,
          code: '1234',
          expiresAt: DateTime.now().add(const Duration(minutes: 5)),
          provider: provider,
        );
        return OtpSendResult(
          success: true,
          message:
              'Sandbox OTP ready for +880 ${cleanPhone.substring(1)} ($opLabel). Enter any 4 digits (e.g. 1234).',
          provider: provider,
          otpLength: 4,
          debugHintCode: '1234',
        );

      case OtpProviderMode.firebasePhone:
        return _sendViaFirebasePhone(
          cleanPhone: cleanPhone,
          opLabel: opLabel,
          forceResendToken: forceResendToken,
        );

      case OtpProviderMode.bulkSmsBd:
        return _sendViaBulkSmsBd(
          cleanPhone: cleanPhone,
          opLabel: opLabel,
          apiKey: apiKey.trim(),
          senderId: senderId.trim(),
        );

      case OtpProviderMode.greenWebSms:
        return _sendViaGreenWeb(
          cleanPhone: cleanPhone,
          opLabel: opLabel,
          token: apiKey.trim(),
        );

      case OtpProviderMode.alphaSms:
        return _sendViaAlphaSms(
          cleanPhone: cleanPhone,
          opLabel: opLabel,
          apiKey: apiKey.trim(),
        );
    }
  }

  Future<OtpSendResult> _sendViaFirebasePhone({
    required String cleanPhone,
    required String opLabel,
    int? forceResendToken,
  }) async {
    final auth = _resolveFirebaseAuth();
    if (auth == null) {
      return const OtpSendResult(
        success: false,
        message:
            'Firebase Auth is not initialized on this device. Switch to Sandbox or configure a BD SMS API.',
        provider: OtpProviderMode.firebasePhone,
        otpLength: 6,
      );
    }

    final e164 = BdTelecomHelper.toE164(cleanPhone);
    final completer = Completer<OtpSendResult>();

    try {
      await auth.verifyPhoneNumber(
        phoneNumber: e164,
        timeout: const Duration(seconds: 60),
        forceResendingToken: forceResendToken,
        verificationCompleted: (credential) {
          if (!completer.isCompleted) {
            completer.complete(
              OtpSendResult(
                success: true,
                message:
                    'Firebase auto-verified $e164 ($opLabel). Tap Verify to sign in.',
                provider: OtpProviderMode.firebasePhone,
                otpLength: 6,
                autoVerifiedCredential: credential,
              ),
            );
          }
        },
        verificationFailed: (e) {
          String hint = e.message ?? e.code;
          if (e.code == 'operation-not-allowed') {
            hint =
                'Enable Phone Sign-In in Firebase Console -> Authentication -> Sign-in method (and add test numbers or Blaze SMS).';
          } else if (e.code == 'billing-not-enabled' ||
              (e.message?.contains('BILLING_NOT_ENABLED') ?? false)) {
            hint =
                'Firebase real SMS requires Blaze plan (test 01711000000 with OTP 123456 works free). Or switch gateway to Alpha SMS for live BD SMS.';
          } else if (e.code == 'too-many-requests') {
            hint = 'Too many OTP attempts. Please wait a minute and retry.';
          }
          if (!completer.isCompleted) {
            completer.complete(
              OtpSendResult(
                success: false,
                message: hint,
                provider: OtpProviderMode.firebasePhone,
                otpLength: 6,
              ),
            );
          }
        },
        codeSent: (verificationId, resendToken) {
          if (!completer.isCompleted) {
            completer.complete(
              OtpSendResult(
                success: true,
                message:
                    'Real 6-digit Firebase SMS OTP sent to $e164 ($opLabel).',
                provider: OtpProviderMode.firebasePhone,
                otpLength: 6,
                verificationId: verificationId,
                resendToken: resendToken,
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (!completer.isCompleted) {
            completer.complete(
              OtpSendResult(
                success: true,
                message: 'Enter the 6-digit Firebase OTP sent to $e164.',
                provider: OtpProviderMode.firebasePhone,
                otpLength: 6,
                verificationId: verificationId,
              ),
            );
          }
        },
      );
      return await completer.future.timeout(
        const Duration(seconds: 25),
        onTimeout: () => const OtpSendResult(
          success: false,
          message: 'Firebase Phone verification timed out. Please try again.',
          provider: OtpProviderMode.firebasePhone,
          otpLength: 6,
        ),
      );
    } catch (e) {
      return OtpSendResult(
        success: false,
        message: 'Firebase Phone OTP error: $e',
        provider: OtpProviderMode.firebasePhone,
        otpLength: 6,
      );
    }
  }

  Future<OtpSendResult> _sendViaBulkSmsBd({
    required String cleanPhone,
    required String opLabel,
    required String apiKey,
    required String senderId,
  }) async {
    if (apiKey.isEmpty) {
      return const OtpSendResult(
        success: false,
        message:
            'BulkSMSBD API key is missing. Tap Gateway Settings to enter your bulksmsbd.net API key.',
        provider: OtpProviderMode.bulkSmsBd,
        otpLength: 6,
      );
    }

    final code = _generate6DigitCode();
    final intlNumber = BdTelecomHelper.toInternationalDigits(cleanPhone);
    final resolvedSender = senderId.isEmpty ? '8809617612992' : senderId;
    final message =
        'Your MYGP verification OTP is $code. Valid for 5 minutes.';

    try {
      final response = await _httpClient
          .post(
            Uri.parse('https://bulksmsbd.net/api/smsapi'),
            body: {
              'api_key': apiKey,
              'type': 'text',
              'number': intlNumber,
              'senderid': resolvedSender,
              'message': message,
            },
          )
          .timeout(const Duration(seconds: 15));

      final bodyText = response.body.trim();
      int? responseCode;
      String? errorMessage;
      try {
        final decoded = jsonDecode(bodyText);
        if (decoded is Map<String, dynamic>) {
          responseCode = (decoded['response_code'] as num?)?.toInt();
          errorMessage = decoded['error_message'] as String? ??
              decoded['success_message'] as String?;
        }
      } catch (_) {}

      final ok = response.statusCode == 200 &&
          (responseCode == 202 || bodyText.contains('"response_code":202'));
      if (!ok) {
        return OtpSendResult(
          success: false,
          message:
              'BulkSMSBD failed (${responseCode ?? response.statusCode}): ${errorMessage ?? bodyText}',
          provider: OtpProviderMode.bulkSmsBd,
          otpLength: 6,
        );
      }

      _pendingOtp = _PendingGatewayOtp(
        phoneNumber: cleanPhone,
        code: code,
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
        provider: OtpProviderMode.bulkSmsBd,
      );
      return OtpSendResult(
        success: true,
        message:
            'Real 6-digit SMS sent via BulkSMSBD to +$intlNumber ($opLabel).',
        provider: OtpProviderMode.bulkSmsBd,
        otpLength: 6,
      );
    } catch (e) {
      return OtpSendResult(
        success: false,
        message: 'BulkSMSBD network error: $e',
        provider: OtpProviderMode.bulkSmsBd,
        otpLength: 6,
      );
    }
  }

  Future<OtpSendResult> _sendViaGreenWeb({
    required String cleanPhone,
    required String opLabel,
    required String token,
  }) async {
    if (token.isEmpty) {
      return const OtpSendResult(
        success: false,
        message:
            'GreenWeb token is missing. Tap Gateway Settings to enter your bdbulksms.net token.',
        provider: OtpProviderMode.greenWebSms,
        otpLength: 6,
      );
    }

    final code = _generate6DigitCode();
    final message =
        'Your MYGP verification OTP is $code. Valid for 5 minutes.';

    try {
      final response = await _httpClient
          .post(
            Uri.parse('https://api.bdbulksms.net/api.php?json'),
            body: {
              'token': token,
              'to': cleanPhone,
              'message': message,
            },
          )
          .timeout(const Duration(seconds: 15));

      final bodyText = response.body.trim();
      var sent = false;
      String statusMsg = bodyText;
      try {
        final decoded = jsonDecode(bodyText);
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
          final first = Map<String, dynamic>.from(decoded.first as Map);
          final status = (first['status'] as String? ?? '').toUpperCase();
          sent = status == 'SENT';
          statusMsg = first['statusmsg'] as String? ?? status;
        }
      } catch (_) {}

      if (response.statusCode != 200 || !sent) {
        return OtpSendResult(
          success: false,
          message: 'GreenWeb SMS failed: $statusMsg',
          provider: OtpProviderMode.greenWebSms,
          otpLength: 6,
        );
      }

      _pendingOtp = _PendingGatewayOtp(
        phoneNumber: cleanPhone,
        code: code,
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
        provider: OtpProviderMode.greenWebSms,
      );
      return OtpSendResult(
        success: true,
        message:
            'Real 6-digit SMS sent via GreenWeb to $cleanPhone ($opLabel).',
        provider: OtpProviderMode.greenWebSms,
        otpLength: 6,
      );
    } catch (e) {
      return OtpSendResult(
        success: false,
        message: 'GreenWeb SMS network error: $e',
        provider: OtpProviderMode.greenWebSms,
        otpLength: 6,
      );
    }
  }

  Future<OtpSendResult> _sendViaAlphaSms({
    required String cleanPhone,
    required String opLabel,
    required String apiKey,
  }) async {
    if (apiKey.isEmpty) {
      return const OtpSendResult(
        success: false,
        message:
            'Alpha SMS API key is missing. Tap Gateway Settings to enter your sms.net.bd API key.',
        provider: OtpProviderMode.alphaSms,
        otpLength: 6,
      );
    }

    final code = _generate6DigitCode();
    final intlNumber = BdTelecomHelper.toInternationalDigits(cleanPhone);
    final message =
        'Your MYGP verification OTP is $code. Valid for 5 minutes.';

    try {
      final response = await _httpClient
          .post(
            Uri.parse('https://api.sms.net.bd/sendsms'),
            body: {
              'api_key': apiKey,
              'msg': message,
              'to': intlNumber,
            },
          )
          .timeout(const Duration(seconds: 15));

      final bodyText = response.body.trim();
      var errorCode = -1;
      String msg = bodyText;
      try {
        final decoded = jsonDecode(bodyText);
        if (decoded is Map<String, dynamic>) {
          errorCode = (decoded['error'] as num?)?.toInt() ?? -1;
          msg = decoded['msg'] as String? ?? bodyText;
        }
      } catch (_) {}

      if (response.statusCode != 200 || errorCode != 0) {
        return OtpSendResult(
          success: false,
          message: 'Alpha SMS failed: $msg',
          provider: OtpProviderMode.alphaSms,
          otpLength: 6,
        );
      }

      _pendingOtp = _PendingGatewayOtp(
        phoneNumber: cleanPhone,
        code: code,
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
        provider: OtpProviderMode.alphaSms,
      );
      return OtpSendResult(
        success: true,
        message:
            'Real 6-digit SMS sent via Alpha SMS to +$intlNumber ($opLabel).',
        provider: OtpProviderMode.alphaSms,
        otpLength: 6,
      );
    } catch (e) {
      return OtpSendResult(
        success: false,
        message: 'Alpha SMS network error: $e',
        provider: OtpProviderMode.alphaSms,
        otpLength: 6,
      );
    }
  }

  @override
  Future<OtpVerifyResult> verifyOtp({
    required String phoneNumber,
    required String otpCode,
    required OtpProviderMode provider,
    String? verificationId,
    fb_auth.PhoneAuthCredential? autoCredential,
  }) async {
    final cleanPhone = BdTelecomHelper.sanitizeLocalPhone(phoneNumber);
    final cleanOtp = otpCode.trim();

    if (provider == OtpProviderMode.sandbox) {
      if (cleanOtp.length < 4) {
        return const OtpVerifyResult(
          success: false,
          message: 'Please enter 4-digit OTP code',
        );
      }
      return const OtpVerifyResult(
        success: true,
        message: 'Sandbox OTP verified',
      );
    }

    if (provider == OtpProviderMode.firebasePhone) {
      final auth = _resolveFirebaseAuth();
      if (auth == null) {
        return const OtpVerifyResult(
          success: false,
          message: 'Firebase Auth unavailable.',
        );
      }
      try {
        final cred = autoCredential ??
            (verificationId != null && verificationId.isNotEmpty
                ? fb_auth.PhoneAuthProvider.credential(
                    verificationId: verificationId,
                    smsCode: cleanOtp,
                  )
                : null);
        if (cred == null) {
          return const OtpVerifyResult(
            success: false,
            message: 'Verification session expired. Request a new OTP.',
          );
        }
        final userCred = await auth.signInWithCredential(cred);
        debugPrint(
          '[MYGP OTP] Firebase Phone sign-in success uid=${userCred.user?.uid}',
        );
        return OtpVerifyResult(
          success: true,
          message: 'Phone number verified via Firebase Auth!',
          firebasePhoneUser: userCred.user,
        );
      } on fb_auth.FirebaseAuthException catch (e) {
        return OtpVerifyResult(
          success: false,
          message: e.code == 'invalid-verification-code'
              ? 'Incorrect 6-digit Firebase OTP code.'
              : (e.message ?? 'Firebase verification failed (${e.code}).'),
        );
      } catch (e) {
        return OtpVerifyResult(
          success: false,
          message: 'Phone verification failed: $e',
        );
      }
    }

    // BD SMS Gateway verification (BulkSMSBD / GreenWeb / Alpha SMS)
    final pending = _pendingOtp;
    if (pending == null || pending.phoneNumber != cleanPhone) {
      return const OtpVerifyResult(
        success: false,
        message: 'No active OTP session. Please request a new OTP.',
      );
    }
    if (DateTime.now().isAfter(pending.expiresAt)) {
      _pendingOtp = null;
      return const OtpVerifyResult(
        success: false,
        message: 'OTP expired. Please resend a new code.',
      );
    }
    if (pending.code != cleanOtp) {
      return const OtpVerifyResult(
        success: false,
        message: 'Invalid 6-digit OTP code. Please check your SMS.',
      );
    }
    _pendingOtp = null;
    return OtpVerifyResult(
      success: true,
      message: 'Verified via ${provider.shortLabel}!',
    );
  }
}
