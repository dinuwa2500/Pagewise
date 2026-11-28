import 'package:flutter/material.dart';
import '../../data/models/highlight_model.dart';

class HighlightCreatorDialog extends StatefulWidget {
  final int pageNumber;
  final String initialText;
  final ValueChanged<({String text, int colorIndex, String? note})> onSave;

  const HighlightCreatorDialog({
    super.key,
    required this.pageNumber,
    required this.initialText,
    required this.onSave,
  });

  @override
  State<HighlightCreatorDialog> createState() => _HighlightCreatorDialogState();
}

class _HighlightCreatorDialogState extends State<HighlightCreatorDialog> {
  late final TextEditingController _textController;
  late final TextEditingController _noteController;
  int _selectedColorIndex = 0;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialText);
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    widget.onSave((
      text: text,
      colorIndex: _selectedColorIndex,
      note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: HighlightColors.getColor(_selectedColorIndex).withAlpha(160),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.border_color_rounded, size: 18, color: Colors.black87),
          ),
          const SizedBox(width: 10),
          Text(
            'Highlight & Note (p. ${widget.pageNumber})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Highlighter Color Selection
            const Text(
              'Highlighter Color',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(HighlightColors.palette.length, (idx) {
                final isSelected = _selectedColorIndex == idx;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColorIndex = idx),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: HighlightColors.palette[idx],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? (isDark ? Colors.white : Colors.black87)
                            : Colors.transparent,
                        width: isSelected ? 3.0 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(20),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 22, color: Colors.black87)
                        : null,
                  ),
                );
              }),
            ),

            const SizedBox(height: 16),

            // Highlighted text preview / editor
            const Text(
              'Selected Text / Passage',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _textController,
              maxLines: 3,
              style: const TextStyle(fontSize: 13, fontFamily: 'serif'),
              decoration: InputDecoration(
                filled: true,
                fillColor: HighlightColors.getColor(_selectedColorIndex).withAlpha(35),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: HighlightColors.getColor(_selectedColorIndex).withAlpha(120),
                  ),
                ),
                contentPadding: const EdgeInsets.all(10),
              ),
            ),

            const SizedBox(height: 14),

            // Optional Note
            const Text(
              'Attach a Note (optional)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _noteController,
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Write your thoughts or annotations...',
                hintStyle: TextStyle(color: theme.textTheme.bodyMedium?.color?.withAlpha(100), fontSize: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.all(10),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Save Highlight'),
        ),
      ],
    );
  }
}
