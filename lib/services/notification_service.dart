import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // เริ่มต้น notification service
  static Future<void> initialize() async {
    debugPrint('🔔 เริ่มต้น NotificationService...');

    try {
      // เริ่มต้น timezone
      tz.initializeTimeZones();
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      debugPrint('⏰ Timezone: $timeZoneName');

      // ตั้งค่า Android
      const AndroidInitializationSettings android =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings settings = InitializationSettings(
        android: android,
      );

      // เริ่มต้น plugin
      await _notifications.initialize(
        settings,
        onDidReceiveNotificationResponse: onNotificationTapped,
      );

      // ขอสิทธิ์สำหรับ Android 13+
      await requestPermissions();

      debugPrint('✅ NotificationService เริ่มต้นสำเร็จ!');
    } catch (e) {
      debugPrint('❌ เกิดข้อผิดพลาดในการเริ่มต้น NotificationService: $e');
    }
  }

  // ขอสิทธิ์การแจ้งเตือน
  static Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    // ขอสิทธิ์แสดงการแจ้งเตือน
    final bool? notificationPermission = await androidImplementation
        ?.requestNotificationsPermission();
    debugPrint('📱 สิทธิ์การแจ้งเตือน: $notificationPermission');

    // ขอสิทธิ์สำหรับ exact alarms
    final bool? exactAlarmPermission = await androidImplementation
        ?.requestExactAlarmsPermission();
    debugPrint('⏰ สิทธิ์ exact alarms: $exactAlarmPermission');
  }

  // จัดการเมื่อผู้ใช้แตะการแจ้งเตือน
  static void onNotificationTapped(NotificationResponse response) {
    debugPrint('🔔 การแจ้งเตือนถูกแตะ: ${response.payload}');
    // TODO: นำทางไปหน้าที่เกี่ยวข้อง
  }

  // แสดงการแจ้งเตือนทันที
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      const AndroidNotificationDetails android = AndroidNotificationDetails(
        'work_reminder_channel',
        'Work Reminder',
        channelDescription: 'Notifications for work reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const NotificationDetails details = NotificationDetails(android: android);

      await _notifications.show(id, title, body, details, payload: payload);
      debugPrint('✅ แสดงการแจ้งเตือน: $title');
    } catch (e) {
      debugPrint('❌ เกิดข้อผิดพลาดในการแสดงการแจ้งเตือน: $e');
    }
  }

  // กำหนดเวลาการแจ้งเตือน
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    try {
      final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(
        scheduledDate,
        tz.local,
      );

      const AndroidNotificationDetails android = AndroidNotificationDetails(
        'work_reminder_channel',
        'Work Reminder',
        channelDescription: 'Scheduled notifications for work reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const NotificationDetails details = NotificationDetails(android: android);

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tzScheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );

      debugPrint('⏰ กำหนดเวลาการแจ้งเตือน: $title ที่ $scheduledDate');
    } catch (e) {
      debugPrint('❌ เกิดข้อผิดพลาดในการกำหนดเวลา: $e');
    }
  }

  // กำหนดการแจ้งเตือนทำงาน (08:00-16:00)
  static Future<void> scheduleWorkReminders() async {
    // ลบการแจ้งเตือนเก่า
    await cancelWorkReminders();

    final DateTime now = DateTime.now();
    final DateTime today8AM = DateTime(now.year, now.month, now.day, 8, 0);

    // ถ้าเลยเวลา 8 โมงแล้ว ให้เริ่มจากพรุ่งนี้
    final DateTime startDate = now.isAfter(today8AM)
        ? today8AM.add(Duration(days: 1))
        : today8AM;

    // กำหนดการแจ้งเตือนทุก 2 ชั่วโมง สำหรับ 7 วัน
    for (int day = 0; day < 7; day++) {
      final DateTime currentDay = startDate.add(Duration(days: day));

      // ข้ามวันเสาร์อาทิตย์ (ถ้าต้องการ)
      if (currentDay.weekday == DateTime.saturday ||
          currentDay.weekday == DateTime.sunday) {
        continue;
      }

      // กำหนดการแจ้งเตือนทุก 2 ชั่วโมงระหว่าง 8:00-16:00
      for (int hour = 8; hour <= 16; hour += 2) {
        final DateTime reminderTime = DateTime(
          currentDay.year,
          currentDay.month,
          currentDay.day,
          hour,
          0,
        );

        final int notificationId = (day * 10) + (hour ~/ 2);

        await scheduleNotification(
          id: notificationId,
          title: '💼 Work Reminder',
          body: 'Time to stand up and stretch for 2 minutes!',
          scheduledDate: reminderTime,
          payload: 'work_reminder_$notificationId',
        );
      }
    }

    debugPrint('📅 ตั้งการแจ้งเตือนทำงานสำหรับ 7 วันสำเร็จ!');
  }

  // ยกเลิกการแจ้งเตือนทำงาน
  static Future<void> cancelWorkReminders() async {
    // ยกเลิกการแจ้งเตือน ID 0-69 (7 วัน x 10 การแจ้งเตือนต่อวัน)
    for (int i = 0; i < 70; i++) {
      await _notifications.cancel(i);
    }
    debugPrint('🗑️ ยกเลิกการแจ้งเตือนทำงานทั้งหมด');
  }

  // ดูการแจ้งเตือนที่รอ
  static Future<List<PendingNotificationRequest>>
  getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // ยกเลิกการแจ้งเตือนทั้งหมด
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    debugPrint('🗑️ ยกเลิกการแจ้งเตือนทั้งหมด');
  }
}
