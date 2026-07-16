import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/nostr_provider.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mensagens', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: conversationsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 80, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text('Nenhuma conversa ainda.', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Inicie um novo chat clicando no botão abaixo.'),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final conv = conversations[index];
              return ListTile(
                leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.primaryColor.withOpacity(0.1),
                  child: Text(
                    conv.otherUser.name[0].toUpperCase(),
                    style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        conv.otherUser.name,
                        style: TextStyle(
                          fontWeight: conv.unreadCount > 0 ? FontWeight.bold : FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      timeago.format(conv.lastMessage.createdAt, locale: 'pt_BR', allowFromNow: true),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          conv.lastMessage.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: conv.unreadCount > 0 ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                            fontWeight: conv.unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (conv.unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            conv.unreadCount.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                ),
                onTap: () => context.push('/chat/${conv.otherUser.pubkey}'),
              );
            },
          );
        },
        loading: () => const LoadingIndicator(),
        error: (err, stack) => ErrorMessage(message: err.toString()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Placeholder for starting new conversation
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Funcionalidade de nova conversa em breve!'))
          );
        },
        child: const Icon(Icons.add_comment),
      ),
    );
  }
}
