// controller/timer_detail_controller.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TimerDetailController extends GetxController {
  final String timerType;
  
  TimerDetailController(this.timerType);

  // Observable variables
  RxInt remainingSeconds = 0.obs;
  RxBool isRunning = false.obs;
  RxBool isCompleted = false.obs;
  RxDouble progress = 0.0.obs;
  RxString statusText = ''.obs;
  RxInt selectedMinutes = 2.obs;

  // Timer
  Timer? _timer;
  int _totalSeconds = 0;

  // Text controllers for custom timer
  late TextEditingController minutesController;
  late TextEditingController secondsController;

  // Preset times based on timer type
  List<int> get presetTimes {
    switch (timerType) {
      case 'Exercise Timer':
        return [2, 3, 5, 7, 10]; // 2 วิ ถึง 10 วิ
      default:
        return [2, 3, 5, 7, 10]; // เริ่มต้น 2 วิ ถึง 10 วิ
    }
  }

  @override
  void onInit() {
    super.onInit();
    minutesController = TextEditingController(text: '0');
    secondsController = TextEditingController(text: '10');
    
    // Set initial time based on timer type
    if (timerType == 'Custom Timer') {
      setCustomTime(0, 10); // เริ่มต้นที่ 10 วินาที
    } else {
      setTime(presetTimes[0]); // เริ่มต้นที่ 2 วิ
    }
    
    _updateStatusText();
  }

  @override
  void onClose() {
    _timer?.cancel();
    minutesController.dispose();
    secondsController.dispose();
    super.onClose();
  }

  void setTime(int minutes) {
    selectedMinutes.value = minutes;
    remainingSeconds.value = minutes * 60;
    _totalSeconds = minutes * 60;
    progress.value = 0.0;
    isCompleted.value = false;
    _updateStatusText();
  }

  void setCustomTime(int minutes, int seconds) {
    int totalSecs = (minutes * 60) + seconds;
    remainingSeconds.value = totalSecs;
    _totalSeconds = totalSecs;
    progress.value = 0.0;
    isCompleted.value = false;
    _updateStatusText();
  }

  void startTimer() {
    if (timerType == 'Custom Timer') {
      int mins = int.tryParse(minutesController.text) ?? 0;
      int secs = int.tryParse(secondsController.text) ?? 0;
      if (mins == 0 && secs == 0) return;
      
      if (_totalSeconds == 0) {
        setCustomTime(mins, secs);
      }
    }

    if (remainingSeconds.value <= 0) return;

    isRunning.value = true;
    isCompleted.value = false;
    _updateStatusText();

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
        progress.value = 1.0 - (remainingSeconds.value / _totalSeconds);
      } else {
        _completeTimer();
      }
    });
  }

  void pauseTimer() {
    isRunning.value = false;
    _timer?.cancel();
    _updateStatusText();
  }

  void stopTimer() {
    isRunning.value = false;
    _timer?.cancel();
    resetTimer();
  }

  void resetTimer() {
    _timer?.cancel();
    isRunning.value = false;
    isCompleted.value = false;
    progress.value = 0.0;
    
    if (timerType == 'Custom Timer') {
      int mins = int.tryParse(minutesController.text) ?? 0;
      int secs = int.tryParse(secondsController.text) ?? 10;
      setCustomTime(mins, secs);
    } else {
      setTime(selectedMinutes.value);
    }
    
    _updateStatusText();
  }

  void _completeTimer() {
    _timer?.cancel();
    isRunning.value = false;
    isCompleted.value = true;
    progress.value = 1.0;
    _updateStatusText();
  }

  void _updateStatusText() {
    if (isCompleted.value) {
      statusText.value = 'เสร็จสิ้น! 🎉';
    } else if (isRunning.value) {
      statusText.value = _getRunningStatusText();
    } else if (remainingSeconds.value == _totalSeconds) {
      statusText.value = 'พร้อมเริ่มต้น';
    } else {
      statusText.value = 'หยุดชั่วคราว';
    }
  }

  String _getRunningStatusText() {
    switch (timerType) {
      case 'Exercise Timer':
        return 'กำลังออกกำลังกาย 💪';
      default:
        return 'กำลังจับเวลา ⏱️';
    }
  }

  String get formattedTime {
    int minutes = remainingSeconds.value ~/ 60;
    int seconds = remainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}