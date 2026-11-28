import 'package:flutter/material.dart';

class HighlightColors {
  HighlightColors._();

  static const List<Color> palette = [
    Color(0xFFFFEE58), // 0: Classic Sunlight Yellow
    Color(0xFF81C784), // 1: Fresh Mint Green
    Color(0xFF64B5F6), // 2: Soft Sky Blue
    Color(0xFFFF8A65), // 3: Warm Coral Rose
  ];

  static const List<String> labels = [
    'Yellow',
    'Green',
    'Blue',
    'Coral',
  ];

  static Color getColor(int index) {
    if (index < 0 || index >= palette.length) return palette[0];
    return palette[index];
  }
}

class HighlightModel {
  final String id;
  final String bookId;
  final int pageNumber;
  final String text;
  final int colorIndex;
  final String? note;
  final double normalizedY; // 0.0 to 1.0 vertical placement on page
  final DateTime createdAt;

  const HighlightModel({
    required this.id,
    required this.bookId,
    required this.pageNumber,
    required this.text,
    this.colorIndex = 0,
    this.note,
    this.normalizedY = 0.5,
    required this.createdAt,
  });

  Color get color => HighlightColors.getColor(colorIndex);

  HighlightModel copyWith({
    String? id,
    String? bookId,
    int? pageNumber,
    String? text,
    int? colorIndex,
    String? note,
    double? normalizedY,
    DateTime? createdAt,
  }) {
    return HighlightModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      pageNumber: pageNumber ?? this.pageNumber,
      text: text ?? this.text,
      colorIndex: colorIndex ?? this.colorIndex,
      note: note ?? this.note,
      normalizedY: normalizedY ?? this.normalizedY,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'pageNumber': pageNumber,
      'text': text,
      'colorIndex': colorIndex,
      'note': note,
      'normalizedY': normalizedY,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory HighlightModel.fromMap(Map<dynamic, dynamic> map) {
    return HighlightModel(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      pageNumber: (map['pageNumber'] as num?)?.toInt() ?? 1,
      text: map['text'] as String? ?? '',
      colorIndex: (map['colorIndex'] as num?)?.toInt() ?? 0,
      note: map['note'] as String?,
      normalizedY: (map['normalizedY'] as num?)?.toDouble() ?? 0.5,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
