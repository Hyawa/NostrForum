import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/reply.dart';
import 'markdown_renderer.dart';

class ReplyTile extends StatelessWidget {
  final Reply reply;

  const ReplyTile({Key? key, required this.reply}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            child: Text(
              reply.author.name.isNotEmpty
                  ? reply.author.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      reply.author.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      timeago.format(reply.createdAt, locale: 'pt_BR'),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                MarkdownRenderer(content: reply.content),
                const Divider(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
