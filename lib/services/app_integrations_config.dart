import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum OtpProviderMode {
  sandbox,
  firebasePhone,
  bulkSmsBd,
  greenWebSms,
  alphaSms,
}

enum AiProviderMode {
  smartLocal,
  gemini,
  groq,
  openRouter,
}

extension OtpProviderModeLabel on OtpProviderMode {
  String get displayName {
    switch (this) {
      case OtpProviderMode.sandbox:
        return 'Sandbox Test OTP';
      case OtpProviderMode.firebasePhone:
        return 'Firebase Phone Auth (SMS)';
      case OtpProviderMode.bulkSmsBd:
        return 'BulkSMSBD API (BD)';
      case OtpProviderMode.greenWebSms:
        return 'GreenWeb / BD Bulk SMS';
      case OtpProviderMode.alphaSms:
        return 'Alpha SMS BD';
    }
  }

  String get shortLabel {
    switch (this) {
      case OtpProviderMode.sandbox:
        return 'Sandbox';
      case OtpProviderMode.firebasePhone:
        return 'Firebase SMS';
      case OtpProviderMode.bulkSmsBd:
        return 'BulkSMSBD';
      case OtpProviderMode.greenWebSms:
        return 'GreenWeb SMS';
      case OtpProviderMode.alphaSms:
        return 'Alpha SMS';
    }
  }

  int get otpLength => this == OtpProviderMode.sandbox ? 4 : 6;

  bool get requiresApiKey =>
      this == OtpProviderMode.bulkSmsBd ||
      this == OtpProviderMode.greenWebSms ||
      this == OtpProviderMode.alphaSms;
}

extension AiProviderModeLabel on AiProviderMode {
  String get displayName {
    switch (this) {
      case AiProviderMode.smartLocal:
        return 'Smart Local Agent (Offline)';
      case AiProviderMode.gemini:
        return 'Google Gemini (Free API)';
      case AiProviderMode.groq:
        return 'Groq Llama 3.3 (Free API)';
      case AiProviderMode.openRouter:
        return 'OpenRouter (Free Models)';
    }
  }

  String get shortLabel {
    switch (this) {
      case AiProviderMode.smartLocal:
        return 'Local Agent';
      case AiProviderMode.gemini:
        return 'Gemini AI';
      case AiProviderMode.groq:
        return 'Groq AI';
      case AiProviderMode.openRouter:
        return 'OpenRouter';
    }
  }

  String get defaultModel {
    switch (this) {
      case AiProviderMode.smartLocal:
        return 'local-rules-v2';
      case AiProviderMode.gemini:
        return 'gemini-2.5-flash';
      case AiProviderMode.groq:
        return 'llama-3.3-70b-versatile';
      case AiProviderMode.openRouter:
        return 'meta-llama/llama-3.3-70b-instruct:free';
    }
  }

  bool get requiresApiKey => this != AiProviderMode.smartLocal;
}

class AppIntegrationsConfig extends ChangeNotifier {
  AppIntegrationsConfig._();

  static final AppIntegrationsConfig instance = AppIntegrationsConfig._();

  static const _envGeminiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _envGroqKey = String.fromEnvironment('GROQ_API_KEY');
  static const _envOpenRouterKey = String.fromEnvironment('OPENROUTER_API_KEY');
  static const _envSslStoreId = String.fromEnvironment(
    'SSLCOMMERZ_STORE_ID',
    defaultValue: 'testbox',
  );
  static const _envSslStorePass = String.fromEnvironment(
    'SSLCOMMERZ_STORE_PASS',
    defaultValue: 'qwerty',
  );
  static const _envBulkSmsKey = String.fromEnvironment('BULKSMS_API_KEY');
  static const _envBulkSmsSender = String.fromEnvironment(
    'BULKSMS_SENDER_ID',
    defaultValue: '8809617612992',
  );
  static const _envGreenWebToken = String.fromEnvironment('GREENWEB_TOKEN');
  static const _envAlphaSmsKey = String.fromEnvironment(
    'ALPHA_SMS_API_KEY',
    defaultValue: 'DCKIFxtlUxQu150sbtbUKD20Hz9aPZmCLTZllL0T',
  );

  bool _loaded = false;

  OtpProviderMode _otpProvider = OtpProviderMode.sandbox;
  String _smsApiKey = '';
  String _smsSenderId = _envBulkSmsSender;

  String _sslCommerzStoreId = _envSslStoreId;
  String _sslCommerzStorePassword = _envSslStorePass;
  bool _sslCommerzSandbox = true;

  AiProviderMode _aiProvider = _resolveInitialAiProvider();
  String _aiApiKey = _resolveInitialAiKey();
  String _aiModel = '';

  static AiProviderMode _resolveInitialAiProvider() {
    if (_envGeminiKey.isNotEmpty) return AiProviderMode.gemini;
    if (_envGroqKey.isNotEmpty) return AiProviderMode.groq;
    if (_envOpenRouterKey.isNotEmpty) return AiProviderMode.openRouter;
    return AiProviderMode.smartLocal;
  }

  static String _resolveInitialAiKey() {
    if (_envGeminiKey.isNotEmpty) return _envGeminiKey;
    if (_envGroqKey.isNotEmpty) return _envGroqKey;
    if (_envOpenRouterKey.isNotEmpty) return _envOpenRouterKey;
    return '';
  }

  OtpProviderMode get otpProvider => _otpProvider;
  String get smsApiKey {
    if (_smsApiKey.isNotEmpty) return _smsApiKey;
    return apiKeyForProvider(_otpProvider);
  }

  String apiKeyForProvider(OtpProviderMode mode) {
    switch (mode) {
      case OtpProviderMode.alphaSms:
        return _envAlphaSmsKey;
      case OtpProviderMode.greenWebSms:
        return _envGreenWebToken;
      case OtpProviderMode.bulkSmsBd:
        return _envBulkSmsKey;
      case OtpProviderMode.sandbox:
      case OtpProviderMode.firebasePhone:
        return '';
    }
  }

  String get smsSenderId => _smsSenderId;
  String get sslCommerzStoreId =>
      _sslCommerzStoreId.trim().isEmpty ? 'testbox' : _sslCommerzStoreId.trim();
  String get sslCommerzStorePassword => _sslCommerzStorePassword.trim().isEmpty
      ? 'qwerty'
      : _sslCommerzStorePassword.trim();
  bool get sslCommerzSandbox => _sslCommerzSandbox;

  AiProviderMode get aiProvider => _aiProvider;
  String get aiApiKey => _aiApiKey.trim();
  String get aiModel =>
      _aiModel.trim().isEmpty ? _aiProvider.defaultModel : _aiModel.trim();

  bool get hasLiveAiKey =>
      _aiProvider != AiProviderMode.smartLocal && aiApiKey.isNotEmpty;

  Future<void> loadFromStorage() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final otpName = prefs.getString('mygp_otp_provider');
      if (otpName != null) {
        _otpProvider = OtpProviderMode.values.firstWhere(
          (e) => e.name == otpName,
          orElse: () => OtpProviderMode.sandbox,
        );
      }
      _smsApiKey = prefs.getString('mygp_sms_api_key') ?? _smsApiKey;
      _smsSenderId = prefs.getString('mygp_sms_sender_id') ?? _smsSenderId;

      if (!prefs.containsKey('mygp_alpha_sms_seeded_v1') &&
          _envAlphaSmsKey.isNotEmpty) {
        _otpProvider = OtpProviderMode.alphaSms;
        _smsApiKey = _envAlphaSmsKey;
        await prefs.setString('mygp_otp_provider', _otpProvider.name);
        await prefs.setString('mygp_sms_api_key', _smsApiKey);
        await prefs.setBool('mygp_alpha_sms_seeded_v1', true);
      }

      _sslCommerzStoreId =
          prefs.getString('mygp_ssl_store_id') ?? _sslCommerzStoreId;
      _sslCommerzStorePassword =
          prefs.getString('mygp_ssl_store_passwd') ?? _sslCommerzStorePassword;
      _sslCommerzSandbox =
          prefs.getBool('mygp_ssl_sandbox') ?? _sslCommerzSandbox;

      final aiName = prefs.getString('mygp_ai_provider');
      if (aiName != null) {
        _aiProvider = AiProviderMode.values.firstWhere(
          (e) => e.name == aiName,
          orElse: () => _aiProvider,
        );
      }
      _aiApiKey = prefs.getString('mygp_ai_api_key') ?? _aiApiKey;
      _aiModel = prefs.getString('mygp_ai_model') ?? _aiModel;
      _loaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('[MYGP Config] Storage load skipped: $e');
    }
  }

  Future<void> updateOtpSettings({
    required OtpProviderMode provider,
    String? apiKey,
    String? senderId,
  }) async {
    _otpProvider = provider;
    if (apiKey != null) _smsApiKey = apiKey.trim();
    if (senderId != null && senderId.trim().isNotEmpty) {
      _smsSenderId = senderId.trim();
    }
    notifyListeners();
    await _saveString('mygp_otp_provider', provider.name);
    if (apiKey != null) await _saveString('mygp_sms_api_key', _smsApiKey);
    if (senderId != null) {
      await _saveString('mygp_sms_sender_id', _smsSenderId);
    }
  }

  Future<void> updateSslCommerzSettings({
    required String storeId,
    required String storePassword,
    bool isSandbox = true,
  }) async {
    _sslCommerzStoreId = storeId.trim().isEmpty ? 'testbox' : storeId.trim();
    _sslCommerzStorePassword =
        storePassword.trim().isEmpty ? 'qwerty' : storePassword.trim();
    _sslCommerzSandbox = isSandbox;
    notifyListeners();
    await _saveString('mygp_ssl_store_id', _sslCommerzStoreId);
    await _saveString('mygp_ssl_store_passwd', _sslCommerzStorePassword);
    await _saveBool('mygp_ssl_sandbox', _sslCommerzSandbox);
  }

  Future<void> updateAiSettings({
    required AiProviderMode provider,
    required String apiKey,
    String? model,
  }) async {
    _aiProvider = provider;
    _aiApiKey = apiKey.trim();
    _aiModel = model?.trim() ?? '';
    notifyListeners();
    await _saveString('mygp_ai_provider', provider.name);
    await _saveString('mygp_ai_api_key', _aiApiKey);
    await _saveString('mygp_ai_model', _aiModel);
  }

  Future<void> _saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<void> _saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }
}
