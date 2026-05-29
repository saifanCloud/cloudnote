import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class NoteCard extends StatefulWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NoteCard({super.key, required this.note, required this.onTap, required this.onLongPress});

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    Color accentColor = AppTheme.primary;
    IconData typeIcon = Icons.note;
    Widget? extraInfo;

    switch (widget.note.type) {
      case NoteType.task:
        accentColor = AppTheme.primary;
        typeIcon = Icons.check_circle_outline;
        final total = widget.note.checklist.length;
        final completed = widget.note.checklist.where((i) => i.isCompleted).length;
        if (total > 0) {
          extraInfo = Text('$completed/$total', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textTertiary));
        }
        break;
      case NoteType.project:
        typeIcon = Icons.folder_outlined;
        final status = widget.note.effectiveProjectStatus;
        accentColor = status == ProjectStatus.completed ? AppTheme.success : status == ProjectStatus.inProgress ? AppTheme.warning : AppTheme.danger;
        final statusText = status == ProjectStatus.completed ? 'Selesai' : status == ProjectStatus.inProgress ? 'Dikerjakan' : 'Belum Mulai';
        extraInfo = Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: accentColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppTheme.radiusXS)),
          child: Text(statusText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accentColor)),
        );
        break;
      case NoteType.idea:
        accentColor = AppTheme.purple;
        typeIcon = Icons.lightbulb_outline;
        break;
      case NoteType.description:
        accentColor = AppTheme.info;
        typeIcon = Icons.description_outlined;
        break;
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      onLongPress: widget.onLongPress,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _isPressed ? 0.96 : 1),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutQuad,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            boxShadow: AppTheme.softShadow,
            border: Border(left: BorderSide(color: accentColor, width: 4)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(color: accentColor.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppTheme.radiusXS)),
                            child: Icon(typeIcon, size: 17, color: accentColor),
                          ),
                          if (extraInfo != null) extraInfo,
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(widget.note.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Expanded(
                        child: widget.note.type == NoteType.task && widget.note.checklist.isNotEmpty
                            ? _buildChecklistPreview(widget.note.checklist)
                            : Text(widget.note.content, maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 10, color: AppTheme.textTertiary),
                          const SizedBox(width: 4),
                          // ✅ FIX: Tampilkan updatedAt dengan format jam:menit
                          Text(
                            DateFormat('dd MMM, HH:mm').format(widget.note.updatedAt),
                            style: TextStyle(fontSize: 10, color: AppTheme.textTertiary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChecklistPreview(List<ChecklistItem> items) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length > 3 ? 3 : items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 5),
      itemBuilder: (context, index) {
        final item = items[index];
        return Row(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(item.isCompleted ? Icons.check_box : Icons.check_box_outline_blank, key: ValueKey(item.isCompleted), size: 15, color: item.isCompleted ? AppTheme.success : AppTheme.textTertiary),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(item.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: item.isCompleted ? AppTheme.textTertiary : AppTheme.textSecondary, decoration: item.isCompleted ? TextDecoration.lineThrough : null)),
            ),
          ],
        );
      },
    );
  }
}