import 'package:material_ui/material_ui.dart';
import '../../models/vas_service.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class VasServicesScreen extends StatelessWidget {
  const VasServicesScreen({
    super.key,
    required this.services,
    required this.onToggleService,
    required this.onBack,
  });

  final List<VasService> services;
  final ValueChanged<String> onToggleService;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Value Added Services',
            subtitle: 'Manage caller tunes & active subscriptions',
            onBack: onBack,
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: services.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final service = services[index];
                return WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: service.isActive
                                          ? AppColors.gpGreenAccent
                                              .withValues(alpha: 0.14)
                                          : scheme.surfaceContainerHighest,
                                    ),
                                    child: Text(
                                      service.isActive ? 'Active' : 'Inactive',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: service.isActive
                                            ? AppColors.gpGreenAccent
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    service.category,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                service.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                service.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                service.priceText,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gpCyanPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Switch(
                        value: service.isActive,
                        onChanged: (_) => onToggleService(service.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
