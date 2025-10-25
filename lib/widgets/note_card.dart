import 'package:flutter/material.dart';
import '../models/note.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  String _getPreview(String content) {
    final lines = content.split('\n').where((line) => line.trim().isNotEmpty).toList();
    return lines.isEmpty ? '내용 없음' : lines.first;
  }

  int _getCheckboxCount(String content) {
    final total = '- [ ]'.allMatches(content).length + '- [x]'.allMatches(content).length;
    final checked = '- [x]'.allMatches(content).length;
    return total > 0 ? checked : 0;
  }

  int _getTotalCheckboxes(String content) {
    return '- [ ]'.allMatches(content).length + '- [x]'.allMatches(content).length;
  }

  @override
  Widget build(BuildContext context) {
    final preview = _getPreview(note.content);
    final checked = _getCheckboxCount(note.content);
    final total = _getTotalCheckboxes(note.content);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      note.title.isEmpty ? '제목 없음' : note.title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                preview,
                style: TextStyle(color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (total > 0) ...[
                    Icon(Icons.check_box, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('$checked/$total', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(width: 16),
                  ],
                  if (note.estimatedMinutes != null) ...[
                    Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('${note.actualMinutes}/${note.estimatedMinutes}분', style: TextStyle(color: Colors.grey[600])),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
