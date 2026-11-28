import 'package:hive/hive.dart';

class BookModel {
  final String id;
  final String title;
  final String filePath;
  final String? coverPath;
  final int totalPages;
  final int lastReadPage;
  final DateTime lastOpenedAt;
  final DateTime createdAt;
  final int? fileSizeBytes;

  const BookModel({
    required this.id,
    required this.title,
    required this.filePath,
    this.coverPath,
    required this.totalPages,
    this.lastReadPage = 1,
    required this.lastOpenedAt,
    required this.createdAt,
    this.fileSizeBytes,
  });

  double get progress {
    if (totalPages <= 0) return 0.0;
    return (lastReadPage / totalPages).clamp(0.0, 1.0);
  }

  int get progressPercentage => (progress * 100).round();

  BookModel copyWith({
    String? id,
    String? title,
    String? filePath,
    String? coverPath,
    int? totalPages,
    int? lastReadPage,
    DateTime? lastOpenedAt,
    DateTime? createdAt,
    int? fileSizeBytes,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      coverPath: coverPath ?? this.coverPath,
      totalPages: totalPages ?? this.totalPages,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      createdAt: createdAt ?? this.createdAt,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'filePath': filePath,
      'coverPath': coverPath,
      'totalPages': totalPages,
      'lastReadPage': lastReadPage,
      'lastOpenedAt': lastOpenedAt.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'fileSizeBytes': fileSizeBytes,
    };
  }

  factory BookModel.fromMap(Map<dynamic, dynamic> map) {
    return BookModel(
      id: map['id'] as String,
      title: map['title'] as String,
      filePath: map['filePath'] as String,
      coverPath: map['coverPath'] as String?,
      totalPages: (map['totalPages'] as num?)?.toInt() ?? 1,
      lastReadPage: (map['lastReadPage'] as num?)?.toInt() ?? 1,
      lastOpenedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['lastOpenedAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
      fileSizeBytes: (map['fileSizeBytes'] as num?)?.toInt(),
    );
  }
}

/// Hive TypeAdapter for [BookModel]
class BookModelAdapter extends TypeAdapter<BookModel> {
  @override
  final int typeId = 0;

  @override
  BookModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BookModel(
      id: fields[0] as String,
      title: fields[1] as String,
      filePath: fields[2] as String,
      coverPath: fields[3] as String?,
      totalPages: (fields[4] as num?)?.toInt() ?? 1,
      lastReadPage: (fields[5] as num?)?.toInt() ?? 1,
      lastOpenedAt: DateTime.fromMillisecondsSinceEpoch(
        (fields[6] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (fields[7] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
      fileSizeBytes: (fields[8] as num?)?.toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, BookModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.coverPath)
      ..writeByte(4)
      ..write(obj.totalPages)
      ..writeByte(5)
      ..write(obj.lastReadPage)
      ..writeByte(6)
      ..write(obj.lastOpenedAt.millisecondsSinceEpoch)
      ..writeByte(7)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(8)
      ..write(obj.fileSizeBytes);
  }
}
