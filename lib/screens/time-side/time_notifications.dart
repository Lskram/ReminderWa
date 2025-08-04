// lib/screens/time-side/time_notifications.dart (Updated)
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:get/get.dart';
import 'package:noti/screens/todolist_screen.dart' as todo;
import 'package:noti/model/presets_ex_models.dart';
import 'dart:core';
import 'dart:developer' as developer;

class LocalNotifications {
  // สร้าง static instance เพื่อให้เข้าถึงได้จากทุก method
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future init() async {
    // Initialize timezone data first
    tz.initializeTimeZones();
    
    // initialise the plugin. app_icon needs to be a added as a drawable resource to the Android head project
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    final LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(defaultActionName: 'Open notification');
    final WindowsInitializationSettings initializationSettingsWindows =
        WindowsInitializationSettings(
          appName: 'Exercise Timer App',
          appUserModelId: 'com.example.exercise_timer',
          guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
        );
    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          macOS: initializationSettingsDarwin,
          linux: initializationSettingsLinux,
          windows: initializationSettingsWindows,
        );
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );
    
    print('✅ LocalNotifications initialized successfully');
  }

  // Enhanced notification tap handler with better navigation
  static void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    developer.log('🔔 Notification tapped with payload: $payload');
    
    if (payload != null) {
      try {
        // Handle navigation based on payload
        if (payload.startsWith('exercise_') || payload == 'test_exercise') {
          List<BodyArea> selectedAreas = _getBodyAreasFromPayload(payload);
          
          developer.log('📋 Navigating to TodoList with ${selectedAreas.length} body areas');
          
          // Navigate to TodoList with selected body areas
          Get.to(() => todo.TodoListScreen(selectedBodyAreas: selectedAreas));
          
          // Show success message
          Future.delayed(Duration(milliseconds: 500), () {
            Get.snackbar(
              '🎯 เปิด TodoList แล้ว!',
              'แผนออกกำลังกายสำหรับ ${selectedAreas.map((a) => a.title).join(', ')}',
              backgroundColor: Colors.green.withOpacity(0.2),
              colorText: Colors.white,
              icon: Icon(Icons.task_alt, color: Colors.green),
              duration: Duration(seconds: 3),
            );
          });
        } else {
          developer.log('⚠️ Unknown payload format: $payload');
        }
      } catch (e) {
        developer.log('❌ Error handling notification: $e');
        // Fallback navigation
        Get.to(() => todo.TodoListScreen());
      }
    } else {
      developer.log('⚠️ Notification tapped but no payload found');
    }
  }

  static List<BodyArea> _getBodyAreasFromPayload(String payload) {
    if (payload == 'test_exercise') {
      // Return default areas for test
      return [bodyAreas[2], bodyAreas[3]]; // คอ, บ่าไหล่ สำหรับ test
    }
    
    if (payload.startsWith('exercise_')) {
      String idsString = payload.replaceFirst('exercise_', '');
      List<String> ids = idsString.split('_');
      List<BodyArea> areas = [];
      
      for (String idStr in ids) {
        try {
          int id = int.parse(idStr);
          BodyArea? area = bodyAreas.firstWhereOrNull((a) => a.id == id);
          if (area != null) {
            areas.add(area);
            developer.log('✅ Found body area: ${area.title}');
          }
        } catch (e) {
          developer.log('⚠️ Invalid ID in payload: $idStr');
        }
      }
      return areas;
    }
    
    return [];
  }

  // Request permissions (especially for iOS)
  static Future<bool> requestPermissions() async {
    final bool? result = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
    
    return result ?? false;
  }

  // โชว์การแจ้งเตือนคร่าวๆ พร้อม enhanced features
  static Future showSimpleNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'exercise_channel',
          'Exercise Notifications',
          channelDescription: 'Notifications for exercise reminders',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'Exercise Reminder',
          showWhen: true,
          enableVibration: true,
          playSound: true,
          icon: '@mipmap/ic_launcher',
        );
    
    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.active,
        );
    
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
      macOS: iosNotificationDetails,
    );
    
    int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await flutterLocalNotificationsPlugin.show(
      notificationId,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
    
    developer.log('✅ Notification sent: $title');
  }

  // กำหนดเวลาแจ้งเตือนซ้ำทุก 1 ชั่วโมง พร้อมระบบพัก
  static Future scheduleHourlyNotification({
    required String title,
    required String body,
    required String payload,
    required int startHour, // เริ่มแจ้งเตือนกี่โมง (0-23)
    required int endHour,   // หยุดแจ้งเตือนกี่โมง (0-23)
    required int silentStartHour, // เริ่มช่วงห้ามแจ้งเตือน (0-23)
    required int silentEndHour,   // สิ้นสุดช่วงห้ามแจ้งเตือน (0-23)
  }) async {
    // ยกเลิกการแจ้งเตือนเก่าทั้งหมด
    await flutterLocalNotificationsPlugin.cancelAll();
    developer.log('🗑️ Cleared all previous notifications');
    
    int scheduledCount = 0;
    
    // สร้างการแจ้งเตือนสำหรับแต่ละชั่วโมง
    for (int hour = 0; hour < 24; hour++) {
      // เช็คว่าอยู่ในช่วงเวลาที่อนุญาต
      bool isInAllowedTime = _isHourBetween(hour, startHour, endHour);
      // เช็คว่าไม่อยู่ในช่วงเวลาห้ามแจ้งเตือน
      bool isNotInSilentTime = !_isHourBetween(hour, silentStartHour, silentEndHour);
      
      if (isInAllowedTime && isNotInSilentTime) {
        await _scheduleNotificationAtHour(
          id: hour,
          title: title,
          body: body,
          payload: payload,
          hour: hour,
        );
        scheduledCount++;
      }
    }
    
    developer.log('⏰ Scheduled $scheduledCount hourly notifications');
  }
  
  // Helper: เช็คว่าชั่วโมงอยู่ในช่วงที่กำหนดหรือไม่
  static bool _isHourBetween(int hour, int startHour, int endHour) {
    if (startHour <= endHour) {
      return hour >= startHour && hour <= endHour;
    } else {
      // กรณีข้ามวัน เช่น 22:00 - 06:00
      return hour >= startHour || hour <= endHour;
    }
  }
  
  // Helper: สร้างการแจ้งเตือนสำหรับชั่วโมงเฉพาะ
  static Future _scheduleNotificationAtHour({
    required int id,
    required String title,
    required String body,
    required String payload,
    required int hour,
  }) async {
    final AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'hourly_exercise_channel',
          'Hourly Exercise Notifications',
          channelDescription: 'Hourly reminders for exercise',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          enableVibration: true,
          playSound: true,
          icon: '@mipmap/ic_launcher',
        );
    
    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.active,
        );
    
    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
      macOS: iosNotificationDetails,
    );

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        "$body - ${hour.toString().padLeft(2, '0')}:00 น.",
        _nextInstanceOfHour(hour),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // ทำซ้ำทุกวัน
        payload: payload,
      );
      developer.log('📅 Scheduled notification for $hour:00');
    } catch (e) {
      developer.log('❌ Error scheduling notification for $hour:00: $e');
    }
  }
  
  // Helper: หาเวลาถัดไปของชั่วโมงที่กำหนด
  static tz.TZDateTime _nextInstanceOfHour(int hour) {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(Duration(days: 1));
      }
      return scheduledDate;
    } catch (e) {
      developer.log('⚠️ Timezone error, using UTC: $e');
      // Fallback to UTC if local timezone fails
      final now = tz.TZDateTime.now(tz.UTC);
      var scheduledDate = tz.TZDateTime(tz.UTC, now.year, now.month, now.day, hour);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(Duration(days: 1));
      }
      return scheduledDate;
    }
  }
  
  // ยกเลิกการแจ้งเตือนทั้งหมด
  static Future cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    developer.log('🗑️ Cancelled all notifications');
  }

  // ยกเลิกการแจ้งเตือนเฉพาะ ID
  static Future cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
    developer.log('🗑️ Cancelled notification ID: $id');
  }

  // แสดงการแจ้งเตือนแบบข้อความยาว
  static Future showBigTextNotification({
    required int id,
    required String title,
    required String body,
    required String bigText,
    required String payload,
  }) async {
    final AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'big_text_exercise_channel',
          'Big Text Exercise Notifications',
          channelDescription: 'Detailed exercise notifications',
          importance: Importance.max,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(
            bigText,
            htmlFormatBigText: true,
            contentTitle: title,
            htmlFormatContentTitle: true,
            summaryText: 'แตะเพื่อดูรายละเอียด',
            htmlFormatSummaryText: true,
          ),
          enableVibration: true,
          playSound: true,
        );
    
    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.active,
        );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
      macOS: iosNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
    
    developer.log('✅ Big text notification sent: $title');
  }

  // แสดงการแจ้งเตือนพร้อมปุ่ม Action
  static Future showActionNotification({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    final AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'action_exercise_channel',
          'Action Exercise Notifications',
          channelDescription: 'Exercise notifications with actions',
          importance: Importance.max,
          priority: Priority.high,
          actions: [
            AndroidNotificationAction(
              'start_exercise',
              'เริ่มออกกำลังกาย',
              icon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            ),
            AndroidNotificationAction(
              'snooze',
              'เลื่อน 10 นาที',
              cancelNotification: false,
            ),
          ],
          enableVibration: true,
          playSound: true,
        );
    
    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.active,
        );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
      macOS: iosNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
    
    developer.log('✅ Action notification sent: $title');
  }

  // Get pending notifications count
  static Future<int> getPendingNotificationsCount() async {
    final List<PendingNotificationRequest> pendingRequests = 
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    return pendingRequests.length;
  }

  // Get all pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }
}