import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noti/screens/time-side/time_notifications.dart';
import 'package:noti/screens/clock_screen.dart';
import 'package:noti/screens/todolist_screen.dart' as todo;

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
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Timer Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timer_outlined,
                    size: 60,
                    color: color,
                  ),
                ),

                SizedBox(height: 40),

                // Title
                Text(
                  'ศูนย์ควบคุมการแจ้งเตือน',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                SizedBox(height: 12),

                // Subtitle
                Text(
                  'สำหรับ $timerType',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),

                SizedBox(height: 60),

                // ปุ่มส่งการแจ้งเตือนทันที
                SizedBox(
                  width: 280,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await LocalNotifications.showSimpleNotification(
                        title: '📝 ข้อความจาก $timerType',
                        body: 'การแจ้งเตือนจาก $timerType - เวลา ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                        payload: 'timer_notification_$timerType',
                      );

                      Get.snackbar(
                        '✅ ส่งแล้ว!',
                        'การแจ้งเตือนถูกส่งเรียบร้อย',
                        backgroundColor: color.withOpacity(0.1),
                        colorText: Colors.black87,
                        icon: Icon(Icons.notifications_active, color: color),
                        duration: Duration(seconds: 2),
                        margin: EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    },
                    icon: Icon(Icons.notifications, size: 24),
                    label: Text(
                      'ส่งการแจ้งเตือนทันที 📝',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 6,
                      shadowColor: color.withOpacity(0.3),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // ปุ่มไปหน้านาฬิกา
                SizedBox(
                  width: 280,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () => Get.to(() => ClockScreen()),
                    icon: Icon(Icons.access_time, size: 24),
                    label: Text(
                      'เปิดนาฬิกาอัจฉริยะ 🕐',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 6,
                      shadowColor: Colors.purple.withOpacity(0.3),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // ปุ่มไป TodoList
                SizedBox(
                  width: 280,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () => Get.to(() => todo.TodoListScreen()),
                    icon: Icon(Icons.task_alt, size: 24),
                    label: Text(
                      'รายการออกกำลังกาย 📋',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 6,
                      shadowColor: Colors.blue.withOpacity(0.3),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // ปุ่มตั้งเวลาแจ้งเตือนซ้ำ
                SizedBox(
                  width: 280,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // ตั้งแจ้งเตือนทุกชั่วโมง 8:00-22:00 ห้ามแจ้งเตือน 12:00-13:00
                      await LocalNotifications.scheduleHourlyNotification(
                        title: '⏰ เตือนจาก $timerType',
                        body: 'ถึงเวลาออกกำลังกายแล้ว!',
                        payload: 'hourly_$timerType',
                        startHour: 8,
                        endHour: 22,
                        silentStartHour: 12,
                        silentEndHour: 13,
                      );

                      Get.snackbar(
                        '⏰ ตั้งเวลาแล้ว!',
                        'แจ้งเตือนทุกชั่วโมง 8:00-22:00 (หยุด 12:00-13:00)',
                        backgroundColor: Colors.green.withOpacity(0.1),
                        colorText: Colors.black87,
                        icon: Icon(Icons.schedule, color: Colors.green),
                        duration: Duration(seconds: 3),
                        margin: EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    },
                    icon: Icon(Icons.schedule, size: 24),
                    label: Text(
                      'ตั้งเวลาซ้ำอัตโนมัติ ⏰',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 6,
                      shadowColor: Colors.green.withOpacity(0.3),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // ปุ่มทดสอบระบบ
                SizedBox(
                  width: 280,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await LocalNotifications.showSimpleNotification(
                        title: '🧪 Test การแจ้งเตือน',
                        body: 'ถึงเวลาออกกำลังกาย! กดเพื่อเข้าสู่ TodoList',
                        payload: 'test_exercise',
                      );
                      
                      Get.snackbar(
                        '🧪 Test ส่งแล้ว!',
                        'ลองกดการแจ้งเตือนที่ปรากฏขึ้น → จะไป TodoList อัตโนมัติ',
                        backgroundColor: Colors.orange.withOpacity(0.1),
                        colorText: Colors.black87,
                        icon: Icon(Icons.bug_report, color: Colors.orange),
                        duration: Duration(seconds: 4),
                        margin: EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    },
                    icon: Icon(Icons.bug_report, size: 24),
                    label: Text(
                      'ทดสอบระบบ 🧪',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 6,
                      shadowColor: Colors.orange.withOpacity(0.3),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // ปุ่มยกเลิกการแจ้งเตือน
                SizedBox(
                  width: 280,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await LocalNotifications.cancelAllNotifications();
                      Get.snackbar(
                        '❌ ยกเลิกแล้ว!',
                        'ยกเลิกการแจ้งเตือนทั้งหมดแล้ว',
                        backgroundColor: Colors.red.withOpacity(0.1),
                        colorText: Colors.black87,
                        icon: Icon(Icons.notifications_off, color: Colors.red),
                        duration: Duration(seconds: 2),
                        margin: EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    },
                    icon: Icon(Icons.notifications_off, size: 20),
                    label: Text(
                      'ยกเลิกการแจ้งเตือนทั้งหมด',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red.withOpacity(0.5), width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 40),

                // Info Text
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Card(
                    color: Colors.grey.shade100,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'คำแนะนำ',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            '📝 ส่งการแจ้งเตือนทันที\n'
                            '🕐 นาฬิกาอัจฉริยะ - จัดการรายการแจ้งเตือนหลายอัน\n'
                            '📋 TodoList - รายการออกกำลังกายตามอาการ\n'
                            '⏰ ตั้งเวลาซ้ำอัตโนมัติ 8:00-22:00\n'
                            '🧪 ทดสอบระบบ - กดแจ้งเตือน → ไป TodoList\n'
                            '❌ ยกเลิกการแจ้งเตือนทั้งหมด',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}