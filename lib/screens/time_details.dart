// screens/time_details.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/timer_detail_controller.dart';

class TimeDetailsScreen extends StatelessWidget {
  final String timerType;
  final Color color;

  const TimeDetailsScreen({
    super.key,
    required this.timerType,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final TimerDetailController controller = Get.put(TimerDetailController(timerType));

    return Scaffold(
      backgroundColor: color.withOpacity(0.05),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Text(
          timerType,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // Timer display
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Timer circle
                    Obx(() => Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.3),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Progress indicator
                          SizedBox(
                            width: 240,
                            height: 240,
                            child: CircularProgressIndicator(
                              value: controller.progress.value,
                              strokeWidth: 8,
                              backgroundColor: color.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                            ),
                          ),
                          // Time display
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controller.formattedTime,
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                controller.isRunning.value ? 'กำลังทำงาน' : 'หยุดชั่วคราว',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )),

                    SizedBox(height: 40),

                    // Status text
                    Obx(() => Text(
                      controller.statusText.value,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                      textAlign: TextAlign.center,
                    )),
                  ],
                ),
              ),

              // Time preset buttons (for some timer types)
              if (timerType != 'Custom Timer') ...[
                Text(
                  'เลือกเวลาที่ตั้งไว้',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 16),
                Obx(() => Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: controller.presetTimes.map((time) {
                    bool isSelected = controller.selectedMinutes.value == time;
                    return GestureDetector(
                      onTap: () => controller.setTime(time),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? color : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? color : color.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '${time} วิ',
                          style: TextStyle(
                            color: isSelected ? Colors.white : color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )),
                SizedBox(height: 24),
              ],

              // Custom time picker (for Custom Timer)
              if (timerType == 'Custom Timer') ...[
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'ตั้งเวลาเอง',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Minutes
                          Column(
                            children: [
                              Text('นาที', style: TextStyle(color: Colors.grey.shade600)),
                              SizedBox(height: 8),
                              Obx(() => Container(
                                width: 80,
                                child: TextFormField(
                                  controller: controller.minutesController,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: color),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: color, width: 2),
                                    ),
                                  ),
                                ),
                              )),
                            ],
                          ),
                          // Seconds
                          Column(
                            children: [
                              Text('วินาที', style: TextStyle(color: Colors.grey.shade600)),
                              SizedBox(height: 8),
                              Obx(() => Container(
                                width: 80,
                                child: TextFormField(
                                  controller: controller.secondsController,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: color),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: color, width: 2),
                                    ),
                                  ),
                                ),
                              )),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
              ],

              // Control buttons
              Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Reset button
                  Container(
                    width: 60,
                    height: 60,
                    child: FloatingActionButton(
                      onPressed: controller.resetTimer,
                      backgroundColor: Colors.white,
                      elevation: 4,
                      child: Icon(Icons.refresh, color: color, size: 28),
                    ),
                  ),

                  // Play/Pause button
                  Container(
                    width: 80,
                    height: 80,
                    child: FloatingActionButton(
                      onPressed: controller.isRunning.value 
                          ? controller.pauseTimer 
                          : controller.startTimer,
                      backgroundColor: color,
                      elevation: 6,
                      child: Icon(
                        controller.isRunning.value ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),

                  // Stop button
                  Container(
                    width: 60,
                    height: 60,
                    child: FloatingActionButton(
                      onPressed: controller.stopTimer,
                      backgroundColor: Colors.white,
                      elevation: 4,
                      child: Icon(Icons.stop, color: color, size: 28),
                    ),
                  ),
                ],
              )),

              SizedBox(height: 20),

              // Completion observer
              Obx(() {
                if (controller.isCompleted.value) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _showCompletionDialog(context);
                  });
                }
                return SizedBox();
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showCompletionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.timer_off,
                size: 60,
                color: color,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'เวลาหมดแล้ว! ⏰',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'คุณได้ทำ $timerType เสร็จสิ้นแล้ว',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back(); // Close dialog
                      final controller = Get.find<TimerDetailController>();
                      controller.resetTimer();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade200,
                      foregroundColor: Colors.black87,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('ทำอีกครั้ง'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back(); // Close dialog
                      Get.back(); // Go back to timer list
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('เสร็จสิ้น'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}