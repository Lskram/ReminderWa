// lib/controller/time_controllers.dart
import 'package:get/get.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:noti/model/presets_ex_models.dart';

class ReminderItem {
  int id;
  String title;
  int startHour;
  int startMinute;
  int startSecond;
  int endHour;
  int endMinute;
  int endSecond;
  List<BodyArea> selectedBodyAreas;
  int restStartHour;
  int restStartMinute;
  int restStartSecond;
  int restEndHour;
  int restEndMinute;
  int restEndSecond;
  bool isActive;

  ReminderItem({
    required this.id,
    required this.title,
    required this.startHour,
    this.startMinute = 0,
    this.startSecond = 0,
    required this.endHour,
    this.endMinute = 0,
    this.endSecond = 0,
    required this.selectedBodyAreas,
    required this.restStartHour,
    this.restStartMinute = 0,
    this.restStartSecond = 0,
    required this.restEndHour,
    this.restEndMinute = 0,
    this.restEndSecond = 0,
    this.isActive = true,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'startHour': startHour,
      'startMinute': startMinute,
      'startSecond': startSecond,
      'endHour': endHour,
      'endMinute': endMinute,
      'endSecond': endSecond,
      'selectedBodyAreas': selectedBodyAreas.map((area) => area.id).toList(),
      'restStartHour': restStartHour,
      'restStartMinute': restStartMinute,
      'restStartSecond': restStartSecond,
      'restEndHour': restEndHour,
      'restEndMinute': restEndMinute,
      'restEndSecond': restEndSecond,
      'isActive': isActive,
    };
  }

  // Create from JSON
  factory ReminderItem.fromJson(Map<String, dynamic> json) {
    List<int> areaIds = List<int>.from(json['selectedBodyAreas']);
    List<BodyArea> areas = bodyAreas.where((area) => areaIds.contains(area.id)).toList();
    
    return ReminderItem(
      id: json['id'],
      title: json['title'],
      startHour: json['startHour'],
      startMinute: json['startMinute'] ?? 0,
      startSecond: json['startSecond'] ?? 0,
      endHour: json['endHour'],
      endMinute: json['endMinute'] ?? 0,
      endSecond: json['endSecond'] ?? 0,
      selectedBodyAreas: areas,
      restStartHour: json['restStartHour'],
      restStartMinute: json['restStartMinute'] ?? 0,
      restStartSecond: json['restStartSecond'] ?? 0,
      restEndHour: json['restEndHour'],
      restEndMinute: json['restEndMinute'] ?? 0,
      restEndSecond: json['restEndSecond'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }

  // Helper methods for time formatting
  String get startTimeFormatted => 
    '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}:${startSecond.toString().padLeft(2, '0')}';
  
  String get endTimeFormatted => 
    '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}:${endSecond.toString().padLeft(2, '0')}';
  
  String get restStartTimeFormatted => 
    '${restStartHour.toString().padLeft(2, '0')}:${restStartMinute.toString().padLeft(2, '0')}:${restStartSecond.toString().padLeft(2, '0')}';
  
  String get restEndTimeFormatted => 
    '${restEndHour.toString().padLeft(2, '0')}:${restEndMinute.toString().padLeft(2, '0')}:${restEndSecond.toString().padLeft(2, '0')}';
}

class ClockController extends GetxController {
  static const String _reminderKey = 'saved_reminders';
  var reminders = <ReminderItem>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadReminders();
  }

  // Load reminders from storage
  Future<void> _loadReminders() async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final String? reminderJson = prefs.getString(_reminderKey);
      
      if (reminderJson != null) {
        final List<dynamic> decoded = jsonDecode(reminderJson);
        reminders.value = decoded.map((item) => ReminderItem.fromJson(item)).toList();
        print('✅ Loaded ${reminders.length} reminders from storage');
      } else {
        // Default reminder if none exists
        reminders.value = [
          ReminderItem(
            id: 1,
            title: 'การแจ้งเตือนเริ่มต้น',
            startHour: 8,
            startMinute: 0,
            startSecond: 0,
            endHour: 18,
            endMinute: 0,
            endSecond: 0,
            selectedBodyAreas: [bodyAreas[2], bodyAreas[3]], // คอ, บ่าไหล่
            restStartHour: 12,
            restStartMinute: 0,
            restStartSecond: 0,
            restEndHour: 13,
            restEndMinute: 0,
            restEndSecond: 0,
            isActive: true,
          ),
        ];
        await _saveReminders();
        print('✅ Created default reminder');
      }
    } catch (e) {
      print('❌ Error loading reminders: $e');
      // Fallback to default
      reminders.value = [
        ReminderItem(
          id: 1,
          title: 'การแจ้งเตือนเริ่มต้น',
          startHour: 8,
          endHour: 18,
          selectedBodyAreas: [bodyAreas[2], bodyAreas[3]],
          restStartHour: 12,
          restEndHour: 13,
          isActive: true,
        ),
      ];
    } finally {
      isLoading.value = false;
    }
  }

  // Save reminders to storage
  Future<void> _saveReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(reminders.map((item) => item.toJson()).toList());
      await prefs.setString(_reminderKey, encoded);
      print('✅ Saved ${reminders.length} reminders to storage');
    } catch (e) {
      print('❌ Error saving reminders: $e');
    }
  }

  void addReminder(ReminderItem reminder) {
    reminders.add(reminder);
    _saveReminders();
    print('✅ Added reminder: ${reminder.title}');
  }

  void updateReminder(int index, ReminderItem reminder) {
    if (index >= 0 && index < reminders.length) {
      reminders[index] = reminder;
      _saveReminders();
      print('✅ Updated reminder at index $index: ${reminder.title}');
    }
  }

  void deleteReminder(int index) {
    if (index >= 0 && index < reminders.length) {
      String title = reminders[index].title;
      reminders.removeAt(index);
      _saveReminders();
      print('✅ Deleted reminder: $title');
    }
  }

  void toggleReminder(int index, bool isActive) {
    if (index >= 0 && index < reminders.length) {
      reminders[index].isActive = isActive;
      _saveReminders();
      print('✅ Toggled reminder ${reminders[index].title}: $isActive');
    }
  }

  // Get active reminders count
  int get activeRemindersCount => reminders.where((r) => r.isActive).length;

  // Clear all reminders
  void clearAllReminders() {
    reminders.clear();
    _saveReminders();
    print('✅ Cleared all reminders');
  }

  // Helper method to check if a time is within working hours
  bool isWithinWorkingHours(ReminderItem reminder, DateTime time) {
    int currentTotalSeconds = time.hour * 3600 + time.minute * 60 + time.second;
    int startTotalSeconds = reminder.startHour * 3600 + reminder.startMinute * 60 + reminder.startSecond;
    int endTotalSeconds = reminder.endHour * 3600 + reminder.endMinute * 60 + reminder.endSecond;
    
    if (startTotalSeconds <= endTotalSeconds) {
      return currentTotalSeconds >= startTotalSeconds && currentTotalSeconds <= endTotalSeconds;
    } else {
      // Handle overnight periods
      return currentTotalSeconds >= startTotalSeconds || currentTotalSeconds <= endTotalSeconds;
    }
  }

  // Helper method to check if a time is within rest period
  bool isWithinRestPeriod(ReminderItem reminder, DateTime time) {
    int currentTotalSeconds = time.hour * 3600 + time.minute * 60 + time.second;
    int restStartTotalSeconds = reminder.restStartHour * 3600 + reminder.restStartMinute * 60 + reminder.restStartSecond;
    int restEndTotalSeconds = reminder.restEndHour * 3600 + reminder.restEndMinute * 60 + reminder.restEndSecond;
    
    if (restStartTotalSeconds <= restEndTotalSeconds) {
      return currentTotalSeconds >= restStartTotalSeconds && currentTotalSeconds <= restEndTotalSeconds;
    } else {
      // Handle overnight periods
      return currentTotalSeconds >= restStartTotalSeconds || currentTotalSeconds <= restEndTotalSeconds;
    }
  }
}