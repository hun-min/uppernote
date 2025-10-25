import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/note.dart';
import '../models/timer_entry.dart';
import '../services/storage_service.dart';
import '../services/dropbox_service.dart';
import '../services/toggl_service.dart';
import '../widgets/timer_widget.dart';

class NoteEditor extends StatefulWidget {
  final Note note;

  const NoteEditor({super.key, required this.note});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _estimatedController;
  final StorageService _storage = StorageService();
  final DropboxService _dropbox = DropboxService();
  final TogglService _toggl = TogglService();
  bool _isPreview = false;
  bool _isTimerRunning = false;
  TimerEntry? _currentTimer;
  late Note _currentNote;

  @override
  void initState() {
    super.initState();
    _currentNote = widget.note;
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
    _estimatedController = TextEditingController(text: widget.note.estimatedMinutes?.toString() ?? '');
    _dropbox.init();
    _toggl.init();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _estimatedController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final updatedNote = _currentNote.copyWith(
      title: _titleController.text,
      content: _contentController.text,
      updatedAt: DateTime.now(),
      estimatedMinutes: int.tryParse(_estimatedController.text),
    );

    await _storage.saveNote(updatedNote);

    if (_dropbox.isConnected) {
      try {
        await _dropbox.backupNote(updatedNote);
      } catch (e) {
        if (e.toString().contains('expired') && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dropbox 토큰 만료. 재연결 필요')),
          );
        }
      }
    }

    _currentNote = updatedNote;
  }

  Future<void> _startTimer() async {
    try {
      final togglId = await _toggl.startTimer(_titleController.text);
      _currentTimer = TimerEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        noteId: widget.note.id,
        startTime: DateTime.now(),
        togglId: togglId,
      );
      setState(() => _isTimerRunning = true);
    } catch (e) {
      if (e.toString().contains('expired') && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Toggl 토큰 만료. 재연결 필요')),
        );
      }
    }
  }

  Future<void> _stopTimer() async {
    if (_currentTimer == null) return;

    final endTime = DateTime.now();
    final duration = endTime.difference(_currentTimer!.startTime).inSeconds;

    final completedTimer = TimerEntry(
      id: _currentTimer!.id,
      noteId: _currentTimer!.noteId,
      startTime: _currentTimer!.startTime,
      endTime: endTime,
      durationSeconds: duration,
      togglId: _currentTimer!.togglId,
    );

    await _storage.saveTimerEntry(completedTimer);

    if (_currentTimer!.togglId != null) {
      await _toggl.stopTimer(_currentTimer!.togglId!);
    }

    final entries = await _storage.getTimerEntries(widget.note.id);
    final totalMinutes = entries.fold<int>(0, (sum, e) => sum + (e.durationSeconds ~/ 60));

    _currentNote = _currentNote.copyWith(actualMinutes: totalMinutes);
    await _storage.saveNote(_currentNote);

    setState(() {
      _isTimerRunning = false;
      _currentTimer = null;
    });
  }

  void _insertCheckbox() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final newText = text.substring(0, selection.start) + '- [ ] ' + text.substring(selection.end);
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: selection.start + 6),
    );
  }

  void _indent() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int currentPos = 0;
    int lineIndex = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (currentPos + lines[i].length >= selection.start) {
        lineIndex = i;
        break;
      }
      currentPos += lines[i].length + 1;
    }
    
    lines[lineIndex] = '  ' + lines[lineIndex];
    _contentController.value = TextEditingValue(
      text: lines.join('\n'),
      selection: TextSelection.collapsed(offset: selection.start + 2),
    );
  }

  void _outdent() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int currentPos = 0;
    int lineIndex = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (currentPos + lines[i].length >= selection.start) {
        lineIndex = i;
        break;
      }
      currentPos += lines[i].length + 1;
    }
    
    if (lines[lineIndex].startsWith('  ')) {
      lines[lineIndex] = lines[lineIndex].substring(2);
      _contentController.value = TextEditingValue(
        text: lines.join('\n'),
        selection: TextSelection.collapsed(offset: selection.start - 2),
      );
    }
  }

  Future<void> _setupToggl() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Toggl 연동'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'API Token',
                hintText: 'Toggl API Token 입력',
              ),
            ),
            const SizedBox(height: 8),
            const Text('타이머 실행 시 Toggl과 동기화됩니다', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('저장')),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await _toggl.setApiToken(result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Toggl 연동 완료')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('노트 편집'),
        actions: [
          IconButton(
            icon: const Icon(Icons.access_time),
            onPressed: _setupToggl,
            tooltip: 'Toggl 연동',
          ),
          IconButton(
            icon: Icon(_isPreview ? Icons.edit : Icons.preview),
            onPressed: () => setState(() => _isPreview = !_isPreview),
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () async {
              await _saveNote();
              if (mounted) Navigator.pop(context, true);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: '제목',
                    border: InputBorder.none,
                  ),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _estimatedController,
                        decoration: const InputDecoration(
                          labelText: '예상 시간 (분)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.check_box),
                      onPressed: _insertCheckbox,
                      tooltip: '체크박스',
                    ),
                    IconButton(
                      icon: const Icon(Icons.format_indent_increase),
                      onPressed: _indent,
                      tooltip: '들여쓰기',
                    ),
                    IconButton(
                      icon: const Icon(Icons.format_indent_decrease),
                      onPressed: _outdent,
                      tooltip: '내어쓰기',
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_estimatedController.text.isNotEmpty)
            TimerWidget(
              estimatedMinutes: int.tryParse(_estimatedController.text) ?? 0,
              actualMinutes: _currentNote.actualMinutes ?? 0,
              isRunning: _isTimerRunning,
              onStart: _startTimer,
              onStop: _stopTimer,
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _isPreview
                  ? Markdown(
                      data: _contentController.text,
                      onTapText: () => setState(() => _isPreview = false),
                    )
                  : TextField(
                      controller: _contentController,
                      decoration: const InputDecoration(
                        hintText: '내용을 입력하세요...\n\n- [ ] 할일 추가\n- [x] 완료된 할일',
                        border: InputBorder.none,
                      ),
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
