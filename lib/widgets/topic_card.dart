import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/topic.dart';

class TopicCard extends StatelessWidget {
  final Topic topic;
  final VoidCallback onTap;

  const TopicCard({Key? key, required this.topic, required this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.5)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Profile Picture, Nickname, Time
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: primaryColor.withOpacity(0.15),
                    child: Text(
                      topic.author.name.isNotEmpty
                          ? topic.author.name[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                          fontSize: 12, color: primaryColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    topic.author.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "• ${timeago.format(topic.createdAt, locale: 'pt_BR')}", // Assumes pt_BR is loaded
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Body: Title and content
              Text(
                topic.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (topic.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  children: topic.tags.map((tag) => Text(
                        tag,
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.primaryColor,
                            fontWeight: FontWeight.bold),
                      )).toList(),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                topic.content.replaceAll('\n', ' '),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              // Footer: Social Credit, Comments, Share
              Row(
                children: [
                  // Social Credit / Upvotes
                  Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          icon: const Icon(Icons.arrow_upward, size: 16),
                          onPressed: () {},
                          color: Colors.orange, // or primaryColor
                        ),
                        Text(
                          "${topic.upvotes - topic.downvotes}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          icon: const Icon(Icons.arrow_downward, size: 16),
                          onPressed: () {},
                          color: Colors.blueAccent, // or primaryColor
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Comments
                  Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.chat_bubble_outline, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              "${topic.repliesCount}",
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Share
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(8),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    onPressed: () {},
                    color: theme.colorScheme.onSurfaceVariant,
                    tooltip: 'Compartilhar',
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
