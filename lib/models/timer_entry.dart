class TimerEntry {
  final String id;
  final String noteId;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final String? togglId;

  TimerEntry({
    required this.id,
    required this.noteId,
    required this.startTime,
    this.endTime,
    this.durationSeconds = 0,
    this.togglId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'noteId': noteId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'durationSeconds': durationSeconds,
        'togglId': togglId,
      };

  factory TimerEntry.fromJson(Map<String, dynamic> json) => TimerEntry(
        id: json['id'],
        noteId: json['noteId'],
        startTime: DateTime.parse(json['startTime']),
        endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
        durationSeconds: json['durationSeconds'] ?? 0,
        togglId: json['togglId'],
      );
}
