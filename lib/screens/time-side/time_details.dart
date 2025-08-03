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
              // Empty space with icon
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

              // Big text notification button
              Container(
                width: 280,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // แสดง big text notification
                    await LocalNotifications.showBigTextNotification(
                      id: DateTime.now().millisecondsSinceEpoch ~/ 1000, // ใช้ timestamp เป็น ID
                      title: '📝 ข้อความจาก $timerType',
                      body: 'แตะเพื่อดูข้อความเต็ม...',
                      bigText: '🎉 สวัสดีจาก $timerType!\n\n'
                          '✨ นี่คือการแจ้งเตือนแบบข้อความยาวที่คุณชอบ\n\n'
                          '📋 รายละเอียด:\n'
                          '• เวลาที่กด: ${DateTime.now().hour.toString().padLeft(2, '0')}:'
                          '${DateTime.now().minute.toString().padLeft(2, '0')}:'
                          '${DateTime.now().second.toString().padLeft(2, '0')}\n'
                          '• ประเภท: $timerType\n'
                          '• สถานะ: ทำงานปกติ ✅\n\n'
                          '💡 เคล็ดลับ: คุณสามารถขยายการแจ้งเตือนนี้เพื่อดูข้อความทั้งหมด\n\n'
                          '🚀 ขอบคุณที่ใช้แอปของเรา!\n\n'
                          '⏰ Timestamp: ${DateTime.now().toString()}',
                      payload: 'big_text_from_$timerType',
                    );

                    // แสดง dialog เป็น feedback
                    Get.dialog(
                      AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.subject, color: color, size: 24),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'ส่งการแจ้งเตือนแล้ว! 📝',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        content: Container(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'การแจ้งเตือนข้อความยาวถูกส่งแล้ว!',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'สำหรับ: $timerType',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              SizedBox(height: 12),
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: color.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: color,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'ตรวจสอบ notification panel เพื่อดูข้อความเต็ม',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'เข้าใจแล้ว',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: Icon(Icons.subject, size: 24),
                  label: Text(
                    'ส่งข้อความยาว 📝',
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

              // Additional info
              Container(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'กดปุ่มเพื่อส่งการแจ้งเตือนข้อความยาว 📝\n'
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