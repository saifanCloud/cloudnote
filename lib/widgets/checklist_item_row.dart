import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class ChecklistItemRow extends StatefulWidget {
  final ChecklistItem item;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final bool canRemove;

  const ChecklistItemRow({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onToggle,
    required this.onRemove,
    required this.canRemove,
  });

  @override
  State<ChecklistItemRow> createState() => _ChecklistItemRowState();
}

class _ChecklistItemRowState extends State<ChecklistItemRow> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.item.text);
    _controller.addListener(() => widget.onChanged(_controller.text));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: widget.onToggle,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                widget.item.isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
                key: ValueKey(widget.item.isCompleted),
                color: widget.item.isCompleted ? AppTheme.success : AppTheme.textTertiary,
                size: 24,
              ),
            ),
          ),
        ),
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: AppTheme.inputDecoration(hintText: 'Task item...'),
            style: TextStyle(
              fontSize: 16,
              color: widget.item.isCompleted ? AppTheme.textTertiary : AppTheme.textSecondary,
              decoration: widget.item.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        if (widget.canRemove)
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppTheme.textTertiary),
            onPressed: widget.onRemove,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    );
  }
}