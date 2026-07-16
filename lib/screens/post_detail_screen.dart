import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/nostr_provider.dart';
import '../models/topic.dart';
import '../models/reply.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';
import '../widgets/markdown_renderer.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final String topicId;
  const PostDetailScreen({Key? key, required this.topicId}) : super(key: key);

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  void _submitComment({String? parentId}) async {
    if (_commentController.text.trim().isEmpty) return;

    setState(() => _isSubmitting = true);
    final service = ref.read(nostrServiceProvider);

    try {
      await service.publishReply(widget.topicId, _commentController.text, parentId: parentId);
      _commentController.clear();
      ref.invalidate(repliesProvider(widget.topicId));
      ref.invalidate(topicProvider(widget.topicId));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Comentário publicado!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topicAsync = ref.watch(topicProvider(widget.topicId));
    final repliesAsync = ref.watch(repliesProvider(widget.topicId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        elevation: 0,
      ),
      body: topicAsync.when(
        data: (topic) => Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(topicProvider(widget.topicId));
                  ref.invalidate(repliesProvider(widget.topicId));
                },
                child: ListView(
                  children: [
                    _buildPostHeader(topic, theme),
                    _buildPostContent(topic, theme),
                    _buildInteractionsRow(topic, theme),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text(
                        'COMENTÁRIOS',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    repliesAsync.when(
                      data: (replies) {
                        // Build threaded comments
                        final rootReplies = replies.where((r) => r.parentId == null).toList();
                        return Column(
                          children: rootReplies.map((reply) => _CommentThread(
                            reply: reply,
                            allReplies: replies,
                            depth: 0,
                            onReply: (parentId) {
                              _showCommentSheet(parentId: parentId);
                            },
                          )).toList(),
                        );
                      },
                      loading: () => const LoadingIndicator(),
                      error: (err, stack) => ErrorMessage(message: err.toString()),
                    ),
                    const SizedBox(height: 100), // Space for bottom input
                  ],
                ),
              ),
            ),
            _buildBottomBar(theme),
          ],
        ),
        loading: () => const LoadingIndicator(),
        error: (err, stack) => ErrorMessage(message: err.toString()),
      ),
    );
  }

  Widget _buildPostHeader(Topic topic, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: theme.primaryColor.withOpacity(0.1),
            child: Text(
              topic.author.name.isNotEmpty ? topic.author.name[0].toUpperCase() : '?',
              style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      topic.author.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeago.format(topic.createdAt, locale: 'pt_BR'),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                if (topic.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Wrap(
                      spacing: 8,
                      children: topic.tags.map((tag) => Text(
                        tag,
                        style: TextStyle(color: theme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                      )).toList(),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildPostContent(Topic topic, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            topic.title,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          MarkdownRenderer(content: topic.content),
        ],
      ),
    );
  }

  Widget _buildInteractionsRow(Topic topic, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_upward, size: 20),
                  onPressed: () {},
                  color: Colors.orange,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                Text(
                  '${topic.upvotes - topic.downvotes}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_downward, size: 20),
                  onPressed: () {},
                  color: Colors.blueAccent,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _buildActionButton(Icons.chat_bubble_outline, topic.repliesCount.toString(), theme),
          const SizedBox(width: 16),
          _buildActionButton(Icons.share_outlined, 'Partilhar', theme),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        child: InkWell(
          onTap: () => _showCommentSheet(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  'Adicione um comentário...',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCommentSheet({String? parentId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _commentController,
                autofocus: true,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: parentId == null ? 'Escreva um comentário...' : 'Responda ao comentário...',
                  border: InputBorder.none,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      _submitComment(parentId: parentId);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Comentar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentThread extends StatelessWidget {
  final Reply reply;
  final List<Reply> allReplies;
  final int depth;
  final Function(String) onReply;

  const _CommentThread({
    required this.reply,
    required this.allReplies,
    required this.depth,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final children = allReplies.where((r) => r.parentId == reply.id).toList();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 16.0 + (depth * 16.0), right: 16, top: 12, bottom: 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (depth > 0)
                  Container(
                    width: 2,
                    color: theme.dividerColor,
                    margin: const EdgeInsets.only(right: 12),
                  ),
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
                              reply.author.name.isNotEmpty ? reply.author.name[0].toUpperCase() : '?',
                              style: TextStyle(fontSize: 10, color: theme.primaryColor, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            reply.author.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            timeago.format(reply.createdAt, locale: 'pt_BR'),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(reply.content),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildMiniVote(reply.upvotes - reply.downvotes, theme),
                          const SizedBox(width: 16),
                          InkWell(
                            onTap: () => onReply(reply.id),
                            child: Row(
                              children: [
                                const Icon(Icons.reply, size: 14),
                                const SizedBox(width: 4),
                                Text('Responder', style: theme.textTheme.labelMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ...children.map((child) => _CommentThread(
          reply: child,
          allReplies: allReplies,
          depth: depth + 1,
          onReply: onReply,
        )).toList(),
      ],
    );
  }

  Widget _buildMiniVote(int score, ThemeData theme) {
    return Row(
      children: [
        const Icon(Icons.arrow_upward, size: 16, color: Colors.orange),
        const SizedBox(width: 4),
        Text(score.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(width: 4),
        const Icon(Icons.arrow_downward, size: 16, color: Colors.blueAccent),
      ],
    );
  }
}
