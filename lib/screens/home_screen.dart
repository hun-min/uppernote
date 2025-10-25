import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import '../widgets/calendar_view.dart';
import '../models/timer_entry.dart';
import '../services/toggl_service.dart';
import 'dart:async';
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  List<Note> _notes = [];
  Note? _selectedNote;
  final TextEditingController _contentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _saveTimer;
  bool _showDrawer = false;



  @override
  void dispose() {
    _contentController.dispose();
    _focusNode.dispose();
    _saveTimer?.cancel();
    _displayTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final allNotes = await _storage.getNotes();
    final inbox = allNotes.firstWhere(
      (n) => n.id == 'inbox',
      orElse: () => Note(
        id: 'inbox',
        title: '기본함',
        content: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    if (!allNotes.any((n) => n.id == 'inbox')) {
      await _storage.saveNote(inbox);
    }
    _notes = [inbox, ...allNotes.where((n) => n.id != 'inbox')];
    setState(() {});
  }

  void _onContentChanged() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _autoSave);
    
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    
    int pos = 0;
    int lineIdx = 0;
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        lineIdx = i;
        break;
      }
      pos += lines[i].length + 1;
    }
    
    final line = lines[lineIdx];
    if (line.trimLeft().startsWith('[] ')) {
      final indent = line.length - line.trimLeft().length;
      lines[lineIdx] = ' ' * indent + '☐ ' + line.trimLeft().substring(3);
      _contentController.value = TextEditingValue(
        text: lines.join('\n'),
        selection: TextSelection.collapsed(offset: selection.start - 1),
      );
    }
  }

  void _insertCheckbox() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int pos = 0;
    int lineIdx = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        lineIdx = i;
        break;
      }
      pos += lines[i].length + 1;
    }
    
    final line = lines[lineIdx];
    if (!line.trimLeft().startsWith('☐') && !line.trimLeft().startsWith('☑')) {
      final indent = line.length - line.trimLeft().length;
      lines[lineIdx] = ' ' * indent + '[] ';
    }
    
    _contentController.value = TextEditingValue(
      text: lines.join('\n'),
      selection: TextSelection.collapsed(offset: pos + lines[lineIdx].length),
    );
  }

  void _handleCheckboxTap(Offset position) {
    final lineHeight = 16 * 1.5;
    final lineIndex = (position.dy) ~/ lineHeight;
    final lines = _contentController.text.split('\n');
    
    if (lineIndex >= 0 && lineIndex < lines.length) {
      final line = lines[lineIndex];
      
      if (line.trimLeft().startsWith('☐')) {
        final indent = line.length - line.trimLeft().length;
        lines[lineIndex] = ' ' * indent + '☑' + line.trimLeft().substring(1);
        _contentController.value = TextEditingValue(
          text: lines.join('\n'),
          selection: _contentController.selection,
        );
      } else if (line.trimLeft().startsWith('☑')) {
        final indent = line.length - line.trimLeft().length;
        lines[lineIndex] = ' ' * indent + '☐' + line.trimLeft().substring(1);
        _contentController.value = TextEditingValue(
          text: lines.join('\n'),
          selection: _contentController.selection,
        );
      }
    }
  }

  void _toggleCheckbox() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int pos = 0;
    int lineIdx = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        lineIdx = i;
        break;
      }
      pos += lines[i].length + 1;
    }
    
    final line = lines[lineIdx];
    final trimmed = line.trimLeft();
    
    if (trimmed.startsWith('☐')) {
      final indent = line.length - trimmed.length;
      lines[lineIdx] = ' ' * indent + '☑' + trimmed.substring(1);
    } else if (trimmed.startsWith('☑')) {
      final indent = line.length - trimmed.length;
      lines[lineIdx] = ' ' * indent + '☐' + trimmed.substring(1);
    }
    
    _contentController.value = TextEditingValue(
      text: lines.join('\n'),
      selection: TextSelection.collapsed(offset: selection.start),
    );
  }

  void _moveLine(bool up) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int pos = 0;
    int lineIdx = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        lineIdx = i;
        break;
      }
      pos += lines[i].length + 1;
    }
    
    if (up && lineIdx > 0) {
      final temp = lines[lineIdx];
      lines[lineIdx] = lines[lineIdx - 1];
      lines[lineIdx - 1] = temp;
      _contentController.value = TextEditingValue(
        text: lines.join('\n'),
        selection: TextSelection.collapsed(offset: selection.start - lines[lineIdx].length - 1),
      );
    } else if (!up && lineIdx < lines.length - 1) {
      final temp = lines[lineIdx];
      lines[lineIdx] = lines[lineIdx + 1];
      lines[lineIdx + 1] = temp;
      _contentController.value = TextEditingValue(
        text: lines.join('\n'),
        selection: TextSelection.collapsed(offset: selection.start + lines[lineIdx].length + 1),
      );
    }
  }

  void _indent() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int pos = 0;
    int lineIdx = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        lineIdx = i;
        break;
      }
      pos += lines[i].length + 1;
    }
    
    lines[lineIdx] = '    ' + lines[lineIdx];
    _contentController.value = TextEditingValue(
      text: lines.join('\n'),
      selection: TextSelection.collapsed(offset: selection.start + 4),
    );
  }

  void _outdent() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int pos = 0;
    int lineIdx = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        lineIdx = i;
        break;
      }
      pos += lines[i].length + 1;
    }
    
    if (lines[lineIdx].startsWith('    ')) {
      lines[lineIdx] = lines[lineIdx].substring(4);
      _contentController.value = TextEditingValue(
        text: lines.join('\n'),
        selection: TextSelection.collapsed(offset: selection.start - 4),
      );
    }
  }

  Future<void> _autoSave() async {
    if (_selectedNote != null) {
      final content = _contentController.text;
      final metadata = _taskTimers.isEmpty ? '' : '\n---METADATA---\n${json.encode(_taskTimers)}';
      final updated = _selectedNote!.copyWith(
        content: content + metadata,
        updatedAt: DateTime.now(),
      );
      await _storage.saveNote(updated);
      _selectedNote = updated;
    }
  }

  Future<void> _createNote() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('새 리스트'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: '리스트 이름'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('생성')),
        ],
      ),
    );

    if (title != null && title.isNotEmpty) {
      final note = Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        content: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _storage.saveNote(note);
      await _loadNotes();
      _selectNote(note);
    }
  }

  void _selectNote(Note note) {
    setState(() {
      _selectedNote = note;
      final content = note.content.split('\n---METADATA---\n')[0];
      _contentController.text = content;
    });
    _loadTaskTimers();
    _focusNode.requestFocus();
  }

  Map<String, Map<String, dynamic>> _taskTimers = {};
  String? _runningTaskId;
  Timer? _displayTimer;
  int _currentSeconds = 0;
  DateTime? _timerStartTime;
  final TogglService _toggl = TogglService();

  String _getCurrentTaskId() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final lines = text.split('\n');
    int pos = 0;
    
    for (int i = 0; i < lines.length; i++) {
      if (pos + lines[i].length >= selection.start) {
        final line = lines[i].trim();
        if (line.startsWith('☐') || line.startsWith('☑')) {
          return '${_selectedNote?.id}_${line.hashCode}';
        }
        return '${_selectedNote?.id}_line_$i';
      }
      pos += lines[i].length + 1;
    }
    return '${_selectedNote?.id}_line_0';
  }

  Map<String, dynamic> _getCurrentTaskData() {
    final taskId = _getCurrentTaskId();
    return _taskTimers[taskId] ?? {'estimated': 0, 'actual': 0};
  }

  void _loadTaskTimers() {
    if (_selectedNote == null) return;
    final metadata = _selectedNote!.content.split('\n---METADATA---\n');
    if (metadata.length > 1) {
      try {
        _taskTimers = Map<String, Map<String, dynamic>>.from(
          json.decode(metadata[1]).map((k, v) => MapEntry(k, Map<String, dynamic>.from(v)))
        );
      } catch (e) {
        _taskTimers = {};
      }
    }
  }

  Future<void> _saveTaskTimers() async {
    if (_selectedNote == null) return;
    final content = _contentController.text.split('\n---METADATA---\n')[0];
    final newContent = '$content\n---METADATA---\n${json.encode(_taskTimers)}';
    final updated = _selectedNote!.copyWith(content: newContent, updatedAt: DateTime.now());
    await _storage.saveNote(updated);
    _selectedNote = updated;
  }

  Future<void> _startTimer() async {
    final taskId = _getCurrentTaskId();
    _runningTaskId = taskId;
    _timerStartTime = DateTime.now();
    final taskData = _getCurrentTaskData();
    _currentSeconds = taskData['actual'] ?? 0;
    
    _displayTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _currentSeconds++);
    });
    setState(() {});
  }

  Future<void> _stopTimer() async {
    if (_runningTaskId == null) return;
    _displayTimer?.cancel();
    
    _taskTimers[_runningTaskId!] = {
      'estimated': _taskTimers[_runningTaskId]?['estimated'] ?? 0,
      'actual': _currentSeconds,
    };
    
    await _saveTaskTimers();
    
    setState(() {
      _runningTaskId = null;
      _timerStartTime = null;
    });
  }

  Future<void> _setEstimatedTime() async {
    final taskId = _getCurrentTaskId();
    final currentEstimated = _taskTimers[taskId]?['estimated'] ?? 0;
    final h = currentEstimated ~/ 3600;
    final m = (currentEstimated % 3600) ~/ 60;
    final s = currentEstimated % 60;
    
    final hourController = TextEditingController(text: h.toString().padLeft(2, '0'));
    final minController = TextEditingController(text: m.toString().padLeft(2, '0'));
    final secController = TextEditingController(text: s.toString().padLeft(2, '0'));
    
    final result = await showDialog<Map<String, int>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('목표 시간 설정'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Text('시간', style: TextStyle(fontSize: 12)),
                SizedBox(width: 40),
                Text('분', style: TextStyle(fontSize: 12)),
                SizedBox(width: 40),
                Text('초', style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 60,
                  child: TextField(
                    controller: hourController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 2,
                    decoration: const InputDecoration(counterText: ''),
                    onSubmitted: (_) => _submitEstimatedTime(hourController, minController, secController),
                  ),
                ),
                const Text(' : '),
                SizedBox(
                  width: 60,
                  child: TextField(
                    controller: minController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 2,
                    decoration: const InputDecoration(counterText: ''),
                    onSubmitted: (_) => _submitEstimatedTime(hourController, minController, secController),
                  ),
                ),
                const Text(' : '),
                SizedBox(
                  width: 60,
                  child: TextField(
                    controller: secController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 2,
                    decoration: const InputDecoration(counterText: ''),
                    autofocus: true,
                    onSubmitted: (_) => _submitEstimatedTime(hourController, minController, secController),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(
            onPressed: () => _submitEstimatedTime(hourController, minController, secController),
            child: const Text('확인'),
          ),
        ],
      ),
    );
    
    if (result != null) {
      final totalSeconds = result['hours']! * 3600 + result['minutes']! * 60 + result['seconds']!;
      _taskTimers[taskId] = {
        'estimated': totalSeconds,
        'actual': _taskTimers[taskId]?['actual'] ?? 0,
      };
      await _saveTaskTimers();
      setState(() {});
    }
  }

  void _submitEstimatedTime(TextEditingController h, TextEditingController m, TextEditingController s) {
    final hours = int.tryParse(h.text) ?? 0;
    final minutes = int.tryParse(m.text) ?? 0;
    final seconds = int.tryParse(s.text) ?? 0;
    if (hours == 0 && minutes == 0 && seconds == 0) {
      return;
    }
    Navigator.pop(context, {'hours': hours, 'minutes': minutes, 'seconds': seconds});
  }

  String _formatTime(int seconds, {bool hideSeconds = false}) {
    if (seconds == 0) return '0s';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) return hideSeconds && s == 0 ? '${h}h ${m}m' : '${h}h ${m}m ${s}s';
    if (m > 0) return hideSeconds && s == 0 ? '${m}m' : '${m}m ${s}s';
    return '${s}s';
  }

  List<Widget> _buildTimerOverlays() {
    if (_selectedNote == null) return [];
    final lines = _contentController.text.split('\n');
    final widgets = <Widget>[];
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trimLeft().startsWith('☐') || line.trimLeft().startsWith('☑')) {
        final taskId = '${_selectedNote!.id}_${line.trim().hashCode}';
        final data = _taskTimers[taskId];
        if (data != null && data['estimated'] > 0) {
          final isRunning = _runningTaskId == taskId;
          final actual = isRunning ? _currentSeconds : (data['actual'] ?? 0);
          widgets.add(
            Container(
              height: 16 * 1.5,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '목표: ${_formatTime(data['estimated'], hideSeconds: true)}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '실행: ${_formatTime(actual)}',
                    style: TextStyle(
                      fontSize: 10,
                      color: isRunning ? Colors.blue : Colors.grey[600],
                      fontWeight: isRunning ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          widgets.add(const SizedBox(height: 16 * 1.5));
        }
      } else {
        widgets.add(const SizedBox(height: 16 * 1.5));
      }
    }
    
    return widgets;
  }

  @override
  void initState() {
    super.initState();
    _loadNotes().then((_) {
      if (_notes.isNotEmpty) {
        _selectNote(_notes.first);
      }
    });
    _contentController.addListener(_onContentChanged);
    _toggl.init();
  }

  Future<void> _deleteNote(Note note) async {
    if (note.id == 'inbox') return;
    await _storage.deleteNote(note.id);
    if (_selectedNote?.id == note.id) {
      setState(() {
        _selectedNote = null;
        _contentController.clear();
      });
    }
    await _loadNotes();
  }

  void _insertDate() {
    final now = DateTime.now();
    final weekday = ['월', '화', '수', '목', '금', '토', '일'][now.weekday - 1];
    final dateStr = '${DateFormat('yyyy-MM-dd').format(now)} ($weekday)';
    
    final text = _contentController.text;
    final selection = _contentController.selection;
    final newText = text.substring(0, selection.start) + dateStr + text.substring(selection.end);
    
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: selection.start + dateStr.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.menu),
                              onPressed: () => setState(() => _showDrawer = !_showDrawer),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  _selectedNote?.title ?? '',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.calendar_month),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (context) => CalendarView(notes: _notes, onNoteSelected: _selectNote),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_selectedNote != null)
                        Expanded(
                          child: Stack(
                            children: [
                              CallbackShortcuts(
                              bindings: {
                                const SingleActivator(LogicalKeyboardKey.keyD, control: true, shift: true): _insertDate,
                                const SingleActivator(LogicalKeyboardKey.tab): _indent,
                                const SingleActivator(LogicalKeyboardKey.tab, shift: true): _outdent,
                                const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true): () => _moveLine(true),
                                const SingleActivator(LogicalKeyboardKey.arrowDown, alt: true): () => _moveLine(false),
                                const SingleActivator(LogicalKeyboardKey.space, control: true): _toggleCheckbox,
                              },
                              child: TextField(
                                controller: _contentController,
                                focusNode: _focusNode,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.only(left: 60, top: 16, right: 16, bottom: 16),
                                ),
                                style: const TextStyle(fontSize: 16, color: Colors.black),
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                onTap: () => setState(() {}),
                                onChanged: (text) {
                                  setState(() {});
                                },
                              ),
                            ),
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: 60,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTapDown: (details) => _handleCheckboxTap(details.localPosition),
                                  child: Container(color: Colors.transparent),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 16,
                              top: 16,
                              child: IgnorePointer(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: _buildTimerOverlays(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_selectedNote != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            border: Border(top: BorderSide(color: Colors.grey[300]!)),
                          ),
                          child: Row(
                            children: [
                              IconButton(icon: const Icon(Icons.check_box_outline_blank, size: 20), onPressed: _insertCheckbox, tooltip: '체크박스'),
                              IconButton(icon: const Icon(Icons.format_indent_increase, size: 20), onPressed: _indent, tooltip: '들여쓰기'),
                              IconButton(icon: const Icon(Icons.format_indent_decrease, size: 20), onPressed: _outdent, tooltip: '내어쓰기'),
                              IconButton(icon: const Icon(Icons.calendar_today, size: 20), onPressed: _insertDate, tooltip: '날짜'),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.timer_outlined, size: 20),
                                onPressed: _setEstimatedTime,
                                tooltip: '목표 시간 설정',
                              ),
                              IconButton(
                                icon: Icon(_runningTaskId != null ? Icons.stop : Icons.play_arrow, size: 20),
                                onPressed: _runningTaskId != null ? _stopTimer : _startTimer,
                                tooltip: _runningTaskId != null ? '정지' : '시작',
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          if (_showDrawer)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(right: BorderSide(color: Colors.grey[300]!)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          const Expanded(child: Text('리스트', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                          IconButton(icon: const Icon(Icons.add), onPressed: _createNote, iconSize: 20),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _showDrawer = false), iconSize: 20),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _notes.length,
                        itemBuilder: (context, i) {
                          final note = _notes[i];
                          final isSelected = _selectedNote?.id == note.id;
                          return ListTile(
                            key: ValueKey(note.id),
                            title: Row(
                              children: [
                                Expanded(child: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                                if (note.id != 'inbox')
                                  _DeleteButton(onDelete: () => _deleteNote(note)),
                              ],
                            ),
                            selected: isSelected,
                            onTap: () {
                              _selectNote(note);
                              setState(() => _showDrawer = false);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DeleteButton extends StatefulWidget {
  final VoidCallback onDelete;
  const _DeleteButton({required this.onDelete});

  @override
  State<_DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<_DeleteButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedOpacity(
        opacity: _isHovered ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: IconButton(
          icon: const Icon(Icons.delete_outline, size: 16),
          onPressed: widget.onDelete,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ),
    );
  }
}
