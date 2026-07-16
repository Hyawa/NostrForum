import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/topic.dart';
import '../models/reply.dart';
import '../models/user_profile.dart';
import '../models/notification.dart';
import '../models/chat.dart';
import '../services/nostr_service_mock.dart';

// Provider that creates our service instance
final nostrServiceProvider = Provider<NostrServiceMock>((ref) {
  return NostrServiceMock();
});

// A future provider to fetch a list of topics
final topicsProvider = FutureProvider.autoDispose<List<Topic>>((ref) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchTopics();
});

// A family future provider to fetch a specific topic by id
final topicProvider =
    FutureProvider.autoDispose.family<Topic, String>((ref, id) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchTopic(id);
});

// A family future provider to fetch replies for a specific topic
final repliesProvider = FutureProvider.autoDispose
    .family<List<Reply>, String>((ref, topicId) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchReplies(topicId);
});

// Current user profile provider
final currentUserProvider = FutureProvider<UserProfile>((ref) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchUserProfile("my_current_pubkey_12345");
});

// Discovery Providers
final trendingTagsProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchTrendingTags();
});

final trendingPostsProvider = FutureProvider.autoDispose<List<Topic>>((ref) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchTrendingPosts();
});

// Search Providers
final searchQueryProvider = StateProvider<String>((ref) => "");

final searchResultsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return {"topics": <Topic>[], "users": <UserProfile>[], "tags": <String>[]};

  // Implement debouncing
  await Future.delayed(const Duration(milliseconds: 500));

  final service = ref.watch(nostrServiceProvider);
  
  final topics = await service.searchTopics(query);
  final users = await service.searchUsers(query);
  final allTags = await service.fetchTrendingTags();
  final matchingTags = allTags.where((tag) => tag.toLowerCase().contains(query.toLowerCase())).toList();

  return {
    "topics": topics,
    "users": users,
    "tags": matchingTags,
  };
});

// Notifications Provider
class NotificationsNotifier extends StateNotifier<AsyncValue<List<NostrNotification>>> {
  final NostrServiceMock service;
  
  NotificationsNotifier(this.service) : super(const AsyncValue.loading()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final notifications = await service.fetchNotifications();
      state = AsyncValue.data(notifications);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void markAsRead(String id) {
    state.whenData((list) {
      state = AsyncValue.data(list.map((n) => n.id == id ? NostrNotification(
        id: n.id,
        type: n.type,
        sender: n.sender,
        message: n.message,
        relatedEventId: n.relatedEventId,
        createdAt: n.createdAt,
        isRead: true,
      ) : n).toList());
    });
  }

  void removeNotification(String id) {
    state.whenData((list) {
      state = AsyncValue.data(list.where((n) => n.id != id).toList());
    });
  }
}

final notificationsProvider = StateNotifierProvider.autoDispose<NotificationsNotifier, AsyncValue<List<NostrNotification>>>((ref) {
  final service = ref.watch(nostrServiceProvider);
  return NotificationsNotifier(service);
});

// DM Providers
final conversationsProvider = FutureProvider.autoDispose<List<Conversation>>((ref) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchConversations();
});

final messagesProvider = FutureProvider.autoDispose.family<List<ChatMessage>, String>((ref, otherPubkey) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchMessages(otherPubkey);
});

// User Activity Provider
final userTopicsProvider = FutureProvider.autoDispose.family<List<Topic>, String>((ref, pubkey) async {
  final service = ref.watch(nostrServiceProvider);
  return service.fetchUserTopics(pubkey);
});

