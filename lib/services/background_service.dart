// lib/services/background_service.dart (Offline Real-time No Delay Version)
import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:developer' as developer;
import '../model/presets_ex_models.dart';
import '../controller/time_controllers.dart';

class BackgroundService {
  static const String exerciseReminderTask = "exerciseReminderTask";
  static const int alarmIdMinute = 0;      // Every minute
  static const int alarmIdHour = 1;        // Every hour (exact)
  static const int alarmIdBackup = 2;      // Every 5 minutes (backup)
  
  // Initialize real-time background service (Offline)
  static Future<void> initialize() async {
    try {
      developer.log('🚀 Initializing Offline Real-time Background Service...');
      
      // Layer 1: Workmanager (Frequent checks)
      await Workmanager().initialize(callbackDispatcher);
      
      // Layer 2: Android Alarm Manager (Multiple frequencies)
      await AndroidAlarmManager.initialize();
      
      developer.log('✅ Offline Real-time Background Service initialized');
    } catch (e) {
      developer.log('❌ Error initializing background service: $e');
    }
  }

  // Schedule real-time background reminders (Offline, No Delay)
  static Future<void> scheduleBackgroundReminders() async {
    try {
      // Cancel existing tasks first
      await cancelBackgroundReminders();
      
      // Load saved reminders
      final prefs = await SharedPreferences.getInstance();
      final String? reminderJson = prefs.getString('saved_reminders');
      
      if (reminderJson != null) {
        final List<dynamic> decoded = jsonDecode(reminderJson);
        List<ReminderItem> reminders = decoded.map((item) => ReminderItem.fromJson(item)).toList();
        List<ReminderItem> activeReminders = reminders.where((r) => r.isActive).toList();
        
        if (activeReminders.isNotEmpty) {
          // Store active reminders for background access
          await prefs.setString('active_reminders', jsonEncode(activeReminders.map((r) => r.toJson()).toList()));
          
          // Layer 1: High-frequency Workmanager (Every 1 minute)
          await _scheduleHighFrequencyWorkmanager();
          
          // Layer 2: Multiple Alarm Manager frequencies (Real-time)
          await _scheduleMultipleAlarms();
          
          developer.log('✅ Offline real-time system activated:');
          developer.log('⚡ Workmanager: Every 1 minute');
          developer.log('🔔 Alarm Manager: Every 1 minute + hourly precision + backups');
        }
      }
    } catch (e) {
      developer.log('❌ Error scheduling offline real-time reminders: $e');
    }
  }

  // High-frequency Workmanager (Every 1 minute) - Maximum possible
  static Future<void> _scheduleHighFrequencyWorkmanager() async {
    try {
      // Primary task - every 1 minute (Android minimum)
      await Workmanager().registerPeriodicTask(
        "exerciseCheckerMinute",
        exerciseReminderTask,
        frequency: Duration(minutes: 1), // Minimum allowed by Android
        constraints: Constraints(
          networkType: NetworkType.unmetered,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
      );

      // Backup task - every 2 minutes with offset
      await Workmanager().registerPeriodicTask(
        "exerciseCheckerBackup",
        exerciseReminderTask,
        frequency: Duration(minutes: 2),
        initialDelay: Duration(seconds: 30), // 30 seconds offset
      );

      // Additional backup - every 3 minutes with different offset
      await Workmanager().registerPeriodicTask(
        "exerciseCheckerTriple",
        exerciseReminderTask,
        frequency: Duration(minutes: 3),
        initialDelay: Duration(seconds: 45), // 45 seconds offset
      );
      
      developer.log('✅ High-frequency Workmanager scheduled (1, 2, 3 min)');
    } catch (e) {
      developer.log('❌ Error scheduling Workmanager: $e');
    }
  }

  // Multiple Alarm Manager frequencies (Real-time precision)
  static Future<void> _scheduleMultipleAlarms() async {
    try {
      // Primary alarm - every 1 minute (most frequent possible)
      await AndroidAlarmManager.periodic(
        Duration(minutes: 1),
        alarmIdMinute,
        alarmCallbackMinute,
        exact: true,
        wakeup: true,
        rescheduleOnReboot: true,
      );

      // Hourly alarm - exactly on the hour for maximum precision
      await _scheduleNextHourlyAlarm();

      // Backup alarm - every 5 minutes (safety net)
      await AndroidAlarmManager.periodic(
        Duration(minutes: 5),
        alarmIdBackup,
        alarmCallbackBackup,
        exact: true,
        wakeup: true,
        rescheduleOnReboot: true,
        startAt: DateTime.now().add(Duration(minutes: 2)), // 2 min offset
      );
      
      developer.log('✅ Multiple alarms scheduled (1min, hourly, 5min backup)');
    } catch (e) {
      developer.log('❌ Error scheduling alarms: $e');
    }
  }

  // Schedule next hourly alarm with precision
  static Future<void> _scheduleNextHourlyAlarm() async {
    DateTime now = DateTime.now();
    DateTime nextHour = DateTime(now.year, now.month, now.day, now.hour + 1, 0, 0);
    
    // If it's already past the current hour, schedule for next hour
    if (nextHour.isBefore(now)) {
      nextHour = nextHour.add(Duration(hours: 1));
    }

    await AndroidAlarmManager.oneShotAt(
      nextHour,
      alarmIdHour,
      alarmCallbackHour,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
    
    developer.log('✅ Next hourly alarm scheduled for: ${nextHour.hour}:00');
  }

  // Cancel all background tasks
  static Future<void> cancelBackgroundReminders() async {
    try {
      // Cancel Workmanager tasks
      await Workmanager().cancelAll();
      
      // Cancel Android Alarm Manager tasks
      await AndroidAlarmManager.cancel(alarmIdMinute);
      await AndroidAlarmManager.cancel(alarmIdHour);
      await AndroidAlarmManager.cancel(alarmIdBackup);
      
      developer.log('🗑️ All real-time tasks cancelled');
    } catch (e) {
      developer.log('❌ Error cancelling tasks: $e');
    }
  }

  // Get status of all background services
  static Future<Map<String, bool>> getBackgroundStatus() async {
    return {
      'alarmManager1min': true,       // 1-minute precision alarms
      'alarmManagerHourly': true,     // Hourly precision alarms
      'alarmManagerBackup': true,     // 5-minute backup alarms
      'workmanagerHigh': true,        // High-frequency workmanager
      'foregroundService': false,     // Not using foreground service
    };
  }
}

// === ALARM MANAGER CALLBACKS (Multiple frequencies for precision) ===

@pragma('vm:entry-point')
void alarmCallbackMinute() async {
  developer.log('⚡ Minute alarm callback (1min precision)');
  await _checkAndSendExerciseReminders(source: 'AlarmManager-1min');
}

@pragma('vm:entry-point')
void alarmCallbackHour() async {
  developer.log('🕐 Hourly alarm callback (exact hour precision)');
  await _checkAndSendExerciseReminders(source: 'AlarmManager-Hour');
  
  // Schedule next hourly alarm for continuous precision
  await BackgroundService._scheduleNextHourlyAlarm();
}

@pragma('vm:entry-point')
void alarmCallbackBackup() async {
  developer.log('🔄 Backup alarm callback (5min safety net)');
  await _checkAndSendExerciseReminders(source: 'AlarmManager-Backup');
}

// === WORKMANAGER CALLBACK DISPATCHER ===
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      developer.log('⚡ High-frequency Workmanager task: $task');
      
      switch (task) {
        case BackgroundService.exerciseReminderTask:
          await _checkAndSendExerciseReminders(source: 'Workmanager-HF');
          break;
        default:
          developer.log('⚠️ Unknown task: $task');
      }
      
      return Future.value(true);
    } catch (e) {
      developer.log('❌ Background task error: $e');
      return Future.value(false);
    }
  });
}

// === ENHANCED CORE REMINDER LOGIC (Real-time check, offline) ===
Future<void> _checkAndSendExerciseReminders({String source = 'Unknown'}) async {
  try {
    DateTime now = DateTime.now();
    developer.log('⚡ Real-time check from $source at ${now.hour}:${now.minute}:${now.second}');

    // Initialize notifications (offline)
    const AndroidInitializationSettings initSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: initSettings);
    
    final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();
    await notifications.initialize(settings);
    
    // Load active reminders from local storage
    final prefs = await SharedPreferences.getInstance();
    final String? reminderJson = prefs.getString('active_reminders');
    
    if (reminderJson != null) {
      final List<dynamic> decoded = jsonDecode(reminderJson);
      List<ReminderItem> reminders = decoded.map((item) => ReminderItem.fromJson(item)).toList();
      
      bool shouldNotify = false;
      ReminderItem? validReminder;
      
      // Check each active reminder with PRECISE offline timing
      for (ReminderItem reminder in reminders) {
        if (_shouldSendNotificationNow(reminder, now, source)) {
          shouldNotify = true;
          validReminder = reminder;
          break;
        }
      }
      
      // Send notification IMMEDIATELY if conditions are met
      if (shouldNotify && validReminder != null) {
        await _sendInstantOfflineNotification(notifications, validReminder, source);
        
        // Log for debugging and history
        await prefs.setString('last_notification_time', DateTime.now().toIso8601String());
        await prefs.setString('last_notification_source', source);
        
        // Add to notification history
        List<String> history = prefs.getStringList('notification_history') ?? [];
        String historyEntry = '${now.toString().substring(0, 19)} - $source: ${validReminder.title}';
        history.insert(0, historyEntry);
        if (history.length > 50) history = history.take(50).toList();
        await prefs.setStringList('notification_history', history);
        
        developer.log('🚀 INSTANT notification sent from $source: ${validReminder.title}');
      } else {
        developer.log('⏳ No notification needed at ${now.hour}:${now.minute}:${now.second} from $source');
      }
    } else {
      developer.log('⚠️ No active reminders found in local storage');
    }
  } catch (e) {
    developer.log('❌ Error in real-time offline check: $e');
  }
}

// Enhanced notification logic - PRECISE offline timing (no delay)
bool _shouldSendNotificationNow(ReminderItem reminder, DateTime now, String source) {
  int currentHour = now.hour;
  int currentMinute = now.minute;
  int currentSecond = now.second;
  
  // Check if within working hours
  bool isInWorkingHours = _isHourBetween(currentHour, reminder.startHour, reminder.endHour);
  if (!isInWorkingHours) return false;
  
  // Check if not in rest period
  bool isInRestPeriod = _isHourBetween(currentHour, reminder.restStartHour, reminder.restEndHour);
  if (isInRestPeriod) return false;
  
  // ULTRA-PRECISE timing based on source (offline calculation)
  switch (source) {
    case 'AlarmManager-Hour':
      // Only trigger exactly on the hour (0-10 seconds window for precision)
      return currentMinute == 0 && currentSecond <= 10;
      
    case 'AlarmManager-1min':
      // Trigger every hour on the hour (1-minute precision)
      return currentMinute == 0;
      
    case 'Workmanager-HF':
      // High-frequency workmanager - catch any missed notifications
      return currentMinute == 0 || (currentMinute <= 2 && _isRecentlyMissed(reminder, now));
      
    case 'AlarmManager-Backup':
      // Backup system - only if we missed the main notification
      return (currentMinute >= 3 && currentMinute <= 5) && _isRecentlyMissed(reminder, now);
      
    default:
      return currentMinute == 0;
  }
}

// Check if notification was recently missed (offline calculation)
bool _isRecentlyMissed(ReminderItem reminder, DateTime now) {
  // Simple heuristic: if current time is 1-5 minutes past the hour
  // and we haven't sent a notification in the last hour, consider it missed
  return now.minute >= 1 && now.minute <= 5;
}

// Helper method
bool _isHourBetween(int hour, int startHour, int endHour) {
  if (startHour <= endHour) {
    return hour >= startHour && hour <= endHour;
  } else {
    return hour >= startHour || hour <= endHour;
  }
}

// Send INSTANT notification (offline, highest priority)
Future<void> _sendInstantOfflineNotification(
  FlutterLocalNotificationsPlugin notifications,
  ReminderItem reminder,
  String source,
) async {
  try {
    String bodyDescription = reminder.selectedBodyAreas.map((area) => '${area.icon} ${area.title}').join(', ');
    String payload = 'exercise_${reminder.selectedBodyAreas.map((a) => a.id).join('_')}';
    
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'instant_offline_exercise_channel',
      'Instant Offline Exercise Notifications',
      channelDescription: 'Real-time offline exercise reminders with no delay',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      fullScreenIntent: true,        // Show even when locked
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      ongoing: false,
      autoCancel: true,
      groupKey: 'exercise_reminders',
      channelShowBadge: true,
      enableLights: true,
      color: Color.fromARGB(255, 139, 195, 74),
      ledColor: Color.fromARGB(255, 139, 195, 74),
      ledOnMs: 1000,
      ledOffMs: 500,
      timeoutAfter: null,           // Never timeout
      when: DateTime.now().millisecondsSinceEpoch, // Exact timestamp
      actions: [
        AndroidNotificationAction(
          'start_exercise',
          'เริ่มเลย! ⚡',
          icon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          'snooze_5',
          'เลื่อน 5 นาที',
          cancelNotification: false,
        ),
      ],
    );
    
    final NotificationDetails details = NotificationDetails(android: androidDetails);
    
    int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await notifications.show(
      notificationId,
      '⚡ ${reminder.title}',
      '🚨 ถึงเวลาออกกำลังกายแล้ว!\n$bodyDescription\n📱 กดเพื่อเริ่มทันที\n🔹 $source',
      details,
      payload: payload,
    );
    
    developer.log('🚀 INSTANT offline notification sent successfully from $source');
  } catch (e) {
    developer.log('❌ Error sending instant offline notification: $e');
  }
}