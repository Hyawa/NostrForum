import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/nostr_provider.dart';
import '../models/notification.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notificações', style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tudo'),
              Tab(text: 'Menções'),
              Tab(text: 'Mensagens'),
            ],
            indicatorWeight: 3,
          ),
        ),
        body: TabBarView(
          children: [
            _NotificationsList(filter: null),
            _NotificationsList(filter: NotificationType.mention),
            _NotificationsList(filter: NotificationType.dm),
          ],
        ),
      ),
    );
  }
}

class _NotificationsList extends ConsumerWidget {
  final NotificationType? filter;

  const _NotificationsList({Key? key, this.filter}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final theme = Theme.of(context);

    return notificationsAsync.when(
      data: (notifications) {
        final filtered = filter == null
            ? notifications
            : notifications.where((n) => n.type == filter).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none, size: 80, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.2)),
                const SizedBox(height: 16),
                const Text(
                  'Tudo silencioso por aqui... por enquanto!',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(notificationsProvider.notifier).loadNotifications(),
          child: ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = filtered[index];
              return _NotificationItem(notification: notification);
            },
          ),
        );
      },
      loading: () => const LoadingIndicator(),
      error: (err, stack) => ErrorMessage(message: err.toString()),
    );
  }
}

class _NotificationItem extends ConsumerWidget {
  final NostrNotification notification;

  const _NotificationItem({Key? key, required this.notification}) : super(key: key);

  IconData _getIcon() {
    switch (notification.type) {
      case NotificationType.reply:
        return Icons.chat_bubble;
      case NotificationType.upvote:
        return Icons.arrow_upward;
      case NotificationType.mention:
        return Icons.alternate_email;
      case NotificationType.dm:
        return Icons.mail;
      case NotificationType.repost:
        return Icons.repeat;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case NotificationType.reply:
        return Colors.blue;
      case NotificationType.upvote:
        return Colors.orange;
      case NotificationType.mention:
        return Colors.purple;
      case NotificationType.dm:
        return Colors.green;
      case NotificationType.repost:
        return Colors.teal;
    }
  }

  String _getNotificationText() {
    final name = notification.sender.name;
    switch (notification.type) {
      case NotificationType.reply:
        return '$name respondeu ao seu post:';
      case NotificationType.upvote:
        return '$name deu um Upvote no seu tópico';
      case NotificationType.mention:
        return '$name mencionou você:';
      case NotificationType.dm:
        return '$name enviou uma mensagem:';
      case NotificationType.repost:
        return '$name compartilhou seu post';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        ref.read(notificationsProvider.notifier).removeNotification(notification.id);
      },
      child: InkWell(
        onTap: () {
          ref.read(notificationsProvider.notifier).markAsRead(notification.id);
          if (notification.relatedEventId != null) {
            context.push('/topic/${notification.relatedEventId}');
          } else if (notification.type == NotificationType.dm) {
            // Future placeholder for DM screen
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Abrindo conversa privada...'))
            );
          }
        },
        child: Container(
          color: notification.isRead ? null : theme.colorScheme.primary.withOpacity(0.05),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon block
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getIconColor().withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(_getIcon(), size: 20, color: _getIconColor()),
              ),
              const SizedBox(width: 12),
              
              // Content block
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: theme.primaryColor.withOpacity(0.1),
                          child: Text(
                            notification.sender.name[0].toUpperCase(),
                            style: TextStyle(fontSize: 10, color: theme.primaryColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          notification.sender.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const Spacer(),
                        Text(
                          timeago.format(notification.createdAt, locale: 'pt_BR'),
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getNotificationText(),
                      style: const TextStyle(fontSize: 14),
                    ),
                    if (notification.message != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.message!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
