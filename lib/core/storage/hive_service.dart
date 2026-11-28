import 'package:hive_flutter/hive_flutter.dart';
import '../../features/library/data/models/book_model.dart';

class HiveService {
  HiveService._();

  static const String booksBoxName = 'pagewise_books';
  static const String settingsBoxName = 'pagewise_settings';
  static const String bookmarksBoxName = 'pagewise_bookmarks';
  static const String highlightsBoxName = 'pagewise_highlights';
  static const String rulersBoxName = 'pagewise_rulers';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register BookModel adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(BookModelAdapter());
    }

    // Open boxes
    await Hive.openBox<BookModel>(booksBoxName);
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(bookmarksBoxName);
    await Hive.openBox(highlightsBoxName);
    await Hive.openBox(rulersBoxName);
  }

  static Box<BookModel> get booksBox => Hive.box<BookModel>(booksBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);
  static Box get bookmarksBox => Hive.box(bookmarksBoxName);
  static Box get highlightsBox => Hive.box(highlightsBoxName);
  static Box get rulersBox => Hive.box(rulersBoxName);
}
