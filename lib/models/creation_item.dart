import 'dart:convert';

class CreationItem {
  final String id;
  final String filePath;
  final String toolName;
  final DateTime createdAt;
  final bool isProCreation;

  const CreationItem({
    required this.id,
    required this.filePath,
    required this.toolName,
    required this.createdAt,
    required this.isProCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'filePath': filePath,
      'toolName': toolName,
      'createdAt': createdAt.toIso8601String(),
      'isProCreation': isProCreation,
    };
  }

  factory CreationItem.fromMap(Map<String, dynamic> map) {
    return CreationItem(
      id: map['id'] ?? '',
      filePath: map['filePath'] ?? '',
      toolName: map['toolName'] ?? 'AI Enhance',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      isProCreation: map['isProCreation'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory CreationItem.fromJson(String source) =>
      CreationItem.fromMap(json.decode(source) as Map<String, dynamic>);
}
