import 'dart:convert';

class VaultNote {
  final String id;
  final String title;
  final String content;
  final DateTime updatedAt;

  const VaultNote({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory VaultNote.fromMap(Map<String, dynamic> map) {
    return VaultNote(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory VaultNote.fromJson(String source) =>
      VaultNote.fromMap(jsonDecode(source) as Map<String, dynamic>);
}