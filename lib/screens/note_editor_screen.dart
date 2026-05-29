import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../widgets/checklist_item_row.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late NoteType _selectedType;
  late ProjectStatus _projectStatus;
  late List<ChecklistItem> _checklistItems;
  final ScrollController _scrollController = ScrollController();
  int _previousLineCount = 0;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.note?.type ?? NoteType.task;
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _projectStatus = widget.note?.effectiveProjectStatus ?? ProjectStatus.notStarted;
    _checklistItems = widget.note?.checklist.isNotEmpty == true ? List.from(widget.note!.checklist) : [ChecklistItem(text: '')];
    _previousLineCount = _contentController.text.split('\n').length;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleTextChange(String text) {
    if (_selectedType == NoteType.task) return;
    final lines = text.split('\n');
    final currentLineCount = lines.length;
    if (currentLineCount <= _previousLineCount) {
      _previousLineCount = currentLineCount;
      return;
    }
    _previousLineCount = currentLineCount;
    if (lines.length < 2) return;
    final prevLineIndex = lines.length - 2;
    final prevLine = lines[prevLineIndex].trim();
    final match = RegExp(r'^(\d+)[.\)]\s?(.*)').firstMatch(prevLine);
    if (match != null) {
      final currentNum = int.parse(match.group(1)!) + 1;
      final newText = '$text$currentNum. ';
      _contentController.value = TextEditingValue(text: newText, selection: TextSelection.collapsed(offset: newText.length));
    }
  }

  void _addChecklistItem() {
    HapticFeedback.lightImpact();
    setState(() {
      _checklistItems.add(ChecklistItem(text: ''));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      });
    });
  }

  void _removeChecklistItem(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_checklistItems.length > 1) _checklistItems.removeAt(index);
    });
  }

  void _saveNote() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Judul tidak boleh kosong!', style: TextStyle(color: Colors.white)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final newNote = Note(
      id: widget.note?.id ?? '',
      title: _titleController.text.trim(),
      content: _selectedType == NoteType.task ? '' : _contentController.text,
      checklist: _selectedType == NoteType.task ? _checklistItems : [],
      type: _selectedType,
      projectStatus: _selectedType == NoteType.project ? _projectStatus : null,
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    Navigator.pop(context, newNote);
  }

  void _deleteNote() {
    if (widget.note == null) {
      Navigator.pop(context);
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
        title: const Text('Hapus Catatan?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Hapus "${widget.note!.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, 'DELETE');
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.danger,
              backgroundColor: AppTheme.danger.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
            ),
            child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.textPrimary), onPressed: () => Navigator.pop(context)),
        title: Text(widget.note == null ? 'Catatan Baru' : 'Edit Catatan', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        actions: [
          if (widget.note != null) IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.textTertiary), onPressed: _deleteNote),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _saveNote,
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: NoteType.values.map((type) {
                    final isSelected = _selectedType == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(type.name.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppTheme.textSecondary, fontSize: 11, letterSpacing: 0.3)),
                        selected: isSelected,
                        selectedColor: AppTheme.primary,
                        backgroundColor: Colors.grey.shade100,
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
                        onSelected: (selected) {
                          HapticFeedback.lightImpact();
                          setState(() => _selectedType = type);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            if (_selectedType == NoteType.project)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
                  child: Row(
                    children: ProjectStatus.values.map((status) {
                      final isSelected = _projectStatus == status;
                      final color = status == ProjectStatus.completed ? AppTheme.success : status == ProjectStatus.inProgress ? AppTheme.warning : AppTheme.danger;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() => _projectStatus = status);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? color : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                              boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2))] : null,
                            ),
                            child: Center(
                              child: Text(
                                status == ProjectStatus.completed ? 'Selesai' : status == ProjectStatus.inProgress ? 'Dikerjakan' : 'Belum',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppTheme.textTertiary),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(controller: _titleController, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.3), decoration: AppTheme.inputDecoration(hintText: 'Judul Catatan...')),
                    Container(height: 1, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(vertical: 12)),
                    const SizedBox(height: 4),
                    Expanded(
                      child: _selectedType == NoteType.task
                          ? ListView.builder(
                              controller: _scrollController,
                              itemCount: _checklistItems.length,
                              itemBuilder: (context, index) {
                                return ChecklistItemRow(
                                  key: ValueKey('checklist_$index'),
                                  item: _checklistItems[index],
                                  onChanged: (value) => setState(() => _checklistItems[index].text = value),
                                  onToggle: () {
                                    HapticFeedback.lightImpact();
                                    setState(() => _checklistItems[index].isCompleted = !_checklistItems[index].isCompleted);
                                  },
                                  onRemove: () => _removeChecklistItem(index),
                                  canRemove: _checklistItems.length > 1,
                                );
                              },
                            )
                          : TextField(
                              controller: _contentController,
                              onChanged: _handleTextChange,
                              maxLines: null,
                              expands: true,
                              textAlignVertical: TextAlignVertical.top,
                              style: TextStyle(fontSize: 16, color: AppTheme.textSecondary, height: 1.6),
                              decoration: AppTheme.inputDecoration(hintText: 'Ketik "1. " lalu Enter untuk auto-number...'),
                            ),
                    ),
                    if (_selectedType == NoteType.task)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextButton.icon(onPressed: _addChecklistItem, icon: const Icon(Icons.add, size: 16), label: const Text('Tambah Item'), style: TextButton.styleFrom(foregroundColor: AppTheme.primary)),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 12, color: AppTheme.textTertiary),
                        const SizedBox(width: 6),
                        Text(DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now()), style: TextStyle(fontSize: 11, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}