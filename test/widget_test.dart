import 'package:flutter_test/flutter_test.dart';
import 'package:nostr_forum/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: NostrForumApp(),
      ),
    );

    // Verify that we are on the login screen or home screen
    expect(find.byType(NostrForumApp), findsOneWidget);
  });
}
