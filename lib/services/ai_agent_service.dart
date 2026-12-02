import 'dart:convert';
import 'package:http/http.dart' as http;
import '../controllers/home_controller.dart';
import '../models/models.dart';
import 'app_integrations_config.dart';
import 'bd_telecom_helper.dart';

enum AiTaskType {
  none,
  recharge,
  buyPack,
  createFlexiplan,
  giftPack,
  transferBalance,
  payBill,
  emergencyLoan,
  repayEmergency,
  redeemPoints,
  toggleEsim,
  addFnf,
  openScreen,
}

class AiTaskCommand {
  const AiTaskCommand({
    required this.type,
    required this.actionLabel,
    this.amountBdt,
    this.phoneNumber,
    this.packId,
    this.rewardId,
    this.biller,
    this.accountNumber,
    this.dataMb,
    this.minutes,
    this.sms,
    this.validityDays,
    this.paymentMethod,
    this.screenTarget,
    this.note,
  });

  final AiTaskType type;
  final String actionLabel;
  final double? amountBdt;
  final String? phoneNumber;
  final String? packId;
  final String? rewardId;
  final String? biller;
  final String? accountNumber;
  final int? dataMb;
  final int? minutes;
  final int? sms;
  final int? validityDays;
  final String? paymentMethod;
  final String? screenTarget;
  final String? note;

  bool get isExecutable => type != AiTaskType.none;
}

class AiReplyResult {
  const AiReplyResult({
    required this.replyText,
    required this.providerUsed,
    this.task,
    this.errorNote,
  });

  final String replyText;
  final String providerUsed;
  final AiTaskCommand? task;
  final String? errorNote;
}

class AiAgentService {
  AiAgentService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  String buildSystemPrompt(HomeState state) {
    final op = BdTelecomHelper.detectOperator(state.user.phoneNumber)?.name ??
        'Grameenphone';
    final packsSummary = (state.allPacks.isNotEmpty
            ? state.allPacks
            : state.featuredPacks)
        .map((p) => '${p.id}:${p.title}(${p.volumeText},Tk${p.priceBdt.toInt()},${p.validityText})')
        .join('; ');
    final rewardsSummary = state.rewardOffers
        .map((r) => '${r.id}:${r.title}(${r.pointsCost}pts)')
        .join('; ');

    return '''
You are the MYGP AI Assistant for a Bangladesh telecom super-app.
Current user context:
- Name: ${state.user.name}
- Phone: ${state.user.phoneNumber} ($op, ${state.user.userType})
- Main Balance: Tk ${state.balanceInfo.mainBalanceBdt.toStringAsFixed(2)}
- Internet Left: ${(state.balanceInfo.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB (${state.balanceInfo.internetExpiry})
- Voice Left: ${state.balanceInfo.minutesRemaining} mins | SMS Left: ${state.balanceInfo.smsRemaining}
- Emergency Due: Tk ${state.balanceInfo.emergencyBalanceBdt.toStringAsFixed(0)}
- GP Points: ${state.user.gpPoints} (${state.user.starStatus})
- eSIM Active: ${state.esimActive} | Roaming: ${state.roamingEnabled} (${state.roamingCountry})
- F&F List: ${state.fnfNumbers.join(', ')}
- Available Packs: $packsSummary
- Redeemable Rewards: $rewardsSummary

Always reply with a SINGLE valid JSON object (no markdown fences) matching this exact schema:
{
  "reply": "Clear concise helpful answer to the user.",
  "task": {
    "type": "none|recharge|buy_pack|create_flexiplan|gift_pack|transfer_balance|pay_bill|emergency_loan|repay_emergency|redeem_points|toggle_esim|add_fnf|open_screen",
    "actionLabel": "Short CTA button text",
    "amountBdt": 100,
    "phoneNumber": "01711223344",
    "packId": "p9",
    "rewardId": "r1",
    "biller": "DESCO Prepaid",
    "accountNumber": "44901283",
    "dataMb": 5120,
    "minutes": 100,
    "sms": 50,
    "validityDays": 7,
    "paymentMethod": "SSLCommerz (Free Sandbox)",
    "screenTarget": "recharge|flashDeal|giftPack|flexiplan|gpPoints|emergency|profileSetup"
  }
}
If the user asks to perform an action (e.g., recharge, buy pack, build flexiplan, send gift, transfer balance, pay bill, claim/repay emergency loan, redeem points, toggle eSIM, add F&F), populate the matching task fields and a concise actionLabel. Otherwise set type to "none" or "open_screen".
''';
  }

  Future<AiReplyResult> ask({
    required String query,
    required HomeState state,
    List<Map<String, String>> history = const [],
  }) async {
    final config = AppIntegrationsConfig.instance;
    if (config.hasLiveAiKey) {
      try {
        switch (config.aiProvider) {
          case AiProviderMode.gemini:
            return await _callGemini(
              query: query,
              state: state,
              history: history,
              apiKey: config.aiApiKey,
              model: config.aiModel,
            );
          case AiProviderMode.groq:
            return await _callOpenAiCompatible(
              endpoint: 'https://api.groq.com/openai/v1/chat/completions',
              providerLabel: 'Groq (${config.aiModel})',
              apiKey: config.aiApiKey,
              model: config.aiModel,
              query: query,
              state: state,
              history: history,
            );
          case AiProviderMode.openRouter:
            return await _callOpenAiCompatible(
              endpoint: 'https://openrouter.ai/api/v1/chat/completions',
              providerLabel: 'OpenRouter (${config.aiModel})',
              apiKey: config.aiApiKey,
              model: config.aiModel,
              query: query,
              state: state,
              history: history,
              extraHeaders: const {
                'HTTP-Referer': 'https://mygp.arafat.app',
                'X-Title': 'MYGP AI Assistant',
              },
            );
          case AiProviderMode.smartLocal:
            break;
        }
      } catch (e) {
        final local = buildLocalSmartReply(query, state);
        return AiReplyResult(
          replyText: local.replyText,
          providerUsed: 'Local Agent (API fallback)',
          task: local.task,
          errorNote: 'Cloud AI fallback: $e',
        );
      }
    }
    return buildLocalSmartReply(query, state);
  }

  Future<AiReplyResult> _callGemini({
    required String query,
    required HomeState state,
    required List<Map<String, String>> history,
    required String apiKey,
    required String model,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );
    final contents = <Map<String, dynamic>>[];
    for (final turn in history.take(6)) {
      contents.add({
        'role': turn['role'] == 'user' ? 'user' : 'model',
        'parts': [
          {'text': turn['text'] ?? ''},
        ],
      });
    }
    contents.add({
      'role': 'user',
      'parts': [
        {'text': query},
      ],
    });

    final response = await _httpClient
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': buildSystemPrompt(state)},
              ],
            },
            'contents': contents,
            'generationConfig': {
              'temperature': 0.35,
              'responseMimeType': 'application/json',
            },
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gemini HTTP ${response.statusCode}: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>? ?? const [];
    if (candidates.isEmpty) {
      throw Exception('Empty response from Gemini.');
    }
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? const [];
    final rawText = parts.isNotEmpty ? (parts.first['text'] as String? ?? '') : '';

    return parseStructuredAiOutput(
      rawText: rawText,
      providerUsed: 'Gemini ($model)',
      fallbackState: state,
      originalQuery: query,
    );
  }

  Future<AiReplyResult> _callOpenAiCompatible({
    required String endpoint,
    required String providerLabel,
    required String apiKey,
    required String model,
    required String query,
    required HomeState state,
    required List<Map<String, String>> history,
    Map<String, String> extraHeaders = const {},
  }) async {
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': buildSystemPrompt(state)},
      for (final turn in history.take(6))
        {
          'role': turn['role'] == 'user' ? 'user' : 'assistant',
          'content': turn['text'] ?? '',
        },
      {'role': 'user', 'content': query},
    ];

    final response = await _httpClient
        .post(
          Uri.parse(endpoint),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
            ...extraHeaders,
          },
          body: jsonEncode({
            'model': model,
            'temperature': 0.35,
            'messages': messages,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('$providerLabel HTTP ${response.statusCode}: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = decoded['choices'] as List<dynamic>? ?? const [];
    if (choices.isEmpty) {
      throw Exception('Empty response from $providerLabel.');
    }
    final message = choices.first['message'] as Map<String, dynamic>?;
    final rawText = message?['content'] as String? ?? '';

    return parseStructuredAiOutput(
      rawText: rawText,
      providerUsed: providerLabel,
      fallbackState: state,
      originalQuery: query,
    );
  }

  static AiReplyResult parseStructuredAiOutput({
    required String rawText,
    required String providerUsed,
    required HomeState fallbackState,
    required String originalQuery,
  }) {
    var cleaned = rawText.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned
          .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '')
          .trim();
    }

    try {
      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start != -1 && end > start) {
        cleaned = cleaned.substring(start, end + 1);
      }
      final map = jsonDecode(cleaned);
      if (map is Map<String, dynamic>) {
        final replyText = (map['reply'] as String? ?? '').trim();
        final taskRaw = map['task'];
        AiTaskCommand? cmd;
        if (taskRaw is Map<String, dynamic>) {
          cmd = _parseTaskMap(taskRaw);
        }
        return AiReplyResult(
          replyText: replyText.isNotEmpty ? replyText : rawText.trim(),
          providerUsed: providerUsed,
          task: cmd,
        );
      }
    } catch (_) {}

    // If model returned plain text without JSON, preserve its reply + attach any local intent button
    final local = buildLocalSmartReply(originalQuery, fallbackState);
    return AiReplyResult(
      replyText: rawText.trim().isNotEmpty ? rawText.trim() : local.replyText,
      providerUsed: providerUsed,
      task: local.task,
    );
  }

  static AiTaskCommand? _parseTaskMap(Map<String, dynamic> map) {
    final typeStr = (map['type'] as String? ?? 'none').toLowerCase().trim();
    final type = switch (typeStr) {
      'recharge' => AiTaskType.recharge,
      'buy_pack' => AiTaskType.buyPack,
      'create_flexiplan' => AiTaskType.createFlexiplan,
      'gift_pack' => AiTaskType.giftPack,
      'transfer_balance' => AiTaskType.transferBalance,
      'pay_bill' => AiTaskType.payBill,
      'emergency_loan' => AiTaskType.emergencyLoan,
      'repay_emergency' => AiTaskType.repayEmergency,
      'redeem_points' => AiTaskType.redeemPoints,
      'toggle_esim' => AiTaskType.toggleEsim,
      'add_fnf' => AiTaskType.addFnf,
      'open_screen' => AiTaskType.openScreen,
      _ => AiTaskType.none,
    };

    if (type == AiTaskType.none) return null;

    return AiTaskCommand(
      type: type,
      actionLabel:
          (map['actionLabel'] as String? ?? 'Execute Task').trim(),
      amountBdt: (map['amountBdt'] as num?)?.toDouble(),
      phoneNumber: map['phoneNumber'] as String?,
      packId: map['packId'] as String?,
      rewardId: map['rewardId'] as String?,
      biller: map['biller'] as String?,
      accountNumber: map['accountNumber'] as String?,
      dataMb: (map['dataMb'] as num?)?.toInt(),
      minutes: (map['minutes'] as num?)?.toInt(),
      sms: (map['sms'] as num?)?.toInt(),
      validityDays: (map['validityDays'] as num?)?.toInt(),
      paymentMethod: map['paymentMethod'] as String?,
      screenTarget: map['screenTarget'] as String?,
      note: map['note'] as String?,
    );
  }

  static AiReplyResult buildLocalSmartReply(String query, HomeState state) {
    final lower = query.toLowerCase();
    final bal = state.balanceInfo;
    final phoneMatch = RegExp(r'01[3-9][0-9]{8}').firstMatch(query);
    final extractedPhone = phoneMatch?.group(0);
    final numberMatches =
        RegExp(r'\b(\d+(?:\.\d+)?)\b').allMatches(lower).toList();
    double? firstAmount;
    for (final m in numberMatches) {
      final token = m.group(1) ?? '';
      if (token.length <= 4) {
        firstAmount = double.tryParse(token);
        break;
      }
    }

    // 1. Transfer / Balance share intent
    if ((lower.contains('transfer') ||
            lower.contains('send money') ||
            lower.contains('share')) &&
        extractedPhone != null &&
        firstAmount != null &&
        !lower.contains('gift')) {
      return AiReplyResult(
        replyText:
            'Ready to transfer Tk ${firstAmount.toStringAsFixed(0)} to $extractedPhone from your main balance (Tk ${bal.mainBalanceBdt.toStringAsFixed(2)}). Tap below to execute immediately.',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.transferBalance,
          actionLabel: 'Transfer Tk ${firstAmount.toInt()} Now',
          phoneNumber: extractedPhone,
          amountBdt: firstAmount,
        ),
      );
    }

    // 2. Direct Recharge / SSLCommerz intent
    if (lower.contains('recharge') ||
        lower.contains('top up') ||
        lower.contains('topup') ||
        lower.contains('sslcommerz')) {
      final amt = (firstAmount != null && firstAmount >= 10) ? firstAmount : 100.0;
      final target = extractedPhone ?? state.user.phoneNumber;
      final useSsl = lower.contains('ssl') || lower.contains('card') || lower.contains('bank');
      return AiReplyResult(
        replyText:
            'I prepared a Tk ${amt.toStringAsFixed(0)} top-up for $target. You can execute it directly via SSLCommerz Free Sandbox checkout or open Top Up.',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.recharge,
          actionLabel: useSsl
              ? 'Pay Tk ${amt.toInt()} via SSLCommerz'
              : 'Top Up Tk ${amt.toInt()} Now',
          amountBdt: amt,
          phoneNumber: target,
          paymentMethod: useSsl ? 'SSLCommerz (Free Sandbox)' : 'bKash',
        ),
      );
    }

    // 3. Direct Pack Purchase intent
    if (lower.contains('buy') || lower.contains('activate')) {
      final packs =
          state.allPacks.isNotEmpty ? state.allPacks : state.featuredPacks;
      PackItem? matched;
      for (final p in packs) {
        if (lower.contains(p.id.toLowerCase()) ||
            lower.contains('50 gb') && p.id == 'p9' ||
            lower.contains('30 gb') && p.id == 'p2' ||
            lower.contains('15 gb') && p.id == 'p1' ||
            lower.contains('300 min') && p.id == 'p3' ||
            lower.contains('5 gb') && p.id == 'p5') {
          matched = p;
          break;
        }
      }
      if (matched != null) {
        return AiReplyResult(
          replyText:
              'I found ${matched.title} (${matched.volumeText}, ${matched.validityText}) for Tk ${matched.priceBdt.toInt()}. Tap below to activate it directly.',
          providerUsed: 'Smart Local Agent',
          task: AiTaskCommand(
            type: AiTaskType.buyPack,
            actionLabel: 'Activate ${matched.title}',
            packId: matched.id,
          ),
        );
      }
    }

    // 4. Custom Flexiplan build intent
    if (lower.contains('flexi') || lower.contains('custom bundle')) {
      final dataGbMatch =
          RegExp(r'(\d+)\s*gb', caseSensitive: false).firstMatch(lower);
      final minMatch =
          RegExp(r'(\d+)\s*min', caseSensitive: false).firstMatch(lower);
      final dayMatch =
          RegExp(r'(\d+)\s*day', caseSensitive: false).firstMatch(lower);
      final gb = int.tryParse(dataGbMatch?.group(1) ?? '') ?? 5;
      final mins = int.tryParse(minMatch?.group(1) ?? '') ?? 100;
      final days = int.tryParse(dayMatch?.group(1) ?? '') ?? 7;
      final mb = gb * 1024;
      final estPrice = (gb * 22.0) + (mins * 0.65) + (days * 2.0);
      return AiReplyResult(
        replyText:
            'I built a custom Flexiplan: $gb GB + $mins Mins ($days Days) for est. Tk ${estPrice.toStringAsFixed(0)}. Tap to activate now or customize more.',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.createFlexiplan,
          actionLabel: 'Activate $gb GB + $mins Mins',
          dataMb: mb,
          minutes: mins,
          sms: 50,
          validityDays: days,
          amountBdt: estPrice,
        ),
      );
    }

    // 5. Utility bill pay intent
    if (lower.contains('bill') ||
        lower.contains('desco') ||
        lower.contains('wasa') ||
        lower.contains('titas')) {
      final biller = lower.contains('wasa')
          ? 'Dhaka WASA'
          : (lower.contains('titas') ? 'Titas Gas' : 'DESCO Prepaid');
      final amt = (firstAmount != null && firstAmount >= 50) ? firstAmount : 120.0;
      return AiReplyResult(
        replyText:
            'I can pay your $biller bill of Tk ${amt.toStringAsFixed(0)} with 0% GPAY fee right now.',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.payBill,
          actionLabel: 'Pay $biller Tk ${amt.toInt()}',
          biller: biller,
          accountNumber: '44901283',
          amountBdt: amt,
        ),
      );
    }

    // 6. Emergency loan claim/repay
    if (lower.contains('repay') && lower.contains('emergency')) {
      return AiReplyResult(
        replyText:
            'Your emergency due is Tk ${bal.emergencyBalanceBdt.toStringAsFixed(0)}. Tap below to clear it from your main balance.',
        providerUsed: 'Smart Local Agent',
        task: const AiTaskCommand(
          type: AiTaskType.repayEmergency,
          actionLabel: 'Repay Emergency Due',
        ),
      );
    }
    if (lower.contains('loan') || lower.contains('emergency')) {
      final amt = (firstAmount == 50) ? 50.0 : 20.0;
      return AiReplyResult(
        replyText:
            'Your current emergency balance due is Tk ${bal.emergencyBalanceBdt.toStringAsFixed(0)} out of Tk 100 limit. Tap below to claim Tk ${amt.toInt()} instant credit.',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.emergencyLoan,
          actionLabel: 'Claim Tk ${amt.toInt()} Loan Now',
          amountBdt: amt,
        ),
      );
    }

    // 7. eSIM toggle
    if (lower.contains('esim')) {
      return AiReplyResult(
        replyText:
            'Your digital eSIM profile is currently ${state.esimActive ? "ACTIVE" : "PAUSED"}. Tap below to toggle it instantly.',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.toggleEsim,
          actionLabel: state.esimActive ? 'Pause eSIM Profile' : 'Activate eSIM Now',
        ),
      );
    }

    // 8. Add F&F number
    if (lower.contains('fnf') && extractedPhone != null) {
      return AiReplyResult(
        replyText:
            'Ready to add $extractedPhone to your Family & Friends (F&F) list (${state.fnfNumbers.length}/5 used).',
        providerUsed: 'Smart Local Agent',
        task: AiTaskCommand(
          type: AiTaskType.addFnf,
          actionLabel: 'Add $extractedPhone to F&F',
          phoneNumber: extractedPhone,
        ),
      );
    }

    // 9. Redeem GP Points
    if (lower.contains('redeem') ||
        lower.contains('point') ||
        lower.contains('reward') ||
        lower.contains('star')) {
      if (lower.contains('redeem') && state.user.gpPoints >= 450) {
        return AiReplyResult(
          replyText:
              'You have ${state.user.gpPoints} GP Points (${state.user.starStatus}). Tap below to instantly redeem 450 pts for +1 GB Bonus Data!',
          providerUsed: 'Smart Local Agent',
          task: const AiTaskCommand(
            type: AiTaskType.redeemPoints,
            actionLabel: 'Redeem 450 pts -> +1 GB',
            rewardId: 'r1',
          ),
        );
      }
      return AiReplyResult(
        replyText:
            'You have ${state.user.gpPoints} GP Points (${state.user.starStatus}). You can redeem 450 points for 1 GB Free Data or 350 points for 2 GB 5G Turbo Boost!',
        providerUsed: 'Smart Local Agent',
        task: const AiTaskCommand(
          type: AiTaskType.openScreen,
          actionLabel: 'Redeem GP Points',
          screenTarget: 'gpPoints',
        ),
      );
    }

    // 10. Balance / Account inquiry
    if (lower.contains('balance') ||
        lower.contains('tk') ||
        lower.contains('money')) {
      return AiReplyResult(
        replyText:
            'Main balance: Tk ${bal.mainBalanceBdt.toStringAsFixed(2)} (${bal.mainBalanceExpiry}). Data: ${(bal.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB, Voice: ${bal.minutesRemaining} mins, SMS: ${bal.smsRemaining}. Emergency due: Tk ${bal.emergencyBalanceBdt.toStringAsFixed(0)}.',
        providerUsed: 'Smart Local Agent',
        task: const AiTaskCommand(
          type: AiTaskType.openScreen,
          actionLabel: 'Top Up Balance',
          screenTarget: 'recharge',
        ),
      );
    }

    // 11. Best 5G Data Deal
    if (lower.contains('deal') ||
        lower.contains('5g') ||
        lower.contains('data') ||
        lower.contains('pack') ||
        lower.contains('internet')) {
      return AiReplyResult(
        replyText:
            "Today's top recommendation is the 50 GB Flash Deal Pack (15 Days) for Tk 299 instead of Tk 499 (40% off) plus 100 bonus GP Points!",
        providerUsed: 'Smart Local Agent',
        task: const AiTaskCommand(
          type: AiTaskType.openScreen,
          actionLabel: 'Grab 50 GB Deal',
          screenTarget: 'flashDeal',
        ),
      );
    }

    // 12. Gift Pack
    if (lower.contains('gift') || lower.contains('friend')) {
      return AiReplyResult(
        replyText:
            'You can send any internet, minute, or combo pack as a gift with a personal note, or build a custom Flexiplan gift for any BD mobile number.',
        providerUsed: 'Smart Local Agent',
        task: const AiTaskCommand(
          type: AiTaskType.openScreen,
          actionLabel: 'Open Gift Store',
          screenTarget: 'giftPack',
        ),
      );
    }

    // 13. Profile Setup
    if (lower.contains('profile') ||
        lower.contains('setup') ||
        lower.contains('email') ||
        lower.contains('account')) {
      final status = state.user.profileCompleted
          ? '100% completed'
          : 'pending email & auto-pay setup (earn +100 GP Points)';
      return AiReplyResult(
        replyText:
            'Your profile for ${state.user.name} (${state.user.phoneNumber}) is currently $status. Customize your avatar, email, and Auto-Pay in Profile Setup.',
        providerUsed: 'Smart Local Agent',
        task: const AiTaskCommand(
          type: AiTaskType.openScreen,
          actionLabel: 'Open Profile Setup',
          screenTarget: 'profileSetup',
        ),
      );
    }

    return AiReplyResult(
      replyText:
          "Account summary: Tk ${bal.mainBalanceBdt.toStringAsFixed(2)}, ${(bal.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB left, ${state.user.gpPoints} pts. Try commands like 'Recharge 100 tk via SSLCommerz', 'Buy 50 GB deal', 'Make flexiplan 5 GB 100 mins', or 'Pay DESCO bill 150 tk'.",
      providerUsed: 'Smart Local Agent',
      task: const AiTaskCommand(
        type: AiTaskType.openScreen,
        actionLabel: 'Explore Flexiplan',
        screenTarget: 'flexiplan',
      ),
    );
  }
}
