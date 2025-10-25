import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';



class CalendarView extends StatefulWidget {
  final List<Note> notes;
  final Function(Note) onNoteSelected;

  const CalendarView({super.key, required this.notes, required this.onNoteSelected});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  late int _year;
  late int _month;
  late int _day;
  final DateTime _today = DateTime.now();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _year = _today.year;
    _month = _today.month;
    _day = _today.day;
  }

  Widget _buildTimeline(Map<String, Map<String, dynamic>> tasksByDate) {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final dayData = tasksByDate[dateStr];
    
    if (dayData == null) {
      return const Center(child: Text('할 일이 없습니다'));
    }
    
    return ListView(
      children: (dayData['tasks'] as Map<String, List<String>>).entries.expand((entry) => [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        ...(entry.value as List<String>).map((task) => Padding(
          padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
          child: Text(task, style: const TextStyle(fontSize: 13)),
        )),
      ]).toList(),
    );
  }

  Map<String, Map<String, dynamic>> _getTasksByDate() {
    final map = <String, Map<String, dynamic>>{};
    for (var note in widget.notes) {
      final lines = note.content.split('\n');
      String? currentDate;
      
      for (var line in lines) {
        final dateMatch = RegExp(r'\d{4}-\d{2}-\d{2}').firstMatch(line);
        if (dateMatch != null) {
          currentDate = dateMatch.group(0);
        } else if (currentDate != null) {
          final trimmed = line.trimLeft();
          if (trimmed.startsWith('☐') || trimmed.startsWith('☑')) {
            map.putIfAbsent(currentDate, () => {'tasks': <String, List<String>>{}, 'total': 0, 'completed': 0});
            (map[currentDate]!['tasks'] as Map<String, List<String>>).putIfAbsent(note.title, () => <String>[]).add(trimmed);
            map[currentDate]!['total'] = (map[currentDate]!['total'] as int) + 1;
            if (trimmed.startsWith('☑')) map[currentDate]!['completed'] = (map[currentDate]!['completed'] as int) + 1;
          }
        }
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final tasksByDate = _getTasksByDate();
    final firstDay = DateTime(_year, _month, 1);
    final lastDay = DateTime(_year, _month + 1, 0);
    final startWeekday = firstDay.weekday;

    return Dialog(
      child: Container(
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: TextEditingController(text: _year.toString()),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(labelText: '년', isDense: true),
                    onChanged: (v) => setState(() => _year = int.tryParse(v) ?? _year),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: TextEditingController(text: _month.toString().padLeft(2, '0')),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(labelText: '월', isDense: true),
                    onChanged: (v) {
                      final m = int.tryParse(v);
                      if (m != null && m >= 1 && m <= 12) setState(() => _month = m);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: TextEditingController(text: _day.toString().padLeft(2, '0')),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(labelText: '일', isDense: true),
                    onChanged: (v) {
                      final d = int.tryParse(v);
                      if (d != null && d >= 1 && d <= 31) setState(() => _day = d);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: ['월', '화', '수', '목', '금', '토', '일']
                  .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))))
                  .toList(),
            ),
            const Divider(),
            SizedBox(
              height: 250,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.2),
                itemCount: 42,
                itemBuilder: (context, index) {
                  final dayOffset = index - (startWeekday - 1);
                  if (dayOffset < 0 || dayOffset >= lastDay.day) return const SizedBox();
                  
                  final day = dayOffset + 1;
                  final date = DateTime(_year, _month, day);
                  final dateStr = DateFormat('yyyy-MM-dd').format(date);
                  final dayData = tasksByDate[dateStr];
                  final hasTasks = dayData != null;
                  final isToday = date.year == _today.year && date.month == _today.month && date.day == _today.day;
                  final isSelected = _selectedDate != null && date.year == _selectedDate!.year && date.month == _selectedDate!.month && date.day == _selectedDate!.day;

                  return InkWell(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        border: Border.all(color: isToday ? Colors.red : (isSelected ? Colors.blue : Colors.grey[300]!), width: isToday || isSelected ? 2 : 1),
                        color: hasTasks ? Colors.blue[50] : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$day', style: TextStyle(fontSize: 11, color: hasTasks ? Colors.blue : (isToday ? Colors.red : null), fontWeight: isToday ? FontWeight.bold : null)),
                          if (hasTasks)
                            Text(
                              '${dayData['completed']}/${dayData['total']}',
                              style: const TextStyle(fontSize: 9, color: Colors.grey),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Expanded(
              child: _selectedDate == null
                  ? const Center(child: Text('날짜를 선택하세요'))
                  : _buildTimeline(tasksByDate),
            ),
          ],
        ),
      ),
    );
  }
}
