// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/tab-home-screen.dart';

void main() {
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