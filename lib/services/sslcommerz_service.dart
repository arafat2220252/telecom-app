import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_integrations_config.dart';

class SslCommerzSessionResponse {
  const SslCommerzSessionResponse({
    required this.isSuccess,
    required this.status,
    required this.tranId,
    this.sessionKey = '',
    this.gatewayPageUrl = '',
    this.failedReason = '',
  });

  final bool isSuccess;
  final String status;
  final String tranId;
  final String sessionKey;
  final String gatewayPageUrl;
  final String failedReason;
}

class SslCommerzValidationResult {
  const SslCommerzValidationResult({
    required this.isValid,
    required this.status,
    required this.valId,
    required this.tranId,
    this.amount = 0.0,
    this.cardType = '',
    this.bankTranId = '',
    this.message = '',
  });

  final bool isValid;
  final String status;
  final String valId;
  final String tranId;
  final double amount;
  final String cardType;
  final String bankTranId;
  final String message;
}

class SslCommerzService {
  SslCommerzService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  static const String successCallbackUrl =
      'https://mygp.sslcommerz.local/success';
  static const String failCallbackUrl = 'https://mygp.sslcommerz.local/fail';
  static const String cancelCallbackUrl =
      'https://mygp.sslcommerz.local/cancel';

  String _sessionEndpoint(bool isSandbox) => isSandbox
      ? 'https://sandbox.sslcommerz.com/gwprocess/v4/api.php'
      : 'https://securepay.sslcommerz.com/gwprocess/v4/api.php';

  String _validationEndpoint(bool isSandbox) => isSandbox
      ? 'https://sandbox.sslcommerz.com/validator/api/validationserverAPI.php'
      : 'https://securepay.sslcommerz.com/validator/api/validationserverAPI.php';

  Map<String, String> buildSessionPayload({
    required String storeId,
    required String storePassword,
    required double amountBdt,
    required String tranId,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String productName,
    String productCategory = 'Telecom',
  }) {
    final safeName =
        customerName.trim().isEmpty ? 'MYGP Subscriber' : customerName.trim();
    final safeEmail = customerEmail.trim().contains('@')
        ? customerEmail.trim()
        : 'user$customerPhone@mygp.arafat.app';
    return {
      'store_id': storeId,
      'store_passwd': storePassword,
      'total_amount': amountBdt.toStringAsFixed(2),
      'currency': 'BDT',
      'tran_id': tranId,
      'success_url': successCallbackUrl,
      'fail_url': failCallbackUrl,
      'cancel_url': cancelCallbackUrl,
      'ipn_url': successCallbackUrl,
      'cus_name': safeName,
      'cus_email': safeEmail,
      'cus_add1': 'GP House, Bashundhara R/A',
      'cus_city': 'Dhaka',
      'cus_postcode': '1229',
      'cus_country': 'Bangladesh',
      'cus_phone': customerPhone,
      'shipping_method': 'NO',
      'num_of_item': '1',
      'product_name': productName,
      'product_category': productCategory,
      'product_profile': 'telecom-vertical',
    };
  }

  Future<SslCommerzSessionResponse> initSession({
    required double amountBdt,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String productName,
    String productCategory = 'Telecom',
    String? overrideStoreId,
    String? overrideStorePassword,
    bool? overrideSandbox,
  }) async {
    if (amountBdt < 10.0) {
      return const SslCommerzSessionResponse(
        isSuccess: false,
        status: 'FAILED',
        tranId: '',
        failedReason: 'Minimum SSLCommerz payment amount is Tk 10.00',
      );
    }

    final config = AppIntegrationsConfig.instance;
    final storeId = overrideStoreId ?? config.sslCommerzStoreId;
    final storePass = overrideStorePassword ?? config.sslCommerzStorePassword;
    final isSandbox = overrideSandbox ?? config.sslCommerzSandbox;
    final tranId = 'MYGP_${DateTime.now().millisecondsSinceEpoch}';

    final payload = buildSessionPayload(
      storeId: storeId,
      storePassword: storePass,
      amountBdt: amountBdt,
      tranId: tranId,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      productName: productName,
      productCategory: productCategory,
    );

    try {
      final response = await _httpClient
          .post(
            Uri.parse(_sessionEndpoint(isSandbox)),
            body: payload,
          )
          .timeout(const Duration(seconds: 20));

      final jsonMap = jsonDecode(response.body);
      if (jsonMap is! Map<String, dynamic>) {
        return SslCommerzSessionResponse(
          isSuccess: false,
          status: 'FAILED',
          tranId: tranId,
          failedReason: 'Unexpected response format from SSLCommerz.',
        );
      }

      return parseSessionJson(jsonMap, fallbackTranId: tranId);
    } catch (e) {
      return SslCommerzSessionResponse(
        isSuccess: false,
        status: 'ERROR',
        tranId: tranId,
        failedReason: 'SSLCommerz connection error: $e',
      );
    }
  }

  static SslCommerzSessionResponse parseSessionJson(
    Map<String, dynamic> jsonMap, {
    String fallbackTranId = '',
  }) {
    final status = (jsonMap['status'] as String? ?? 'FAILED').toUpperCase();
    final gatewayUrl = jsonMap['GatewayPageURL'] as String? ?? '';
    final sessionKey = jsonMap['sessionkey'] as String? ?? '';
    final failedReason = jsonMap['failedreason'] as String? ?? '';

    final ok = status == 'SUCCESS' && gatewayUrl.isNotEmpty;
    return SslCommerzSessionResponse(
      isSuccess: ok,
      status: status,
      tranId: fallbackTranId,
      sessionKey: sessionKey,
      gatewayPageUrl: gatewayUrl,
      failedReason: ok
          ? ''
          : (failedReason.isNotEmpty
                ? failedReason
                : 'Unable to obtain GatewayPageURL.'),
    );
  }

  Future<SslCommerzValidationResult> validateTransaction({
    required String valId,
    required String tranId,
    String? overrideStoreId,
    String? overrideStorePassword,
    bool? overrideSandbox,
  }) async {
    if (valId.trim().isEmpty) {
      return SslCommerzValidationResult(
        isValid: false,
        status: 'MISSING_VAL_ID',
        valId: valId,
        tranId: tranId,
        message: 'Validation ID missing from callback.',
      );
    }

    final config = AppIntegrationsConfig.instance;
    final storeId = overrideStoreId ?? config.sslCommerzStoreId;
    final storePass = overrideStorePassword ?? config.sslCommerzStorePassword;
    final isSandbox = overrideSandbox ?? config.sslCommerzSandbox;

    final uri = Uri.parse(_validationEndpoint(isSandbox)).replace(
      queryParameters: {
        'val_id': valId,
        'store_id': storeId,
        'store_passwd': storePass,
        'v': '1',
        'format': 'json',
      },
    );

    try {
      final response =
          await _httpClient.get(uri).timeout(const Duration(seconds: 15));
      final jsonMap = jsonDecode(response.body);
      if (jsonMap is! Map<String, dynamic>) {
        return SslCommerzValidationResult(
          isValid: false,
          status: 'INVALID_JSON',
          valId: valId,
          tranId: tranId,
          message: 'Unexpected validation response.',
        );
      }
      return parseValidationJson(
        jsonMap,
        fallbackValId: valId,
        fallbackTranId: tranId,
      );
    } catch (e) {
      return SslCommerzValidationResult(
        isValid: false,
        status: 'ERROR',
        valId: valId,
        tranId: tranId,
        message: 'Validation request error: $e',
      );
    }
  }

  static SslCommerzValidationResult parseValidationJson(
    Map<String, dynamic> jsonMap, {
    String fallbackValId = '',
    String fallbackTranId = '',
  }) {
    final status = (jsonMap['status'] as String? ?? 'FAILED').toUpperCase();
    final isValid = status == 'VALID' || status == 'VALIDATED';
    final amountVal =
        double.tryParse('${jsonMap['amount'] ?? jsonMap['currency_amount'] ?? 0}') ??
        0.0;
    return SslCommerzValidationResult(
      isValid: isValid,
      status: status,
      valId: jsonMap['val_id'] as String? ?? fallbackValId,
      tranId: jsonMap['tran_id'] as String? ?? fallbackTranId,
      amount: amountVal,
      cardType: jsonMap['card_type'] as String? ??
          jsonMap['card_brand'] as String? ??
          'SSLCommerz',
      bankTranId: jsonMap['bank_tran_id'] as String? ?? '',
      message: isValid
          ? 'Payment verified via SSLCommerz ($status).'
          : 'SSLCommerz validation returned $status.',
    );
  }
}
