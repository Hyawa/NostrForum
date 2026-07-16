import '../models/user_profile.dart';
import '../models/notification.dart';
import '../models/topic.dart';
import '../models/reply.dart';
import '../models/chat.dart';

/// TODO: Replace this mock implementation with a real Nostr client.
/// Consider using packages like `nostr_tools` or `nostr_sdk_flutter`.
class NostrServiceMock {
  final List<Topic> _mockTopics = [
    Topic(
      id: "event_1",
      title: "Como começar com Nostr?",
      content:
          "Alguém pode me dar um resumo de como iniciar o desenvolvimento com o protocolo Nostr?",
      author: UserProfile(
          pubkey: "pubkey_1", name: "Alice", about: "Dev learning Nostr"),
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      repliesCount: 3,
      tags: ["#noticias", "#tecnologia"],
      upvotes: 42,
      downvotes: 5,
    ),
    Topic(
      id: "event_2",
      title: "Melhores relays para desenvolvedores",
      content: "Quais relays vocês recomendam para testar aplicativos cliente?",
      author: UserProfile(
          pubkey: "pubkey_2", name: "Bob", about: "Satoshi is alive"),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      repliesCount: 1,
      tags: ["#memes", "#flutter"],
      upvotes: 15,
      downvotes: 2,
    ),
  ];

  final List<Reply> _mockReplies = [
    Reply(
      id: "reply_1",
      content:
          "Eu recomendo usar as bibliotecas nostr-tools (JS) ou rust-nostr para backend!",
      author: UserProfile(pubkey: "pubkey_3", name: "Charlie"),
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      topicId: "event_1",
      upvotes: 10,
    ),
    Reply(
      id: "reply_1_1",
      content: "Concordo! rust-nostr é muito performático.",
      author: UserProfile(pubkey: "pubkey_2", name: "Bob"),
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      topicId: "event_1",
      parentId: "reply_1",
      upvotes: 5,
    ),
    Reply(
      id: "reply_2",
      content: "O relay `wss://relay.damus.io` costuma ser bem confiável.",
      author: UserProfile(pubkey: "pubkey_4", name: "Dave"),
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      topicId: "event_2",
      upvotes: 8,
    ),
  ];

  final List<ChatMessage> _mockMessages = [
    ChatMessage(
      id: "m1",
      senderPubkey: "p1",
      receiverPubkey: "my_current_pubkey_12345",
      content: "Olá! Como está indo o desenvolvimento do fórum?",
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: false,
    ),
    ChatMessage(
      id: "m2",
      senderPubkey: "my_current_pubkey_12345",
      receiverPubkey: "p1",
      content: "Está indo bem, estou trabalhando nas DMs agora!",
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: true,
    ),
    ChatMessage(
      id: "m3",
      senderPubkey: "p2",
      receiverPubkey: "my_current_pubkey_12345",
      content: "Você viu o novo NIP-44?",
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      isRead: false,
    ),
  ];

  UserProfile _currentUser = UserProfile(
    pubkey: "my_current_pubkey_12345",
    name: "Me (Mocked)",
    about: "Entusiasta de tecnologia e Nostr.",
    picture: "https://api.dicebear.com/7.x/avataaars/svg?seed=Me",
    banner: "https://images.unsplash.com/photo-1579546929518-9e396f3cc809",
    gender: "Homem",
  );

  /// Simulate fetching topics for the main forum list
  Future<List<Topic>> fetchTopics() async {
    await Future.delayed(const Duration(seconds: 1));
    return List.unmodifiable(_mockTopics);
  }

  /// Simulate fetching a single topic
  Future<Topic> fetchTopic(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockTopics.firstWhere(
      (topic) => topic.id == id,
      orElse: () => throw Exception('Topic not found'),
    );
  }

  /// Simulate fetching replies for a specific topic (kind 1 replying to kind 1 or e tags)
  Future<List<Reply>> fetchReplies(String topicId) async {
    await Future.delayed(const Duration(seconds: 1));
    return _mockReplies.where((r) => r.topicId == topicId).toList();
  }

  /// Simulate publishing a new topic (kind 1 event without e-tags for other posts)
  Future<void> publishTopic(String title, String content) async {
    await Future.delayed(const Duration(seconds: 1));
    final newTopic = Topic(
      id: "mock_event_${DateTime.now().millisecondsSinceEpoch}",
      title: title,
      content: content,
      author: _currentUser,
      createdAt: DateTime.now(),
      repliesCount: 0,
      tags: [],
      upvotes: 0,
      downvotes: 0,
    );
    _mockTopics.insert(0, newTopic);
  }

  /// Simulate publishing a reply to an existing topic (kind 1 event with e-tag of original topic)
  Future<void> publishReply(String topicId, String content, {String? parentId}) async {
    await Future.delayed(const Duration(seconds: 1));
    final newReply = Reply(
      id: "mock_reply_${DateTime.now().millisecondsSinceEpoch}",
      content: content,
      author: _currentUser,
      createdAt: DateTime.now(),
      topicId: topicId,
      parentId: parentId,
      upvotes: 0,
      downvotes: 0,
    );
    _mockReplies.add(newReply);

    // Update reply count for consistency
    final topicIndex = _mockTopics.indexWhere((t) => t.id == topicId);
    if (topicIndex >= 0) {
      final oldTopic = _mockTopics[topicIndex];
      _mockTopics[topicIndex] = Topic(
        id: oldTopic.id,
        title: oldTopic.title,
        content: oldTopic.content,
        author: oldTopic.author,
        createdAt: oldTopic.createdAt,
        repliesCount: oldTopic.repliesCount + 1,
        tags: oldTopic.tags,
        upvotes: oldTopic.upvotes,
        downvotes: oldTopic.downvotes,
      );
    }
  }

  /// NEW: DM Methods
  Future<List<Conversation>> fetchConversations() async {
    await Future.delayed(const Duration(milliseconds: 600));
    // Group messages by conversation partner
    final Map<String, List<ChatMessage>> grouped = {};
    for (var m in _mockMessages) {
      final partner = m.senderPubkey == _currentUser.pubkey ? m.receiverPubkey : m.senderPubkey;
      grouped.putIfAbsent(partner, () => []).add(m);
    }

    List<Conversation> conversations = [];
    for (var partnerPubkey in grouped.keys) {
      final messages = grouped[partnerPubkey]!;
      messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final lastMsg = messages.first;
      final unread = messages.where((m) => m.receiverPubkey == _currentUser.pubkey && !m.isRead).length;
      
      // Mock user for the partner
      final partnerUser = partnerPubkey == "p1" ? UserProfile(pubkey: "p1", name: "Alice") : UserProfile(pubkey: "p2", name: "Bob");
      
      conversations.add(Conversation(
        otherUser: partnerUser,
        lastMessage: lastMsg,
        unreadCount: unread,
      ));
    }
    return conversations;
  }

  Future<List<ChatMessage>> fetchMessages(String otherPubkey) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockMessages.where((m) => 
      (m.senderPubkey == _currentUser.pubkey && m.receiverPubkey == otherPubkey) ||
      (m.senderPubkey == otherPubkey && m.receiverPubkey == _currentUser.pubkey)
    ).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> sendMessage(String receiverPubkey, String content) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newMsg = ChatMessage(
      id: "mock_msg_${DateTime.now().millisecondsSinceEpoch}",
      senderPubkey: _currentUser.pubkey,
      receiverPubkey: receiverPubkey,
      content: content,
      createdAt: DateTime.now(),
      isRead: true,
    );
    _mockMessages.add(newMsg);
  }

  /// NEW: Fetch notifications for the current user
  Future<List<NostrNotification>> fetchNotifications() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final now = DateTime.now();
    
    return [
      NostrNotification(
        id: "n1",
        type: NotificationType.reply,
        sender: UserProfile(pubkey: "p1", name: "Alice"),
        message: "Concordo plenamente! O protocolo é incrível.",
        relatedEventId: "event_1",
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      NostrNotification(
        id: "n2",
        type: NotificationType.upvote,
        sender: UserProfile(pubkey: "p2", name: "Bob"),
        message: "deu um Upvote no seu tópico #nostr",
        relatedEventId: "event_1",
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      NostrNotification(
        id: "n3",
        type: NotificationType.mention,
        sender: UserProfile(pubkey: "p3", name: "Charlie"),
        message: "citou você em um comentário: '@Me_Mocked veja isso!'",
        relatedEventId: "event_2",
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      NostrNotification(
        id: "n4",
        type: NotificationType.dm,
        sender: UserProfile(pubkey: "p1", name: "Alice"),
        message: "Olá! Como está indo o desenvolvimento do fórum?",
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      NostrNotification(
        id: "n5",
        type: NotificationType.repost,
        sender: UserProfile(pubkey: "p4", name: "Dave"),
        message: "compartilhou seu post sobre #flutter",
        relatedEventId: "event_2",
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }

  /// Simulate fetching a generic user profile (kind 0 event)
  Future<UserProfile> fetchUserProfile(String pubkey) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (pubkey == _currentUser.pubkey) return _currentUser;
    return UserProfile(pubkey: pubkey, name: "Mock User $pubkey");
  }

  /// NEW: Update user profile
  Future<void> updateUserProfile(UserProfile profile) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = profile;
  }

  /// NEW: Fetch topics by user
  Future<List<Topic>> fetchUserTopics(String pubkey) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockTopics.where((t) => t.author.pubkey == pubkey).toList();
  }

  /// NEW: Fetch trending tags
  Future<List<String>> fetchTrendingTags() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ["#politica", "#bitcoin", "#carros", "#flutter", "#nostr", "#jogos", "#news", "#musica"];
  }

  /// NEW: Fetch trending posts/topics (compact feed for discovery)
  Future<List<Topic>> fetchTrendingPosts() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Sort by interaction count (for mock, just return some interesting ones)
    final sorted = List<Topic>.from(_mockTopics);
    sorted.sort((a, b) => (b.upvotes + b.repliesCount).compareTo(a.upvotes + a.repliesCount));
    return sorted;
  }

  /// NEW: Multi-criteria search
  Future<List<Topic>> searchTopics(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final lowerQuery = query.toLowerCase();
    
    if (query.startsWith('#')) {
      return _mockTopics.where((t) => 
        t.tags.any((tag) => tag.toLowerCase() == lowerQuery)
      ).toList();
    }

    return _mockTopics.where((t) => 
      t.title.toLowerCase().contains(lowerQuery) || 
      t.content.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  Future<List<UserProfile>> searchUsers(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final lowerQuery = query.toLowerCase();
    // Simple mock search for users
    final mockUsers = [
      _currentUser,
      UserProfile(pubkey: "u1", name: "Alice", about: "Designer"),
      UserProfile(pubkey: "u2", name: "Bob", about: "Developer"),
      UserProfile(pubkey: "u3", name: "Charlie", about: "Bitcoin Expert"),
    ];
    return mockUsers.where((u) => u.name.toLowerCase().contains(lowerQuery)).toList();
  }

  /// Simulate Login/Key Generation
  Future<bool> login(String privateKey) async {
    await Future.delayed(const Duration(seconds: 1));
    // Here you would derive pubkey from private key via real SDK
    return true;
  }
}
