import 'package:flutter/material.dart';
import '../../../../core/theme/reader_theme.dart';

class ReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isVisible;
  final VoidCallback onBack;
  final VoidCallback onOpenToc;
  final VoidCallback onOpenJumpToPage;
  final VoidCallback onOpenThemeSelector;
  final bool isCurrentPageBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpenBookmarksAndHighlights;
  final bool isRulerEnabled;
  final VoidCallback onToggleRuler;
  final ReaderThemeOption themeOption;

  const ReaderAppBar({
    super.key,
    required this.title,
    required this.isVisible,
    required this.onBack,
    required this.onOpenToc,
    required this.onOpenJumpToPage,
    required this.onOpenThemeSelector,
    required this.isCurrentPageBookmarked,
    required this.onToggleBookmark,
    required this.onOpenBookmarksAndHighlights,
    required this.isRulerEnabled,
    required this.onToggleRuler,
    required this.themeOption,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: isVisible ? Offset.zero : const Offset(0, -1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            color: themeOption.toolbarColor.withAlpha(245),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: kToolbarHeight,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_rounded, color: themeOption.toolbarTextColor),
                    tooltip: 'Back to Library',
                    onPressed: onBack,
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: themeOption.toolbarTextColor,
                        fontFamily: 'serif',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Reading Ruler Toggle Button
                  IconButton(
                    icon: Icon(
                      isRulerEnabled ? Icons.straighten_rounded : Icons.straighten_outlined,
                      color: isRulerEnabled
                          ? (themeOption.brightness == Brightness.dark ? Colors.amber : const Color(0xFFC67D26))
                          : themeOption.toolbarTextColor,
                    ),
                    tooltip: isRulerEnabled ? 'Hide Reading Ruler' : 'Show Reading Ruler',
                    onPressed: onToggleRuler,
                  ),
                  // Bookmark Toggle Button
                  IconButton(
                    icon: Icon(
                      isCurrentPageBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isCurrentPageBookmarked
                          ? const Color(0xFFC67D26)
                          : themeOption.toolbarTextColor,
                    ),
                    tooltip: isCurrentPageBookmarked ? 'Remove Bookmark' : 'Bookmark Page',
                    onPressed: onToggleBookmark,
                  ),
                  // Bookmarks & Highlights Sheet Button
                  IconButton(
                    icon: Icon(Icons.collections_bookmark_outlined, color: themeOption.toolbarTextColor),
                    tooltip: 'Bookmarks & Highlights',
                    onPressed: onOpenBookmarksAndHighlights,
                  ),
                  // Jump to Page Button
                  IconButton(
                    icon: Icon(Icons.find_in_page_outlined, color: themeOption.toolbarTextColor),
                    tooltip: 'Jump to Page',
                    onPressed: onOpenJumpToPage,
                  ),
                  // Appearance Theme Button
                  IconButton(
                    icon: Icon(Icons.palette_outlined, color: themeOption.toolbarTextColor),
                    tooltip: 'Paper Feel & Settings',
                    onPressed: onOpenThemeSelector,
                  ),
                  // TOC Button
                  IconButton(
                    icon: Icon(Icons.list_alt_rounded, color: themeOption.toolbarTextColor),
                    tooltip: 'Table of Contents',
                    onPressed: onOpenToc,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
