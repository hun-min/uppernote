import 'package:flutter/material.dart';
import 'dart:async';

class TimerWidget extends StatefulWidget {
  final int estimatedMinutes;
  final int actualMinutes;
  final bool isRunning;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const TimerWidget({
    super.key,
    required this.estimatedMinutes,
    required this.actualMinutes,
    required this.isRunning,
    required this.onStart,
    required this.onStop,
  });

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget> {
  int _currentSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentSeconds = widget.actualMinutes * 60;
    if (widget.isRunning) _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _currentSeconds++);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final estimatedSeconds = widget.estimatedMinutes * 60;
    final progress = estimatedSeconds > 0 ? _currentSeconds / estimatedSeconds : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('예상 시간', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text('${widget.estimatedMinutes}분', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('실제 시간', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(_formatTime(_currentSeconds), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: progress > 1 ? Colors.red : Colors.green)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress > 1 ? 1 : progress,
              backgroundColor: Colors.grey[300],
              color: progress > 1 ? Colors.red : Colors.blue,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: widget.isRunning
                  ? () {
                      _stopTimer();
                      widget.onStop();
                    }
                  : () {
                      _startTimer();
                      widget.onStart();
                    },
              icon: Icon(widget.isRunning ? Icons.stop : Icons.play_arrow),
              label: Text(widget.isRunning ? '정지' : '시작'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 40),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
