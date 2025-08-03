// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/tab-home-screen.dart';
import 'services/notification_service.dart'; // เพิ่มบรรทัดนี้

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // เพิ่มบรรทัดนี้
  
  // เริ่มต้น notification service
  await NotificationService.initialize(); // เพิ่มบรรทัดนี้
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'My App',
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false, // ซ่อน debug banner
    );
  }
}