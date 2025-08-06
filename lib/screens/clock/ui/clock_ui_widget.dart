// lib/screens/clock/ui/clock_ui_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noti/screens/todolist_screen.dart' as todo;

class ClockUIWidget extends StatelessWidget {
  final DateTime currentTime;
  final VoidCallback onAddReminder;

  const ClockUIWidget({
    super.key,
    required this.currentTime,
    required this.onAddReminder,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade900,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'นาฬิกา Kill-proof',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'ระบบแจ้งเตือนขั้นสูง',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: onAddReminder,
                      icon: Icon(Icons.add_alarm, color: Colors.green, size: 28),
                      tooltip: 'เพิ่มการแจ้งเตือน',
                    ),
                    IconButton(
                      onPressed: () => Get.to(() => todo.TodoListScreen()),
                      icon: Icon(Icons.task_alt, color: Colors.blue, size: 28),
                      tooltip: 'TodoList',
                    ),
                  ],
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            // Main Clock Display
            Column(
              children: [
                // Digital Time
                Text(
                  '${currentTime.hour.toString().padLeft(2, '0')}:${currentTime.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 60,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -2,
                  ),
                ),
                
                SizedBox(height: 8),
                
                // Seconds
                Text(
                  currentTime.second.toString().padLeft(2, '0'),
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 18,
                    fontWeight: FontWeight.w300,
                  ),
                ),

                SizedBox(height: 12),

                // Date
                Text(
                  _getThaiDate(currentTime),
                  style: TextStyle(
                    color: Colors.grey.shade300,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getThaiDate(DateTime date) {
    const List<String> thaiMonths = [
      'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน',
      'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม'
    ];
    
    const List<String> thaiDays = [
      'จันทร์', 'อังคาร', 'พุธ', 'พฤหัสบดี', 'ศุกร์', 'เสาร์', 'อาทิตย์'
    ];
    
    String dayName = thaiDays[date.weekday - 1];
    String monthName = thaiMonths[date.month - 1];
    int thaiYear = date.year + 543;
    
    return '$dayName ที่ ${date.day} $monthName $thaiYear';
  }
}