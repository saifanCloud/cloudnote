import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/note.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService _supabase = SupabaseService();
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    // 🔧 DEBUG: Cetak User ID untuk verifikasi session persistence
    // Jika ID berubah setiap restart, berarti session tidak tersimpan dengan baik.
    print('👤 [DEBUG] Current User ID: ${_supabase.userId}');
    
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      final notes = await _supabase.getNotes();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _filteredNotes = notes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat catatan: $e')),
      );
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _filteredNotes = _notes;
        FocusScope.of(context).unfocus();
      }
    });
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() => _filteredNotes = _notes);
      return;
    }
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredNotes = _notes.where((note) => note.title.toLowerCase().contains(lowerQuery)).toList();
    });
  }

  Future<void> _createNote(Note note) async {
    try {
      final newNote = await _supabase.createNote(note);
      if (!mounted) return;
      setState(() {
        _notes.insert(0, newNote);
        _filteredNotes = _notes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  Future<void> _updateNote(Note note) async {
    try {
      final updatedNote = await _supabase.updateNote(note);
      if (!mounted) return;
      setState(() {
        final index = _notes.indexWhere((n) => n.id == updatedNote.id);
        if (index != -1) {
          _notes[index] = updatedNote;
          final filterIndex = _filteredNotes.indexWhere((n) => n.id == updatedNote.id);
          if (filterIndex != -1) {
            _filteredNotes[filterIndex] = updatedNote;
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengupdate: $e')),
      );
    }
  }

  Future<void> _deleteNote(String id) async {
    try {
      await _supabase.deleteNote(id);
      if (!mounted) return;
      setState(() {
        _notes.removeWhere((note) => note.id == id);
        _filteredNotes = _notes;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Catatan dihapus', style: TextStyle(color: Colors.white)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
          backgroundColor: AppTheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  void _openEditor(Note? note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteEditorScreen(note: note)),
    ).then((result) async {
      if (result is Note) {
        if (note == null) {
          await _createNote(result);
        } else {
          await _updateNote(result);
        }
      } else if (result == 'DELETE' && note != null) {
        await _deleteNote(note.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _isSearching ? _buildSearchBar() : _buildHeader(),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredNotes.isEmpty
                      ? _buildEmptyState()
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: CustomScrollView(
                            slivers: [
                              SliverGrid(
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.75,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final note = _filteredNotes[index];
                                    return Hero(
                                      tag: 'note_${note.id}',
                                      child: NoteCard(
                                        note: note,
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          _openEditor(note);
                                        },
                                        onLongPress: () {
                                          HapticFeedback.mediumImpact();
                                          _showDeleteDialog(note);
                                        },
                                      ),
                                    );
                                  },
                                  childCount: _filteredNotes.length,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          _openEditor(null);
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: const Icon(Icons.menu_book, size: 22, color: Colors.white),
        ),
        const SizedBox(width: 14),
        const Text(
          'CloudNote',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.textPrimary, fontSize: 24, letterSpacing: -0.5),
        ),
        const Spacer(),
        _buildActionButton(Icons.search, _toggleSearch),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.elevatedShadow,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.textTertiary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: _performSearch,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'Cari judul catatan...',
                hintStyle: TextStyle(color: AppTheme.textTertiary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildActionButton(Icons.close, _toggleSearch),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: AppTheme.textPrimary, size: 22),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (context, value, child) => Transform.scale(scale: value, child: child),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: AppTheme.elevatedShadow),
              child: Icon(_isSearching ? Icons.search_off : Icons.note_add, size: 52, color: AppTheme.textTertiary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _isSearching ? 'Tidak ada hasil' : 'Belum ada catatan',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          if (!_isSearching)
            Text('Klik tombol + untuk membuat catatan baru', style: TextStyle(color: AppTheme.textTertiary, fontSize: 13)),
        ],
      ),
    );
  }

  void _showDeleteDialog(Note note) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
        title: const Text('Hapus Catatan?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Apakah kamu yakin ingin menghapus "${note.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteNote(note.id);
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
}