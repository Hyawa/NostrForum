import 'user_profile.dart';

enum NotificationType { reply, upvote, mention, dm, repost }

class NostrNotification {
  final String id;
  final NotificationType type;
  final UserProfile sender;
  final String? message; // Snippet or content
  final String? relatedEventId; // The post or comment ID
  final DateTime createdAt;
  bool isRead;

  NostrNotification({
    required this.id,
    required this.type,
    required this.sender,
    this.message,
    this.relatedEventId,
    required this.createdAt,
    this.isRead = false,
  });
}
