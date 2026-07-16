import 'package:flutter/material.dart';

class LeftSidebar extends StatelessWidget {
  const LeftSidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Theme.of(context).colorScheme.surface,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _buildCategory(context, 'INFORMAÇÕES', [
            _buildChannel(context, 'regras', Icons.rule),
            _buildChannel(context, 'anuncios', Icons.announcement, unread: 3),
          ]),
          _buildCategory(context, 'TEMAS', [
            _buildChannel(context, 'noticias', Icons.newspaper),
            _buildChannel(context, 'politica', Icons.account_balance),
            _buildChannel(context, 'memes', Icons.emoji_emotions, unread: 1),
            _buildChannel(context, 'tecnologia', Icons.computer),
          ]),
          _buildCategory(context, 'COMUNIDADES', [
            _buildChannel(context, 'flutter', Icons.flutter_dash),
            _buildChannel(context, 'rust', Icons.settings),
            _buildChannel(context, 'nostr', Icons.blur_on),
          ]),
        ],
      ),
    );
  }

  Widget _buildCategory(BuildContext context, String title, List<Widget> channels) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        children: channels,
      ),
    );
  }

  Widget _buildChannel(BuildContext context, String name, IconData icon, {int unread = 0}) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 32, right: 16), // Indentation
      leading: Icon(icon, size: 20, color: unread > 0 ? theme.primaryColor : theme.colorScheme.onSurfaceVariant),
      title: Text(
        '# $name',
        style: TextStyle(
          color: unread > 0 ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
          fontWeight: unread > 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: unread > 0
          ? Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
              ),
              child: Text(
                unread.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      onTap: () {
        // Here we could update navigation state
      },
    );
  }
}
