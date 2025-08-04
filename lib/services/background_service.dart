// lib/services/background_service.dart (Simple Kill-proof Version)
import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:developer' as developer;
import '../model/presets_ex_models.dart';
import '../controller/time_controllers.dart';

class BackgroundService {
  static const String exerciseReminderTask = "exerciseReminderTask";
  static const int alarmId = 0;
  
  // Initialize background service
  static Future<void> initialize() async {
    // Initialize Workmanager
    await Workmanager().initialize(callbackDispatcher);
    
    // Initialize Android Alarm Manager
    await AndroidAlarmManager.initialize();
    
    developer.log('🔧 Enhanced Background Service initialized');
  }

  // Schedule multiple layers of background reminders
  static Future<void> scheduleBackgroundReminders() async {
    try {
      // Cancel existing tasks
      await cancelBackgroundReminders();
      
      // Load saved reminders
      final prefs = await SharedPreferences.getInstance();
      final String? reminderJson = prefs.getString('saved_reminders');
      
      if (reminderJson != null) {
        final List<dynamic> decoded = jsonDecode(reminderJson);
        List<ReminderItem> reminders = decoded.map((item) => ReminderItem.fromJson(item)).toList();
        List<ReminderItem> activeReminders = reminders.where((r) => r.isActive).toList();
        
        if (activeReminders.isNotEmpty) {
          // Layer 1: Workmanager (ทุก 15 นาที)
          await Workmanager().registerPeriodicTask(
            "exerciseChecker",
            exerciseReminderTask,
            frequency: Duration(minutes: 15),
          );
          
          // Layer 2: Android Alarm Manager (ทุก 3 นาที - แม้แอป kill)
          await AndroidAlarmManager.periodic(
            Duration(minutes: 3),
            alarmId,
            alarmCallback,
            exact: true,
            wakeup: true,
            rescheduleOnReboot: true,
          );
          
          developer.log('✅ Multi-layer background reminders scheduled for ${activeReminders.length} active reminders');
        }
      }
    } catch (e) {
      developer.log('❌ Error scheduling background reminders: $e');
    }
  }
  
  // Cancel all background tasks
  static Future<void> cancelBackgroundReminders() async {
    await Workmanager().cancelAll();
    await AndroidAlarmManager.cancel(alarmId);
    developer.log('🗑️ All background tasks cancelled');
  }
}

// Android Alarm Manager callback (ทำงานแม้แอป kill)
@pragma('vm:entry-point')
void alarmCallback() async {
  developer.log('⏰ Alarm callback triggered - checking reminders');
  await _checkAndSendExerciseReminders();
}

// Background task callback dispatcher
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      developer.log('🔄 Workmanager task executing: $task');
      
      switch (task) {
        case BackgroundService.exerciseReminderTask:
          await _checkAndSendExerciseReminders();
          break;
      }
      
      return Future.value(true);
    } catch (e) {
      developer.log('❌ Background task error: $e');
      return Future.value(false);
    }
  });
}

// Check if it's time to send exercise reminders
Future<void> _checkAndSendExerciseReminders() async {
  try {
    // Initialize local notifications in background
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    
    final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();
    await notifications.initialize(initializationSettings);
    
    // Load reminders from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final String? reminderJson = prefs.getString('saved_reminders');
    
    if (reminderJson != null) {
      final List<dynamic> decoded = jsonDecode(reminderJson);
      List<ReminderItem> reminders = decoded.map((item) => ReminderItem.fromJson(item)).toList();
      
      DateTime now = DateTime.now();
      bool shouldNotify = false;
      ReminderItem? validReminder;
      
      // Check each active reminder
      for (ReminderItem reminder in reminders.where((r) => r.isActive)) {
        if (_shouldSendNotification(reminder, now)) {
          shouldNotify = true;
          validReminder = reminder;
          break;
        }
      }
      
      // Send notification if conditions are met
      if (shouldNotify && validReminder != null) {
        await _sendBackgroundNotification(notifications, validReminder);
        developer.log('✅ Background notification sent for: ${validReminder.title}');
      } else {
        developer.log('⏳ No notification needed at ${now.hour}:${now.minute}');
      }
    }
  } catch (e) {
    developer.log('❌ Error in background reminder check: $e');
  }
}

// Check if notification should be sent (more frequent checks)
bool _shouldSendNotification(ReminderItem reminder, DateTime now) {
  int currentHour = now.hour;
  int currentMinute = now.minute;
  
  // Check if it's within working hours
  bool isInWorkingHours = _isHourBetween(currentHour, reminder.startHour, reminder.endHour);
  if (!isInWorkingHours) return false;
  
  // Check if it's not in rest period
  bool isInRestPeriod = _isHourBetween(currentHour, reminder.restStartHour, reminder.restEndHour);
  if (isInRestPeriod) return false;
  
  // Send notification more frequently: every 15 minutes (0, 15, 30, 45)
  return currentMinute % 15 == 0;
}

// Helper method to check if hour is between range
bool _isHourBetween(int hour, int startHour, int endHour) {
  if (startHour <= endHour) {
    return hour >= startHour && hour <= endHour;
  } else {
    return hour >= startHour || hour <= endHour;
  }
}

// Send background notification (enhanced for kill-proof)
Future<void> _sendBackgroundNotification(
  FlutterLocalNotificationsPlugin notifications,
  ReminderItem reminder,
) async {
  String bodyDescription = reminder.selectedBodyAreas.map((area) => '${area.icon} ${area.title}').join(', ');
  String payload = 'exercise_${reminder.selectedBodyAreas.map((a) => a.id).join('_')}';
  
  const AndroidNotificationDetails androidNotificationDetails =
      AndroidNotificationDetails(
        'background_exercise_channel',
        'Background Exercise Reminders',
        channelDescription: 'Exercise reminders sent in background',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        icon: '@mipmap/ic_launcher',
        fullScreenIntent: true, // แสดงแม้หน้าจอปิด
        category: AndroidNotificationCategory.alarm, // ทำให้สำคัญขึ้น
        visibility: NotificationVisibility.public, // แสดงบน lock screen
        ongoing: false,
        autoCancel: true,
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      );
  
  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidNotificationDetails,
  );
  
  await notifications.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    '🏃‍♂️ ${reminder.title}',
    'ถึงเวลาออกกำลังกาย! $bodyDescription - กดเพื่อเริ่มออกกำลังกาย',
    notificationDetails,
    payload: payload,
  );
}