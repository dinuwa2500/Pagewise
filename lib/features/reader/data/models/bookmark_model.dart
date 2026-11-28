class BookmarkModel {
  final String id;
  final String bookId;
  final int pageNumber;
  final String snippet;
  final DateTime createdAt;

  const BookmarkModel({
    required this.id,
    required this.bookId,
    required this.pageNumber,
    required this.snippet,
    required this.createdAt,
  });

  BookmarkModel copyWith({
    String? id,
    String? bookId,
    int? pageNumber,
    String? snippet,
    DateTime? createdAt,
  }) {
    return BookmarkModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      pageNumber: pageNumber ?? this.pageNumber,
      snippet: snippet ?? this.snippet,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'pageNumber': pageNumber,
      'snippet': snippet,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory BookmarkModel.fromMap(Map<dynamic, dynamic> map) {
    return BookmarkModel(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      pageNumber: (map['pageNumber'] as num?)?.toInt() ?? 1,
      snippet: map['snippet'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
