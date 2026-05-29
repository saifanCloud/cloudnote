enum NoteType { task, description, project, idea }
enum ProjectStatus { notStarted, inProgress, completed }

class ChecklistItem {
  String text;
  bool isCompleted;
  ChecklistItem({required this.text, this.isCompleted = false});
}

class Note {
  final String id;
  String title;
  String content;
  List<ChecklistItem> checklist;
  NoteType type;
  ProjectStatus? projectStatus;
  final DateTime createdAt;
  DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    this.content = '',
    List<ChecklistItem>? checklist,
    required this.type,
    this.projectStatus,
    required this.createdAt,
    DateTime? updatedAt,
  })  : checklist = checklist ?? [],
        updatedAt = updatedAt ?? createdAt;

  ProjectStatus get effectiveProjectStatus =>
      type == NoteType.project ? (projectStatus ?? ProjectStatus.notStarted) : ProjectStatus.notStarted;
}