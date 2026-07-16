class NostrEvent {
  final String id;
  final String pubkey;
  final int kind;
  final String content;
  final List<List<String>> tags;
  final DateTime createdAt;
  final String sig;

  NostrEvent({
    required this.id,
    required this.pubkey,
    required this.kind,
    required this.content,
    required this.tags,
    required this.createdAt,
    required this.sig,
  });

  factory NostrEvent.fromJson(Map<String, dynamic> json) {
    return NostrEvent(
      id: json['id'],
      pubkey: json['pubkey'],
      kind: json['kind'],
      content: json['content'],
      tags: List<List<String>>.from(
          json['tags'].map((t) => List<String>.from(t))),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] * 1000),
      sig: json['sig'],
    );
  }
}
