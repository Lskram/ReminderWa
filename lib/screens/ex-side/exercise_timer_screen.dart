// lib/screens/ex-side/exercise_timer_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../model/exercise_model.dart'; // แก้ path ให้ตรงกับโครงสร้างไฟล์

class ExerciseTimerScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseTimerScreen({super.key, required this.exercise});

  @override
  State<ExerciseTimerScreen> createState() => _ExerciseTimerScreenState();
}

class _ExerciseTimerScreenState extends State<ExerciseTimerScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  Timer? _timer;
  int _currentSeconds = 30; // Default 30 seconds
  int _totalSeconds = 30;
  bool _isRunning = false;
  bool _isPaused = false;
  int _currentRound = 1;
  int _totalRounds = 2;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _parseExerciseDuration();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _totalSeconds),
    );
  }

  void _parseExerciseDuration() {
    // Parse duration like "30 วินาที x 2 ครั้ง" or "10 ครั้ง x 2 รอบ"
    String duration = widget.exercise.duration;

    if (duration.contains('วินาที')) {
      List<String> parts = duration.split('x');
      if (parts.length >= 2) {
        _totalSeconds =
            int.tryParse(parts[0].replaceAll(RegExp(r'[^0-9]'), '')) ?? 30;
        _totalRounds =
            int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 2;
      }
    } else if (duration.contains('ครั้ง')) {
      _totalSeconds = 5; // 5 seconds per rep
      List<String> parts = duration.split('x');
      if (parts.length >= 2) {
        int reps =
            int.tryParse(parts[0].replaceAll(RegExp(r'[^0-9]'), '')) ?? 10;
        _totalRounds =
            int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 2;
        _totalSeconds = reps; // Use reps as seconds for simplicity
      }
    }

    _currentSeconds = _totalSeconds;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_isPaused) {
      setState(() {
        _isPaused = false;
        _isRunning = true;
      });
    } else {
      setState(() {
        _isRunning = true;
      });
    }

    _animationController.forward();

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_currentSeconds > 0) {
          _currentSeconds--;
        } else {
          _completeRound();
        }
      });
    });
  }

  void _pauseTimer() {
    setState(() {
      _isPaused = true;
      _isRunning = false;
    });
    _timer?.cancel();
    _animationController.stop();
  }

  void _resetTimer() {
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _currentSeconds = _totalSeconds;
      _currentRound = 1;
      _currentStep = 0;
    });
    _timer?.cancel();
    _animationController.reset();
  }

  void _completeRound() {
    _timer?.cancel();

    if (_currentRound < _totalRounds) {
      setState(() {
        _currentRound++;
        _currentSeconds = _totalSeconds;
        _isRunning = false;
      });
      _animationController.reset();
      _showRestDialog();
    } else {
      setState(() {
        _isRunning = false;
      });
      _showCompletionDialog();
    }
  }

  void _showRestDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'พักสักครู่',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text('เตรียมตัวสำหรับรอบที่ $_currentRound'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _startTimer();
            },
            child: Text('เริ่มต่อ', style: TextStyle(color: Color(0xFF8BC34A))),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Color(0xFF8BC34A).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 48,
                color: Color(0xFF8BC34A),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'เยี่ยมมาก!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'คุณได้ทำท่า ${widget.exercise.title} เสร็จสิ้นแล้ว',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.back(); // Close dialog
                  Get.back(); // Go back to detail screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF8BC34A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('เสร็จสิ้น', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = _totalSeconds > 0
        ? (_totalSeconds - _currentSeconds) / _totalSeconds
        : 0;

    return Scaffold(
      backgroundColor: Color(0xFF8BC34A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          widget.exercise.title,
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress indicator
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'รอบที่ $_currentRound จาก $_totalRounds',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              SizedBox(height: 40),

              // Timer Circle
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 250,
                        height: 250,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_currentSeconds',
                            style: TextStyle(
                              fontSize: 72,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'วินาที',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Current Step
              if (widget.exercise.steps.isNotEmpty &&
                  _currentStep < widget.exercise.steps.length)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  margin: EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'ขั้นตอนที่ ${_currentStep + 1}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        widget.exercise.steps[_currentStep],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

              // Control Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Reset Button
                  FloatingActionButton(
                    onPressed: _resetTimer,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Icon(Icons.refresh, color: Colors.white),
                  ),

                  // Play/Pause Button
                  FloatingActionButton.large(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    backgroundColor: Colors.white,
                    child: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow,
                      color: Color(0xFF8BC34A),
                      size: 36,
                    ),
                  ),

                  // Next Step Button
                  FloatingActionButton(
                    onPressed:
                        widget.exercise.steps.isNotEmpty &&
                            _currentStep < widget.exercise.steps.length - 1
                        ? () {
                            setState(() {
                              _currentStep++;
                            });
                          }
                        : null,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Icon(Icons.skip_next, color: Colors.white),
                  ),
                ],
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
