import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Draft {
  final String id;
  final String title;
  final String content;
  final List<String> tags;

  Draft({required this.id, required this.title, required this.content, required this.tags});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags,
    };
  }

  factory Draft.fromMap(Map<String, dynamic> map) {
    return Draft(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      tags: List<String>.from(map['tags'] ?? []),
    );
  }
}

class DraftNotifier extends StateNotifier<List<Draft>> {
  DraftNotifier() : super([]) {
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final draftsJson = prefs.getStringList('drafts') ?? [];
    final drafts = draftsJson.map((d) => Draft.fromMap(json.decode(d))).toList();
    state = drafts;
  }

  Future<void> saveDraft(Draft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final index = state.indexWhere((d) => d.id == draft.id);
    List<Draft> updatedState = List.from(state);
    
    if (index >= 0) {
      updatedState[index] = draft;
    } else {
      updatedState.add(draft);
    }
    
    final draftsJson = updatedState.map((d) => json.encode(d.toMap())).toList();
    await prefs.setStringList('drafts', draftsJson);
    state = updatedState;
  }

  Future<void> deleteDraft(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<Draft> updatedState = state.where((d) => d.id != id).toList();
    final draftsJson = updatedState.map((d) => json.encode(d.toMap())).toList();
    await prefs.setStringList('drafts', draftsJson);
    state = updatedState;
  }
}

final draftsProvider = StateNotifierProvider<DraftNotifier, List<Draft>>((ref) {
  return DraftNotifier();
});
