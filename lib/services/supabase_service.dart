import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get supabase => Supabase.instance.client;

  static Future<void> initialize({required String url, required String key}) async {
    await Supabase.initialize(url: url, anonKey: key);
  }

  Future<void> signInAnonymously() async {
    if (supabase.auth.currentUser == null) {
      await supabase.auth.signInAnonymously();
    }
  }

  String get userId => supabase.auth.currentUser?.id ?? '';

  Future<Note> createNote(Note note) async {
    final response = await supabase
        .from('notes')
        .insert({
          'user_id': userId,
          'title': note.title,
          'content': note.content,
          'type': note.type.name,
          'project_status': note.projectStatus?.name,
        })
        .select()
        .single();

    final noteId = response['id'] as String;

    if (note.checklist.isNotEmpty) {
      final checklistData = note.checklist.map((item) => {
        'note_id': noteId,
        'text': item.text,
        'is_completed': item.isCompleted,
      }).toList();
      await supabase.from('checklist_items').insert(checklistData);
    }

    return _mapToNote(response, note.checklist);
  }

  Future<List<Note>> getNotes() async {
    final response = await supabase
        .from('notes')
        .select('*, checklist_items(*)')
        .order('updated_at', ascending: false);

    return (response as List).map((data) {
      final checklistData = data['checklist_items'] as List? ?? [];
      final checklist = checklistData.map((item) => ChecklistItem(
        text: item['text'] as String,
        isCompleted: item['is_completed'] as bool,
      )).toList();
      return _mapToNote(data, checklist);
    }).toList();
  }

  Future<Note> updateNote(Note note) async {
    await supabase
        .from('notes')
        .update({
          'title': note.title,
          'content': note.content,
          'type': note.type.name,
          'project_status': note.projectStatus?.name,
        })
        .eq('id', note.id);

    if (note.type == NoteType.task) {
      await supabase.from('checklist_items').delete().eq('note_id', note.id);
      if (note.checklist.isNotEmpty) {
        final checklistData = note.checklist.map((item) => {
          'note_id': note.id,
          'text': item.text,
          'is_completed': item.isCompleted,
        }).toList();
        await supabase.from('checklist_items').insert(checklistData);
      }
    }

    // ✅ FIX: Fetch note setelah update untuk mendapatkan updated_at dari server
    final response = await supabase
        .from('notes')
        .select('*, checklist_items(*)')
        .eq('id', note.id)
        .single();

    final checklistData = response['checklist_items'] as List? ?? [];
    final checklist = checklistData.map((item) => ChecklistItem(
      text: item['text'] as String,
      isCompleted: item['is_completed'] as bool,
    )).toList();

    return _mapToNote(response, checklist);
  }

  Future<void> deleteNote(String id) async {
    await supabase.from('notes').delete().eq('id', id);
  }

 Note _mapToNote(Map<String, dynamic> data, List<ChecklistItem> checklist) {
  return Note(
    id: data['id'] as String,
    title: data['title'] as String,
    content: data['content'] as String? ?? '',
    checklist: checklist,
    type: NoteType.values.byName(data['type'] as String),
    projectStatus: data['project_status'] != null
        ? ProjectStatus.values.byName(data['project_status'] as String)
        : null,
    // ✅ FIX: Tambahkan .toLocal() untuk konversi UTC ke waktu lokal
    createdAt: DateTime.parse(data['created_at'] as String).toLocal(),
    updatedAt: DateTime.parse(data['updated_at'] as String).toLocal(),
  );
}
}