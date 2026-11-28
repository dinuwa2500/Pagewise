import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import '../../../../core/theme/reader_theme.dart';

class TableOfContentsSheet extends StatefulWidget {
  final List<PdfOutlineNode>? outline;
  final ValueChanged<PdfOutlineNode> onSelectNode;
  final ReaderThemeOption themeOption;

  const TableOfContentsSheet({
    super.key,
    required this.outline,
    required this.onSelectNode,
    required this.themeOption,
  });

  @override
  State<TableOfContentsSheet> createState() => _TableOfContentsSheetState();
}

class _TableOfContentsSheetState extends State<TableOfContentsSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeOption;
    final outline = widget.outline;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.textColor.withAlpha(50),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.list_alt_rounded, color: theme.textColor),
                const SizedBox(width: 10),
                Text(
                  'Table of Contents',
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

          // Search Filter if many items
          if (outline != null && outline.length > 5)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: TextField(
                style: TextStyle(color: theme.textColor, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Filter chapters...',
                  hintStyle: TextStyle(color: theme.textColor.withAlpha(120)),
                  prefixIcon: Icon(Icons.search, color: theme.textColor.withAlpha(120), size: 20),
                  filled: true,
                  fillColor: theme.textColor.withAlpha(15),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) => setState(() => _filter = val.toLowerCase()),
              ),
            ),

          Divider(color: theme.textColor.withAlpha(30), height: 1),

          // Body
          Expanded(
            child: outline == null
                ? Center(
                    child: CircularProgressIndicator(
                      color: theme.textColor,
                    ),
                  )
                : outline.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 48,
                                color: theme.textColor.withAlpha(100),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No Table of Contents',
                                style: TextStyle(
                                  color: theme.textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'This PDF document does not contain an embedded outline or bookmarks.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textColor.withAlpha(140),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        children: _buildNodeList(outline, depth: 0),
                      ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNodeList(List<PdfOutlineNode> nodes, {required int depth}) {
    final widgets = <Widget>[];
    for (final node in nodes) {
      final matches = _filter.isEmpty || node.title.toLowerCase().contains(_filter);
      if (matches) {
        widgets.add(_buildNodeTile(node, depth: depth));
      }
      if (node.children.isNotEmpty) {
        widgets.addAll(_buildNodeList(node.children, depth: depth + 1));
      }
    }
    return widgets;
  }

  Widget _buildNodeTile(PdfOutlineNode node, {required int depth}) {
    final theme = widget.themeOption;
    final pageNumber = node.dest?.pageNumber;

    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        widget.onSelectNode(node);
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 20.0 + (depth * 18.0),
          right: 20.0,
          top: 12.0,
          bottom: 12.0,
        ),
        child: Row(
          children: [
            if (depth > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.subdirectory_arrow_right_rounded,
                  size: 14,
                  color: theme.textColor.withAlpha(100),
                ),
              ),
            Expanded(
              child: Text(
                node.title,
                style: TextStyle(
                  color: theme.textColor,
                  fontSize: depth == 0 ? 15 : 13.5,
                  fontWeight: depth == 0 ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (pageNumber != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.textColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'p. $pageNumber',
                  style: TextStyle(
                    color: theme.textColor.withAlpha(180),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
