import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'utils/router.dart';
import 'utils/theme.dart';
import 'package:timeago/timeago.dart' as timeago;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Custom timeago localized messages for Portuguese (Brazil)
  timeago.setLocaleMessages('pt_BR', timeago.PtBrMessages());

  runApp(
    // ProviderScope is required by Riverpod to store state
    const ProviderScope(
      child: NostrForumApp(),
    ),
  );
}

class NostrForumApp extends StatelessWidget {
  const NostrForumApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NostrForum',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Uses system theme (light/dark)
      routerConfig: router,
    );
  }
}
