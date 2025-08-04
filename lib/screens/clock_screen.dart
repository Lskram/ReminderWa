import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:noti/screens/time-side/time_notifications.dart';
import 'package:noti/screens/todolist_screen.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'นาฬิกา',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.to(() => TodoListScreen()),
                    icon: Icon(Icons.task_alt, color: Colors.blue, size: 28),
                  ),
                ],
              ),
            ),

            // Main Clock Display
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Digital Time
                    Text(
                      '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 80,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -2,
                      ),
                    ),
                    
                    // Seconds
                    Text(
                      _currentTime.second.toString().padLeft(2, '0'),
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 24,
                        fontWeight: FontWeight.w300,
                      ),
                    ),

                    SizedBox(height: 20),

                    // Date
                    Text(
                      _getThaiDate(_currentTime),
                      style: TextStyle(
                        color: Colors.grey.shade300,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    SizedBox(height: 60),

                    // Quick Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildQuickAction(
                          icon: Icons.notifications,
                          label: 'ส่งแจ้งเตือน',
                          color: Colors.blue,
                          onTap: () async {
                            await LocalNotifications.showSimpleNotification(
                              title: '⏰ เตือนจากนาฬิกา',
                              body: 'ถึงเวลาออกกำลังกายแล้ว! - ${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}',
                              payload: 'exercise_reminder',
                            );
                            
                            Get.snackbar(
                              '✅ ส่งแล้ว!',
                              'การแจ้งเตือนออกกำลังกายถูกส่งแล้ว',
                              backgroundColor: Colors.blue.withOpacity(0.2),
                              colorText: Colors.white,
                              icon: Icon(Icons.notifications_active, color: Colors.blue),
                              duration: Duration(seconds: 2),
                            );
                          },
                        ),
                        
                        _buildQuickAction(
                          icon: Icons.schedule,
                          label: 'ตั้งเวลาซ้ำ',
                          color: Colors.green,
                          onTap: () async {
                            await LocalNotifications.scheduleHourlyNotification(
                              title: '🏃‍♂️ เตือนออกกำลังกาย',
                              body: 'ถึงเวลาออกกำลังกายแล้ว!',
                              payload: 'hourly_exercise',
                              startHour: 6,
                              endHour: 22,
                              silentStartHour: 12,
                              silentEndHour: 13,
                            );
                            
                            Get.snackbar(
                              '⏰ ตั้งเวลาแล้ว!',
                              'แจ้งเตือนทุกชั่วโมง 06:00-22:00 (หยุด 12:00-13:00)',
                              backgroundColor: Colors.green.withOpacity(0.2),
                              colorText: Colors.white,
                              icon: Icon(Icons.schedule, color: Colors.green),
                              duration: Duration(seconds: 3),
                            );
                          },
                        ),
                        
                        _buildQuickAction(
                          icon: Icons.notifications_off,
                          label: 'ยกเลิก',
                          color: Colors.red,
                          onTap: () async {
                            await LocalNotifications.cancelAllNotifications();
                            Get.snackbar(
                              '❌ ยกเลิกแล้ว!',
                              'ยกเลิกการแจ้งเตือนทั้งหมดแล้ว',
                              backgroundColor: Colors.red.withOpacity(0.2),
                              colorText: Colors.white,
                              icon: Icon(Icons.notifications_off, color: Colors.red),
                              duration: Duration(seconds: 2),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Info
            Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'แตะ 📋 เพื่อดู TodoList • แตะปุ่มเพื่อตั้งการแจ้งเตือน',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.3), width: 1),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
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