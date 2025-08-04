import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noti/screens/time-side/time_notifications.dart';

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
                'หน้ารายละเอียด',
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

              // Notification Button
              Container(
                width: 280,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // ส่งการแจ้งเตือน
                    await LocalNotifications.showBigTextNotification(
                      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                      title: '📝 ข้อความจาก $timerType',
                      body: 'แตะเพื่อดูข้อความเต็ม...',
                      bigText: '🎉 สวัสดีจาก $timerType!\n\n'
                          '✨ นี่คือการแจ้งเตือนแบบข้อความยาว\n\n'
                          '📋 รายละเอียด:\n'
                          '• เวลา: ${DateTime.now().hour.toString().padLeft(2, '0')}:'
                          '${DateTime.now().minute.toString().padLeft(2, '0')}:'
                          '${DateTime.now().second.toString().padLeft(2, '0')}\n'
                          '• ประเภท: $timerType\n'
                          '• สถานะ: ทำงานปกติ ✅\n\n'
                          '💡 เคล็ดลับ: ขยายการแจ้งเตือนเพื่อดูข้อความทั้งหมด\n\n'
                          '🚀 ขอบคุณที่ใช้แอป!',
                      payload: 'timer_notification_$timerType',
                    );

                    // แสดง Snackbar แจ้งผลลัพธ์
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
                    'ส่งการแจ้งเตือน 📝',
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

              SizedBox(height: 40),

              // Info Text
              Container(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'กดปุ่มเพื่อส่งการแจ้งเตือน 📝\n'
                  'ลองขยายการแจ้งเตือนดูนะ!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}