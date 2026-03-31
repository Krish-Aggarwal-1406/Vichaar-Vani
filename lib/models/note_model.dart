import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  final String id;
  final String rawText;
  final String refinedText;
  final DateTime createdAt;
  final String userId;

  Note({
    required this.id,
    required this.rawText,
    required this.refinedText,
    required this.createdAt,
    required this.userId,
  });

  factory Note.fromMap(Map<String, dynamic> map, String docId) {
    return Note(
      id: docId,
      rawText: map['rawText'] ?? '',
      refinedText: map['refinedText'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      userId: map['userId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rawText': rawText,
      'refinedText': refinedText,
      'createdAt': createdAt,
      'userId': userId,
    };
  }

  Note copyWith({
    String? id,
    String? rawText,
    String? refinedText,
    DateTime? createdAt,
    String? userId,
  }) {
    return Note(
      id: id ?? this.id,
      rawText: rawText ?? this.rawText,
      refinedText: refinedText ?? this.refinedText,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
    );
  }
}