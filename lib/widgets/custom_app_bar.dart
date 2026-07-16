import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;

  const CustomAppBar({Key? key, this.onMenuPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return AppBar(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      titleSpacing: 0,
      elevation: 2,
      leading: Builder(
        builder: (context) {
          return IconButton(
            icon: const Icon(Icons.menu),
            onPressed: onMenuPressed ?? () {
              Scaffold.of(context).openDrawer();
            },
          );
        }
      ),
      title: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallScreen = constraints.maxWidth < 600;
          return Row(
            children: [
              if (!isSmallScreen) ...[
                InkWell(
                  onTap: () => context.go('/home'),
                  child: const Text(
                    'NostrForum',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Container(
                  height: 40,
                  margin: EdgeInsets.only(right: isSmallScreen ? 8 : 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const TextField(
                    style: TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Encontre de tudo',
                      hintStyle: TextStyle(color: Colors.white70, fontSize: 14),
                      prefixIcon: Icon(Icons.search, color: Colors.white70, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16), // Adjusted vertical padding 
                    ),
                  ),
                ),
              ),
            ],
          );
        }
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline),
          tooltip: 'Conversas',
          onPressed: () => context.push('/messages'),
        ),
        // On small screens, hide button and show only icon to save space
        MediaQuery.of(context).size.width > 400
          ? TextButton.icon(
              icon: const Icon(Icons.add, color: Colors.white, size: 20),
              label: const Text('Criar', style: TextStyle(color: Colors.white)),
              onPressed: () => context.push('/new-topic'),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            )
          : IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => context.push('/new-topic'),
            ),
        IconButton(
          icon: const Icon(Icons.notifications_none),
          tooltip: 'Notificações',
          onPressed: () => context.push('/notifications'),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0),
          child: CircleAvatar(
            radius: 16,
            child: Icon(Icons.person, size: 16),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
