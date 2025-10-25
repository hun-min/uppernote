class Task {
  final String id;
  final String noteId;
  final String content;
  final bool isCompleted;
  final int? estimatedSeconds;
  final int actualSeconds;

  Task({
    required this.id,
    required this.noteId,
    required this.content,
    this.isCompleted = false,
    this.estimatedSeconds,
    this.actualSeconds = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'noteId': noteId,
        'content': content,
        'isCompleted': isCompleted,
        'estimatedSeconds': estimatedSeconds,
        'actualSeconds': actualSeconds,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        noteId: json['noteId'],
        content: json['content'],
        isCompleted: json['isCompleted'] ?? false,
        estimatedSeconds: json['estimatedSeconds'],
        actualSeconds: json['actualSeconds'] ?? 0,
      );

  Task copyWith({
    String? content,
    bool? isCompleted,
    int? estimatedSeconds,
    int? actualSeconds,
  }) =>
      Task(
        id: id,
        noteId: noteId,
        content: content ?? this.content,
        isCompleted: isCompleted ?? this.isCompleted,
        estimatedSeconds: estimatedSeconds ?? this.estimatedSeconds,
        actualSeconds: actualSeconds ?? this.actualSeconds,
      );
}
