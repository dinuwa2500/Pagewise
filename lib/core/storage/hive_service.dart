import 'package:hive_flutter/hive_flutter.dart';
import '../../features/library/data/models/book_model.dart';

class HiveService {
  HiveService._();

  static const String booksBoxName = 'pagewise_books';
  static const String settingsBoxName = 'pagewise_settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register BookModel adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(BookModelAdapter());
    }

    // Open boxes
    await Hive.openBox<BookModel>(booksBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box<BookModel> get booksBox => Hive.box<BookModel>(booksBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);
}
