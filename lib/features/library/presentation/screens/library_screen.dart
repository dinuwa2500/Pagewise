import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../reader/presentation/screens/reader_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../data/models/book_model.dart';
import '../controllers/library_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_library_view.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBook(BookModel book) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(book: book),
      ),
    ).then((_) {
      // Refresh reading progress on return
      ref.read(libraryControllerProvider.notifier).refreshBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final libraryState = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final books = libraryState.filteredBooks;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search books by title...',
                  border: InputBorder.none,
                ),
                onChanged: (val) => controller.setSearchQuery(val),
              )
            : Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.deepAmber : AppColors.leatherBrown,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.book_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Pagewise',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            tooltip: _isSearching ? 'Close Search' : 'Search Books',
            icon: Icon(_isSearching ? Icons.close : Icons.search_rounded),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                  controller.setSearchQuery('');
                  _isSearching = false;
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Content
          libraryState.books.isEmpty
              ? EmptyLibraryView(
                  onImport: () => controller.importBook(),
                )
              : books.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: isDark ? AppColors.textLightMuted : AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No books found matching "${libraryState.searchQuery}"',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark ? AppColors.textLightMuted : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => controller.refreshBooks(),
                      color: AppColors.leatherBrown,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Adaptive crossAxisCount based on screen width
                          final width = constraints.maxWidth;
                          final crossAxisCount = width > 900
                              ? 5
                              : width > 600
                                  ? 4
                                  : width > 400
                                      ? 2
                                      : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.60,
                            ),
                            itemCount: books.length,
                            itemBuilder: (context, index) {
                              final book = books[index];
                              return BookCard(
                                book: book,
                                onTap: () => _openBook(book),
                                onDelete: () => controller.deleteBook(book.id),
                                onRename: (newTitle) => controller.renameBook(book.id, newTitle),
                              );
                            },
                          );
                        },
                      ),
                    ),

          // Import Loading Indicator Overlay
          if (libraryState.isImporting)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.leatherBrown,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Importing PDF & Generating Cover...',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Crafting your book experience',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: libraryState.isImporting ? null : () => controller.importBook(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Book'),
      ),
    );
  }
}
