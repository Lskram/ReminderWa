// lib/main.dart (อัปเดตสำหรับ Background Support)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/tab_Nav_home-screen.dart';
import 'screens/time-side/time_notifications.dart';
import 'services/background_service.dart';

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
  // Request notification permission
  await Permission.notification.request();
  
  // Request exact alarm permission (Android 12+)
  if (await Permission.scheduleExactAlarm.isDenied) {
    await Permission.scheduleExactAlarm.request();
  }
  
  // Request battery optimization exemption
  await Permission.ignoreBatteryOptimizations.request();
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