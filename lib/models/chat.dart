import 'user_profile.dart';

class ChatMessage {
  final String id;
  final String senderPubkey;
  final String receiverPubkey;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderPubkey,
    required this.receiverPubkey,
    required this.content,
    required this.createdAt,
    this.isRead = false,
  });
}

class Conversation {
  final UserProfile otherUser;
  final ChatMessage lastMessage;
  final int unreadCount;

  Conversation({
    required this.otherUser,
    required this.lastMessage,
    this.unreadCount = 0,
  });
}
