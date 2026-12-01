import 'package:material_ui/material_ui.dart';
import '../../models/notification_item.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.notifications,
    required this.onMarkRead,
    required this.onMarkAllRead,
    required this.onBack,
  });

  final List<NotificationItem> notifications;
  final ValueChanged<String> onMarkRead;
  final VoidCallback onMarkAllRead;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Notifications',
            subtitle: '$unreadCount unread alerts',
            onBack: onBack,
            actions: [
              if (unreadCount > 0)
                TextButton(
                  onPressed: onMarkAllRead,
                  child: const Text('Mark all'),
                ),
            ],
          ),
          Expanded(
            child: notifications.isEmpty
                ? Center(
                    child: Text(
                      'No notifications yet',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      return WalletSurfaceCard(
                        onTap: () => onMarkRead(item.id),
                        borderColor: item.isRead
                            ? scheme.outlineVariant.withValues(alpha: 0.6)
                            : AppColors.gpCyanPrimary.withValues(alpha: 0.5),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WalletIconBadge(
                              icon: Icons.notifications_rounded,
                              tint: item.isRead
                                  ? scheme.onSurfaceVariant
                                  : AppColors.gpCyanPrimary,
                              size: 42,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (!item.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.gpOrangeAccent,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.category}  |  ${item.timeText}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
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
