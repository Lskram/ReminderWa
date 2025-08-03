import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotifications {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Initialize the notification plugin for Android
  static Future<void> init() async {
    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('app_icon');

    // Combined initialization settings (Android only)
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // Initialize the plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );
  }

  // Handle notification taps when app is running
  static void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    
    if (payload != null) {
      debugPrint('Notification payload: $payload');
      // Handle navigation or other actions based on payload
      await _handleNotificationAction(payload);
    }
  }

  // Handle notification action based on payload
  static Future<void> _handleNotificationAction(String payload) async {
    try {
      debugPrint('Processing notification action: $payload');
      
      // Add your navigation logic here
      // Example: Navigate to specific screen based on payload
      // Navigator.pushNamed(navigatorKey.currentContext!, '/notification-detail', arguments: payload);
      
    } catch (e) {
      debugPrint('Error handling notification action: $e');
    }
  }

  // Request notification permissions for Android 13+
  static Future<bool?> requestPermissions() async {
    return await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Show a notification with big text style - Main feature!
  static Future<void> showBigTextNotification({
    required int id,
    required String title,
    required String body,
    required String bigText,
    String? payload,
    String? icon,
    Importance importance = Importance.max,
    Priority priority = Priority.high,
  }) async {
    final AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'big_text_channel',
      'Big Text Notifications',
      channelDescription: 'Notifications with expandable big text',
      importance: importance,
      priority: priority,
      icon: icon,
      styleInformation: BigTextStyleInformation(
        bigText,
        contentTitle: title,
        summaryText: 'แตะเพื่อดูเพิ่มเติม',
        htmlFormatBigText: true,
        htmlFormatContentTitle: true,
        htmlFormatSummaryText: true,
      ),
      showWhen: true,
      when: DateTime.now().millisecondsSinceEpoch,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  // Cancel a specific notification
  static Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  // Check if app was launched from notification
  static Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async {
    return await _flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  }

  // Create notification channel (for Android 8.0+)
  static Future<void> createNotificationChannel({
    required String channelId,
    required String channelName,
    String? channelDescription,
    Importance importance = Importance.defaultImportance,
  }) async {
    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: importance,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }
}

// Simplified helper class focused on big text notifications
class NotificationHelper {
  // Initialize notifications in main.dart
  static Future<void> initialize() async {
    await LocalNotifications.init();
    
    // Request permissions for Android 13+
    await LocalNotifications.requestPermissions();
    
    // Create big text notification channel
    await LocalNotifications.createNotificationChannel(
      channelId: 'big_text_channel',
      channelName: 'ข้อความยาว',
      channelDescription: 'การแจ้งเตือนแบบข้อความยาวที่สามารถขยายได้',
      importance: Importance.high,
    );
  }

  // Main method for showing big text notifications
  static Future<void> showBigTextNotification({
    required String title,
    required String body,
    required String bigText,
    String? payload,
    int? customId,
  }) async {
    await LocalNotifications.showBigTextNotification(
      id: customId ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      bigText: bigText,
      payload: payload,
      importance: Importance.max,
      priority: Priority.high,
    );
  }

  // Quick method for timer notifications
  static Future<void> showTimerNotification({
    required String timerType,
    String? customMessage,
    String? payload,
  }) async {
    final now = DateTime.now();
    final timeString = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';

    await showBigTextNotification(
      title: '📝 ข้อความจาก $timerType',
      body: 'แตะเพื่อดูข้อความเต็ม...',
      bigText: customMessage ?? 
          '🎉 สวัสดีจาก $timerType!\n\n'
          '✨ นี่คือการแจ้งเตือนแบบข้อความยาวที่คุณชอบ\n\n'
          '📋 รายละเอียด:\n'
          '• เวลาที่ส่ง: $timeString\n'
          '• ประเภท: $timerType\n'
          '• สถานะ: ทำงานปกติ ✅\n\n'
          '💡 เคล็ดลับ: คุณสามารถขยายการแจ้งเตือนนี้เพื่อดูข้อความทั้งหมด\n\n'
          '🚀 ขอบคุณที่ใช้แอปของเรา!\n\n'
          '⏰ วันที่: ${now.day}/${now.month}/${now.year}\n'
          '📱 Notification ID: ${DateTime.now().millisecondsSinceEpoch ~/ 1000}',
      payload: payload ?? 'timer_notification_$timerType',
    );
  }

  // Method to cancel all notifications (useful for cleanup)
  static Future<void> clearAllNotifications() async {
    await LocalNotifications.cancelAllNotifications();
  }
}