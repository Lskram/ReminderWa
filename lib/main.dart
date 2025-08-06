// lib/main.dart (Enhanced Kill-proof Version with Comprehensive Setup)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/tab_Nav_home-screen.dart';
import 'screens/time-side/time_notifications.dart';
import 'services/background_service.dart';
import 'dart:developer' as developer;
import 'dart:io';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  developer.log('🚀 Starting Exercise Timer App...');
  
  // Request all necessary permissions
  await _requestAllPermissions();
  
  // Initialize core services
  await _initializeServices();
  
  // Check for reboot recovery
  await _checkRebootRecovery();
  
  runApp(MyApp());
}

Future<void> _requestAllPermissions() async {
  developer.log('🔐 Requesting permissions...');
  
  try {
    // Basic permissions
    Map<Permission, PermissionStatus> permissions = await [
      Permission.notification,
      Permission.scheduleExactAlarm,
      Permission.ignoreBatteryOptimizations,
      Permission.systemAlertWindow,
    ].request();

    // Android-specific permissions
    if (Platform.isAndroid) {
      await [
        Permission.requestInstallPackages,
        Permission.accessNotificationPolicy,
      ].request();
    }

    // Check results
    for (var entry in permissions.entries) {
      String status = entry.value.isGranted ? '✅' : '❌';
      developer.log('$status ${entry.key.toString().split('.').last}');
    }

    // Special handling for battery optimization
    bool isIgnoring = await Permission.ignoreBatteryOptimizations.isGranted;
    if (!isIgnoring) {
      developer.log('⚠️ Battery optimization not disabled');
      developer.log('💡 Manual setup required: Settings > Apps > [App] > Battery > Don\'t optimize');
    }

    // Special handling for exact alarm (Android 12+)
    if (Platform.isAndroid) {
      bool exactAlarm = await Permission.scheduleExactAlarm.isGranted;
      if (!exactAlarm) {
        developer.log('⚠️ Exact alarm permission required for Android 12+');
      }
    }

  } catch (e) {
    developer.log('❌ Error requesting permissions: $e');
  }
}

Future<void> _initializeServices() async {
  developer.log('⚙️ Initializing services...');
  
  try {
    // Initialize Local Notifications (Priority 1)
    await LocalNotifications.init();
    developer.log('✅ Local Notifications initialized');

    // Initialize Background Service (Priority 2)
    await BackgroundService.initialize();
    developer.log('✅ Background Service initialized');

    // Test notification system
    await _testNotificationSystem();

  } catch (e) {
    developer.log('❌ Error initializing services: $e');
  }
}

Future<void> _checkRebootRecovery() async {
  developer.log('🔄 Checking reboot recovery...');
  
  try {
    final prefs = await SharedPreferences.getInstance();
    bool wasRebootTest = prefs.getBool('reboot_test_active') ?? false;
    
    if (wasRebootTest) {
      String testTime = prefs.getString('reboot_test_time') ?? '';
      developer.log('📱 Reboot test detected - set at: $testTime');
      
      // Mark recovery
      await prefs.setBool('reboot_recovery_successful', true);
      await prefs.setString('reboot_recovery_time', DateTime.now().toIso8601String());
      
      // Restart background services
      await BackgroundService.scheduleBackgroundReminders();
      
      developer.log('✅ Reboot recovery completed - background services restarted');
    }

    // Check if there are active reminders to restore
    final String? activeReminders = prefs.getString('active_reminders');
    if (activeReminders != null) {
      developer.log('📋 Found active reminders - will restore background services');
      // Auto-restart background services if there were active reminders
      Future.delayed(Duration(seconds: 3), () async {
        await BackgroundService.scheduleBackgroundReminders();
        developer.log('🔄 Background services auto-restored');
      });
    }

  } catch (e) {
    developer.log('❌ Error in reboot recovery: $e');
  }
}

Future<void> _testNotificationSystem() async {
  try {
    // Test basic notification capability
    int testCount = await LocalNotifications.getPendingNotificationsCount();
    developer.log('📊 Current pending notifications: $testCount');

    // Create a log entry for app startup
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('notification_history') ?? [];
    
    String startupEntry = '📱 App Started: ${DateTime.now().toString().substring(0, 19)}';
    history.insert(0, startupEntry);
    
    // Keep only last 20 entries
    if (history.length > 20) {
      history = history.take(20).toList();
    }
    
    await prefs.setStringList('notification_history', history);
    
    developer.log('✅ Notification system test completed');
    
  } catch (e) {
    developer.log('❌ Error testing notification system: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Exercise Timer - Kill-Proof Edition',
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Global error handling
      builder: (context, widget) {
        ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
          return Container(
            color: Colors.red.shade100,
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'เกิดข้อผิดพลาด',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'กรุณารีสตาร์ทแอป',
                  style: TextStyle(fontSize: 14),
                ),
                if (errorDetails.exception.toString().length < 200) ...[
                  SizedBox(height: 16),
                  Text(
                    errorDetails.exception.toString(),
                    style: TextStyle(fontSize: 10, color: Colors.red.shade700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          );
        };
        return widget!;
      },
    );
  }
}

// Global exception handler
class GlobalErrorHandler {
  static void handleError(dynamic error, StackTrace stackTrace) {
    developer.log('❌ Global Error: $error');
    developer.log('📍 Stack Trace: $stackTrace');
    
    // Log to SharedPreferences for debugging
    _logErrorToStorage(error.toString(), stackTrace.toString());
  }

  static Future<void> _logErrorToStorage(String error, String stackTrace) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> errorHistory = prefs.getStringList('error_history') ?? [];
      
      String errorEntry = '❌ ${DateTime.now().toString().substring(0, 19)}: $error';
      errorHistory.insert(0, errorEntry);
      
      if (errorHistory.length > 10) {
        errorHistory = errorHistory.take(10).toList();
      }
      
      await prefs.setStringList('error_history', errorHistory);
    } catch (e) {
      developer.log('❌ Failed to log error to storage: $e');
    }
  }
}