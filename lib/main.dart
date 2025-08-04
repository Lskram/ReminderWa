// lib/main.dart (Simple Kill-proof Version)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/tab_Nav_home-screen.dart';
import 'screens/time-side/time_notifications.dart';
import 'services/background_service.dart';
import 'dart:developer' as developer;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Request permissions
  await _requestPermissions();
  
  // Initialize services
  await LocalNotifications.init();
  await BackgroundService.initialize();
  
  runApp(MyApp());
}

Future<void> _requestPermissions() async {
  // Basic notification permission
  await Permission.notification.request();
  
  // Exact alarm permission (Android 12+)
  if (await Permission.scheduleExactAlarm.isDenied) {
    await Permission.scheduleExactAlarm.request();
  }
  
  // Battery optimization exemption
  await Permission.ignoreBatteryOptimizations.request();
  
  // System alert window permission (for overlay)
  await Permission.systemAlertWindow.request();
  
  // Show guidance if battery optimization not disabled
  final isIgnoring = await Permission.ignoreBatteryOptimizations.isGranted;
  if (!isIgnoring) {
    developer.log('⚠️ Battery optimization not disabled - notifications may be delayed');
    developer.log('💡 Go to Settings > Apps > [App Name] > Battery > Don\'t optimize');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Exercise Timer App',
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}