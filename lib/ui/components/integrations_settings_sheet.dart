import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../services/app_integrations_config.dart';
import '../../theme/app_theme.dart';

enum SettingsFocusSection { all, otp, payment, ai }

Future<void> showIntegrationsSettingsSheet(
  BuildContext context, {
  SettingsFocusSection initialSection = SettingsFocusSection.all,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _IntegrationsSettingsSheet(
      initialSection: initialSection,
    ),
  );
}

class _IntegrationsSettingsSheet extends StatefulWidget {
  const _IntegrationsSettingsSheet({required this.initialSection});

  final SettingsFocusSection initialSection;

  @override
  State<_IntegrationsSettingsSheet> createState() =>
      _IntegrationsSettingsSheetState();
}

class _IntegrationsSettingsSheetState
    extends State<_IntegrationsSettingsSheet> {
  final _config = AppIntegrationsConfig.instance;

  late OtpProviderMode _otpProvider;
  late TextEditingController _smsApiKeyController;
  late TextEditingController _smsSenderIdController;

  late TextEditingController _sslStoreIdController;
  late TextEditingController _sslStorePassController;
  late bool _sslSandbox;

  late AiProviderMode _aiProvider;
  late TextEditingController _aiKeyController;
  late TextEditingController _aiModelController;

  String? _savedNotice;

  @override
  void initState() {
    super.initState();
    _otpProvider = _config.otpProvider;
    _smsApiKeyController = TextEditingController(text: _config.smsApiKey);
    _smsSenderIdController = TextEditingController(text: _config.smsSenderId);

    _sslStoreIdController =
        TextEditingController(text: _config.sslCommerzStoreId);
    _sslStorePassController =
        TextEditingController(text: _config.sslCommerzStorePassword);
    _sslSandbox = _config.sslCommerzSandbox;

    _aiProvider = _config.aiProvider;
    _aiKeyController = TextEditingController(text: _config.aiApiKey);
    _aiModelController = TextEditingController(text: _config.aiModel);
  }

  @override
  void dispose() {
    _smsApiKeyController.dispose();
    _smsSenderIdController.dispose();
    _sslStoreIdController.dispose();
    _sslStorePassController.dispose();
    _aiKeyController.dispose();
    _aiModelController.dispose();
    super.dispose();
  }

  Future<void> _saveAll() async {
    await _config.updateOtpSettings(
      provider: _otpProvider,
      apiKey: _smsApiKeyController.text,
      senderId: _smsSenderIdController.text,
    );
    await _config.updateSslCommerzSettings(
      storeId: _sslStoreIdController.text,
      storePassword: _sslStorePassController.text,
      isSandbox: _sslSandbox,
    );
    await _config.updateAiSettings(
      provider: _aiProvider,
      apiKey: _aiKeyController.text,
      model: _aiModelController.text,
    );
    if (!mounted) return;
    setState(() {
      _savedNotice = 'All API & Gateway settings saved!';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'API & Gateway Settings',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'BD Real OTP, SSLCommerz Sandbox & Free AI Key',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(CupertinoIcons.xmark_circle_fill),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (widget.initialSection == SettingsFocusSection.all ||
                widget.initialSection == SettingsFocusSection.otp) ...[
              _SectionTitle(
                icon: CupertinoIcons.chat_bubble_text_fill,
                tint: AppColors.gpCyanPrimary,
                title: '1. BD Real Number OTP Provider',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: OtpProviderMode.values.map((mode) {
                  final selected = _otpProvider == mode;
                  return ChoiceChip(
                    label: Text(mode.shortLabel),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      final prevMode = _otpProvider;
                      _otpProvider = mode;
                      if (mode != prevMode) {
                        final presetKey = _config.apiKeyForProvider(mode);
                        if (presetKey.isNotEmpty) {
                          _smsApiKeyController.text = presetKey;
                        } else if (_smsApiKeyController.text ==
                            _config.apiKeyForProvider(prevMode)) {
                          _smsApiKeyController.clear();
                        }
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                _otpProvider == OtpProviderMode.firebasePhone
                    ? 'Sends 6-digit SMS via Firebase Phone Auth to +880 numbers (enable Phone provider in Firebase Console).'
                    : (_otpProvider == OtpProviderMode.sandbox
                          ? 'Offline 4-digit test OTP (1234) for instant testing across all BD prefixes (013-019).'
                          : 'Enter your ${_otpProvider.displayName} API key/token to deliver real 6-digit SMS to GP, Robi, Airtel, Banglalink & Teletalk.'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (_otpProvider.requiresApiKey) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _smsApiKeyController,
                  decoration: InputDecoration(
                    labelText: _otpProvider == OtpProviderMode.greenWebSms
                        ? 'GreenWeb API Token'
                        : '${_otpProvider.shortLabel} API Key',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                if (_otpProvider == OtpProviderMode.bulkSmsBd) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _smsSenderIdController,
                    decoration: InputDecoration(
                      labelText: 'Sender ID (e.g. 8809617612992)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
            ],

            if (widget.initialSection == SettingsFocusSection.all ||
                widget.initialSection == SettingsFocusSection.payment) ...[
              _SectionTitle(
                icon: CupertinoIcons.creditcard_fill,
                tint: AppColors.gpGreenAccent,
                title: '2. SSLCommerz Payment Gateway',
              ),
              const SizedBox(height: 8),
              Text(
                'Free official sandbox defaults (testbox / qwerty) work immediately. Or paste your own Store ID from developer.sslcommerz.com.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _sslStoreIdController,
                      decoration: InputDecoration(
                        labelText: 'Store ID',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _sslStorePassController,
                      decoration: InputDecoration(
                        labelText: 'Store Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use SSLCommerz Sandbox Mode'),
                value: _sslSandbox,
                onChanged: (v) => setState(() => _sslSandbox = v),
              ),
              const SizedBox(height: 10),
            ],

            if (widget.initialSection == SettingsFocusSection.all ||
                widget.initialSection == SettingsFocusSection.ai) ...[
              _SectionTitle(
                icon: Icons.auto_awesome_rounded,
                tint: AppColors.walletPurpleAccent,
                title: '3. Free AI Chatbot API Key',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AiProviderMode.values.map((mode) {
                  final selected = _aiProvider == mode;
                  return ChoiceChip(
                    label: Text(mode.shortLabel),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _aiProvider = mode;
                        _aiModelController.text = mode.defaultModel;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                _aiProvider == AiProviderMode.gemini
                    ? 'Get a free Google Gemini API key at aistudio.google.com/apikey (no credit card needed).'
                    : (_aiProvider == AiProviderMode.groq
                          ? 'Get a free fast Groq API key at console.groq.com/keys.'
                          : (_aiProvider == AiProviderMode.openRouter
                                ? 'Get a free OpenRouter API key at openrouter.ai/keys for :free models.'
                                : 'Built-in Smart Agent executes MYGP tasks offline without any API key.')),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (_aiProvider.requiresApiKey) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _aiKeyController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: '${_aiProvider.shortLabel} API Key',
                    hintText: _aiProvider == AiProviderMode.gemini
                        ? 'AIza...'
                        : 'Paste your free API key',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _aiModelController,
                  decoration: InputDecoration(
                    labelText: 'Model Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
            ],

            if (_savedNotice != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.gpGreenAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _savedNotice!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.gpGreenAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _saveAll,
                    child: const Text('Save Settings'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.tint,
    required this.title,
  });

  final IconData icon;
  final Color tint;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: tint),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
