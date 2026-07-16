import 'user_profile.dart';

class Reply {
  final String id;
  final String content;
  final UserProfile author;
  final DateTime createdAt;
  final String topicId; // The event id this replies to
  final String? parentId; // For nested replies
  final int upvotes;
  final int downvotes;

  Reply({
    required this.id,
    required this.content,
    required this.author,
    required this.createdAt,
    required this.topicId,
    this.parentId,
    this.upvotes = 0,
    this.downvotes = 0,
  });
}
