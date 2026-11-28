import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FileUtils {
  FileUtils._();

  /// Gets the dedicated folder for storing imported PDFs.
  static Future<Directory> getBooksDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final booksDir = Directory(p.join(appDir.path, 'pagewise_books'));
    if (!await booksDir.exists()) {
      await booksDir.create(recursive: true);
    }
    return booksDir;
  }

  /// Gets the dedicated folder for storing cover thumbnails.
  static Future<Directory> getCoversDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final coversDir = Directory(p.join(appDir.path, 'pagewise_covers'));
    if (!await coversDir.exists()) {
      await coversDir.create(recursive: true);
    }
    return coversDir;
  }

  /// Extracts a human-friendly title from a file name or path.
  static String extractTitle(String filePathOrName) {
    final fileName = p.basenameWithoutExtension(filePathOrName);
    // Replace underscores, hyphens with spaces for a cleaner look
    final cleaned = fileName.replaceAll(RegExp(r'[_-]'), ' ').trim();
    if (cleaned.isEmpty) return 'Untitled Book';
    // Capitalize words
    return cleaned.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  /// Formats byte count to human-readable string (KB, MB, GB).
  static String formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }
}
