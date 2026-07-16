import 'user_profile.dart';

class Topic {
  final String id;
  final String title;
  final String content;
  final UserProfile author;
  final DateTime createdAt;
  final int repliesCount;
  final List<String> tags;
  final int upvotes;
  final int downvotes;

  Topic({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.createdAt,
    this.repliesCount = 0,
    this.tags = const [],
    this.upvotes = 0,
    this.downvotes = 0,
  });
}
