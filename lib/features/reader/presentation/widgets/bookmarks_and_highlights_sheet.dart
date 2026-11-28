import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/reader_theme.dart';
import '../../data/models/bookmark_model.dart';
import '../../data/models/highlight_model.dart';
import '../controllers/bookmarks_controller.dart';

class BookmarksAndHighlightsSheet extends ConsumerWidget {
  final String bookId;
  final ValueChanged<int> onJumpToPage;
  final ReaderThemeOption themeOption;

  const BookmarksAndHighlightsSheet({
    super.key,
    required this.bookId,
    required this.onJumpToPage,
    required this.themeOption,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookmarksControllerProvider(bookId));
    final controller = ref.read(bookmarksControllerProvider(bookId).notifier);
    final theme = themeOption;
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.78,
        decoration: BoxDecoration(
          color: theme.backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 90 : 35),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: theme.textColor.withAlpha(50),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header & Close
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.collections_bookmark_rounded, color: theme.textColor),
                  const SizedBox(width: 10),
                  Text(
                    'Bookmarks & Highlights',
                    style: TextStyle(
                      color: theme.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: theme.textColor),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Tabs
            TabBar(
              labelColor: theme.textColor,
              unselectedLabelColor: theme.textColor.withAlpha(120),
              indicatorColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
              tabs: [
                Tab(
                  icon: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bookmark_rounded, size: 18),
                      const SizedBox(width: 6),
                      Text('Bookmarks (${state.bookmarks.length})'),
                    ],
                  ),
                ),
                Tab(
                  icon: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.border_color_rounded, size: 18),
                      const SizedBox(width: 6),
                      Text('Highlights (${state.highlights.length})'),
                    ],
                  ),
                ),
              ],
            ),

            Divider(color: theme.textColor.withAlpha(30), height: 1),

            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  // --- TAB 1: BOOKMARKS ---
                  _buildBookmarksTab(context, state.bookmarks, controller, theme),

                  // --- TAB 2: HIGHLIGHTS & NOTES ---
                  _buildHighlightsTab(context, state.highlights, controller, theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarksTab(
    BuildContext context,
    List<BookmarkModel> bookmarks,
    BookmarksController controller,
    ReaderThemeOption theme,
  ) {
    if (bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border_rounded, size: 48, color: theme.textColor.withAlpha(80)),
              const SizedBox(height: 12),
              Text(
                'No Bookmarks Yet',
                style: TextStyle(color: theme.textColor, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap the bookmark ribbon icon in the top toolbar while reading to bookmark pages.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.textColor.withAlpha(140), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat.yMMMd().add_jm();

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: bookmarks.length,
      separatorBuilder: (context, index) => Divider(color: theme.textColor.withAlpha(20), height: 1),
      itemBuilder: (context, index) {
        final b = bookmarks[index];
        return Dismissible(
          key: Key('bookmark_${b.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red.withAlpha(200),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => controller.deleteBookmark(b.id),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.textColor.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'p. ${b.pageNumber}',
                style: TextStyle(
                  color: theme.textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              b.snippet,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.textColor,
                fontSize: 13.5,
                fontFamily: 'serif',
                height: 1.3,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                dateFormat.format(b.createdAt),
                style: TextStyle(color: theme.textColor.withAlpha(120), fontSize: 11),
              ),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: theme.textColor.withAlpha(80)),
            onTap: () {
              Navigator.of(context).pop();
              onJumpToPage(b.pageNumber);
            },
          ),
        );
      },
    );
  }

  Widget _buildHighlightsTab(
    BuildContext context,
    List<HighlightModel> highlights,
    BookmarksController controller,
    ReaderThemeOption theme,
  ) {
    if (highlights.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.border_color_outlined, size: 48, color: theme.textColor.withAlpha(80)),
              const SizedBox(height: 12),
              Text(
                'No Highlights Yet',
                style: TextStyle(color: theme.textColor, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                'Long-press on any page passage while reading to highlight in colors and attach notes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.textColor.withAlpha(140), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat.yMMMd().add_jm();

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: highlights.length,
      separatorBuilder: (context, index) => Divider(color: theme.textColor.withAlpha(20), height: 1),
      itemBuilder: (context, index) {
        final h = highlights[index];
        return Dismissible(
          key: Key('highlight_${h.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red.withAlpha(200),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => controller.deleteHighlight(h.id),
          child: InkWell(
            onTap: () {
              Navigator.of(context).pop();
              onJumpToPage(h.pageNumber);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Color Bar Indicator
                  Container(
                    width: 4,
                    height: 48,
                    decoration: BoxDecoration(
                      color: h.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: h.color.withAlpha(60),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Page ${h.pageNumber}',
                                style: TextStyle(
                                  color: theme.textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              dateFormat.format(h.createdAt),
                              style: TextStyle(color: theme.textColor.withAlpha(120), fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Highlighted passage text
                        Text(
                          '"${h.text}"',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: theme.textColor,
                            fontSize: 13.5,
                            fontFamily: 'serif',
                            height: 1.35,
                          ),
                        ),
                        // Note card if attached
                        if (h.note != null && h.note!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: theme.textColor.withAlpha(15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: theme.textColor.withAlpha(25)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.note_alt_outlined, size: 14, color: theme.textColor.withAlpha(160)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    h.note!,
                                    style: TextStyle(
                                      color: theme.textColor.withAlpha(220),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
