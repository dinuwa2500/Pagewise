import 'package:flutter/material.dart';
import '../../../../core/theme/reader_theme.dart';

class ReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isVisible;
  final VoidCallback onBack;
  final VoidCallback onOpenToc;
  final VoidCallback onOpenJumpToPage;
  final VoidCallback onOpenThemeSelector;
  final ReaderThemeOption themeOption;

  const ReaderAppBar({
    super.key,
    required this.title,
    required this.isVisible,
    required this.onBack,
    required this.onOpenToc,
    required this.onOpenJumpToPage,
    required this.onOpenThemeSelector,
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
            color: themeOption.toolbarColor.withAlpha(240),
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
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.find_in_page_outlined, color: themeOption.toolbarTextColor),
                    tooltip: 'Jump to Page',
                    onPressed: onOpenJumpToPage,
                  ),
                  IconButton(
                    icon: Icon(Icons.palette_outlined, color: themeOption.toolbarTextColor),
                    tooltip: 'Appearance Theme',
                    onPressed: onOpenThemeSelector,
                  ),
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
