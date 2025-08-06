// lib/screens/clock_screen.dart (Updated - Only 2 Widgets + Bug Fixes)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noti/screens/clock-side/wigets_ui/clock_display_widget.dart';
import 'package:noti/screens/clock-side/wigets_ui/reminder_list_widget.dart';
import 'dart:async';
import 'package:noti/screens/time-side/time_notifications.dart';
import 'package:noti/screens/todolist_screen.dart' as todo;
import 'package:noti/model/presets_ex_models.dart';
import 'package:noti/controller/time_controllers.dart';
import 'package:noti/services/background_service.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();
  final ClockController controller = Get.put(ClockController());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),
            
            // Main Content - Only 2 Widgets
            Expanded(
              child: ListView(
                children: [
                  // Widget 1: Clock Display
                  ClockDisplayWidget(currentTime: _currentTime),
                  
                  // Widget 2: Reminder List
                  Container(
                    height: 500, // เพิ่มความสูงให้มากขึ้น
                    child: ReminderListWidget(
                      controller: controller,
                      onActivateReminder: _activateReminder,
                      onDeactivateReminder: _deactivateReminder,
                      onEditReminder: _showEditReminderDialog,
                      onDeleteReminder: _deleteReminder,
                    ),
                  ),
                  
                  // Bottom Info
                  _buildBottomInfo(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'นาฬิกาอัจฉริยะ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => _showAddReminderDialog(),
                icon: Icon(Icons.add_alarm, color: Colors.green, size: 28),
                tooltip: 'เพิ่มการแจ้งเตือน',
              ),
              IconButton(
                onPressed: () => Get.to(() => todo.TodoListScreen()),
                icon: Icon(Icons.task_alt, color: Colors.blue, size: 28),
                tooltip: 'รายการออกกำลังกาย',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfo() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // System Status
          Obx(() {
            int activeCount = controller.reminders.where((r) => r.isActive).length;
            return Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: activeCount > 0 ? Colors.green.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: activeCount > 0 ? Colors.green : Colors.grey,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    activeCount > 0 ? Icons.notifications_active : Icons.notifications_off,
                    color: activeCount > 0 ? Colors.green : Colors.grey,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Text(
                    activeCount > 0 
                      ? 'ระบบแจ้งเตือนทำงาน ($activeCount รายการ)'
                      : 'ไม่มีการแจ้งเตือนที่เปิดใช้งาน',
                    style: TextStyle(
                      color: activeCount > 0 ? Colors.green : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }),
          
          SizedBox(height: 8),
          
          // Simple instruction
          Text(
            '+ เพิ่มแจ้งเตือน • 📋 TodoList',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Activate reminder with automatic background service
  void _activateReminder(ReminderItem reminder) async {
    try {
      // Create payload for notification
      String payload = 'exercise_${reminder.selectedBodyAreas.map((a) => a.id).join('_')}';
      String bodyDescription = reminder.selectedBodyAreas.map((area) => '${area.icon} ${area.title}').join(', ');
      
      // Start background services automatically
      await BackgroundService.scheduleBackgroundReminders();
      
      // Schedule normal notifications for when app is open
      await LocalNotifications.scheduleRepeatingHourlyNotification(
        title: '🏃‍♂️ ${reminder.title}',
        body: 'ถึงเวลาออกกำลังกาย! $bodyDescription - กดเพื่อเริ่มออกกำลังกาย',
        payload: payload,
        startHour: reminder.startHour,
        endHour: reminder.endHour,
        silentStartHour: reminder.restStartHour,
        silentEndHour: reminder.restEndHour,
      );
      
      // Show confirmation
      _showActivationSuccess(reminder, bodyDescription);
      
    } catch (e) {
      Get.snackbar(
        '❌ เกิดข้อผิดพลาด',
        'ไม่สามารถเปิดการแจ้งเตือนได้: $e',
        backgroundColor: Colors.red.withValues(alpha: 0.2),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }

  void _showActivationSuccess(ReminderItem reminder, String bodyDescription) {
    DateTime now = DateTime.now();
    int nextHour = _findNextNotificationHour(reminder, now);
    
    Get.snackbar(
      '⏰ เปิดระบบสำเร็จ!',
      'การแจ้งเตือนถัดไป: ${nextHour.toString().padLeft(2, '0')}:00 น.\n'
      'สำหรับ: $bodyDescription\n'
      '(พัก ${reminder.restStartTimeFormatted}-${reminder.restEndTimeFormatted})\n'
      '🔥 ทำงานแม้แอปปิด/รีสตาร์ท',
      backgroundColor: Colors.green.withValues(alpha: 0.2),
      colorText: Colors.white,
      duration: Duration(seconds: 6),
    );
  }

  int _findNextNotificationHour(ReminderItem reminder, DateTime now) {
    int nextHour = now.hour + 1;
    if (nextHour >= 24) nextHour = 0;
    
    for (int i = 0; i < 24; i++) {
      int checkHour = (nextHour + i) % 24;
      bool isInAllowedTime = _isHourBetween(checkHour, reminder.startHour, reminder.endHour);
      bool isNotInSilentTime = !_isHourBetween(checkHour, reminder.restStartHour, reminder.restEndHour);
      
      if (isInAllowedTime && isNotInSilentTime) {
        return checkHour;
      }
    }
    return nextHour;
  }

  // Deactivate reminder
  void _deactivateReminder(ReminderItem reminder) async {
    await LocalNotifications.cancelAllNotifications();
    
    // Check if there are other active reminders
    List<ReminderItem> activeReminders = controller.reminders.where((r) => r.isActive).toList();
    
    if (activeReminders.isEmpty) {
      // No active reminders left, cancel background services
      await BackgroundService.cancelBackgroundReminders();
      Get.snackbar(
        '❌ ปิดระบบแล้ว',
        'ยกเลิกการแจ้งเตือนทั้งหมด',
        backgroundColor: Colors.red.withValues(alpha: 0.2),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    } else {
      // Still have active reminders, update background services
      await BackgroundService.scheduleBackgroundReminders();
      Get.snackbar(
        '⚠️ ปิดการแจ้งเตือนนี้',
        'ยังมีการแจ้งเตือนอื่นที่เปิดอยู่',
        backgroundColor: Colors.orange.withValues(alpha: 0.2),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }

  // Show add reminder dialog
  void _showAddReminderDialog() {
    _showReminderDialog(null, -1);
  }

  // Show edit reminder dialog
  void _showEditReminderDialog(ReminderItem reminder, int index) {
    _showReminderDialog(reminder, index);
  }

  // Main reminder dialog
  void _showReminderDialog(ReminderItem? reminder, int index) {
    String title = reminder?.title ?? '';
    int startHour = reminder?.startHour ?? 8;
    int startMinute = reminder?.startMinute ?? 0;
    int startSecond = reminder?.startSecond ?? 0;
    int endHour = reminder?.endHour ?? 18;
    int endMinute = reminder?.endMinute ?? 0;
    int endSecond = reminder?.endSecond ?? 0;
    int restStartHour = reminder?.restStartHour ?? 12;
    int restStartMinute = reminder?.restStartMinute ?? 0;
    int restStartSecond = reminder?.restStartSecond ?? 0;
    int restEndHour = reminder?.restEndHour ?? 13;
    int restEndMinute = reminder?.restEndMinute ?? 0;
    int restEndSecond = reminder?.restEndSecond ?? 0;
    List<BodyArea> selectedAreas = List.from(reminder?.selectedBodyAreas ?? []);

    Get.dialog(
      AlertDialog(
        title: Text(reminder == null ? 'เพิ่มการแจ้งเตือน' : 'แก้ไขการแจ้งเตือน'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title field
                    TextField(
                      controller: TextEditingController(text: title),
                      onChanged: (value) => title = value,
                      decoration: InputDecoration(
                        labelText: 'ชื่อการแจ้งเตือน',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Work hours section
                    Text(
                      'ช่วงเวลาทำงาน',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    
                    // Start time
                    Text('เวลาเริ่ม:', style: TextStyle(fontWeight: FontWeight.w500)),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: _buildTimeDropdown('ชั่วโมง', startHour, 24, (value) {
                          setDialogState(() => startHour = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('นาที', startMinute, 60, (value) {
                          setDialogState(() => startMinute = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('วินาที', startSecond, 60, (value) {
                          setDialogState(() => startSecond = value);
                        })),
                      ],
                    ),
                    
                    SizedBox(height: 12),
                    
                    // End time
                    Text('เวลาสิ้นสุด:', style: TextStyle(fontWeight: FontWeight.w500)),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: _buildTimeDropdown('ชั่วโมง', endHour, 24, (value) {
                          setDialogState(() => endHour = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('นาที', endMinute, 60, (value) {
                          setDialogState(() => endMinute = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('วินาที', endSecond, 60, (value) {
                          setDialogState(() => endSecond = value);
                        })),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Rest period section
                    Text(
                      'ช่วงเวลาพัก (ไม่แจ้งเตือน)',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    
                    // Rest start time
                    Text('เริ่มพัก:', style: TextStyle(fontWeight: FontWeight.w500)),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: _buildTimeDropdown('ชั่วโมง', restStartHour, 24, (value) {
                          setDialogState(() => restStartHour = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('นาที', restStartMinute, 60, (value) {
                          setDialogState(() => restStartMinute = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('วินาที', restStartSecond, 60, (value) {
                          setDialogState(() => restStartSecond = value);
                        })),
                      ],
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Rest end time
                    Text('สิ้นสุดพัก:', style: TextStyle(fontWeight: FontWeight.w500)),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: _buildTimeDropdown('ชั่วโมง', restEndHour, 24, (value) {
                          setDialogState(() => restEndHour = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('นาที', restEndMinute, 60, (value) {
                          setDialogState(() => restEndMinute = value);
                        })),
                        SizedBox(width: 8),
                        Expanded(child: _buildTimeDropdown('วินาที', restEndSecond, 60, (value) {
                          setDialogState(() => restEndSecond = value);
                        })),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Body area selection
                    Text(
                      'วันนี้ปวดตรงไหน? (เลือกได้หลายจุด)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        itemCount: bodyAreas.length,
                        itemBuilder: (context, i) {
                          final area = bodyAreas[i];
                          final isSelected = selectedAreas.any((selected) => selected.id == area.id);
                          return CheckboxListTile(
                            dense: true,
                            title: Text(
                              '${area.icon} ${area.title}',
                              style: TextStyle(fontSize: 14),
                            ),
                            subtitle: Text(
                              area.symptom,
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                            ),
                            value: isSelected,
                            onChanged: (bool? value) {
                              setDialogState(() {
                                if (value == true) {
                                  if (!selectedAreas.any((selected) => selected.id == area.id)) {
                                    selectedAreas.add(area);
                                  }
                                } else {
                                  selectedAreas.removeWhere((selected) => selected.id == area.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'เลือกแล้ว: ${selectedAreas.length} จุด',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    
                    // Info about system
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.green, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '🔥 ระบบจะทำงานอัตโนมัติแม้แอปปิด, รีสตาร์ท หรือหน้าจอดับ',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              if (title.isNotEmpty && selectedAreas.isNotEmpty) {
                final newReminder = ReminderItem(
                  id: reminder?.id ?? DateTime.now().millisecondsSinceEpoch,
                  title: title,
                  startHour: startHour,
                  startMinute: startMinute,
                  startSecond: startSecond,
                  endHour: endHour,
                  endMinute: endMinute,
                  endSecond: endSecond,
                  selectedBodyAreas: selectedAreas,
                  restStartHour: restStartHour,
                  restStartMinute: restStartMinute,
                  restStartSecond: restStartSecond,
                  restEndHour: restEndHour,
                  restEndMinute: restEndMinute,
                  restEndSecond: restEndSecond,
                );

                if (reminder == null) {
                  controller.addReminder(newReminder);
                } else {
                  controller.updateReminder(index, newReminder);
                }
                
                Get.back();
                Get.snackbar(
                  '✅ บันทึกสำเร็จ!',
                  '${reminder == null ? 'เพิ่ม' : 'แก้ไข'}การแจ้งเตือนเรียบร้อย',
                  backgroundColor: Colors.green.withValues(alpha: 0.2),
                  colorText: Colors.white,
                  duration: Duration(seconds: 3),
                );
              } else {
                Get.snackbar(
                  '⚠️ กรุณากรอกข้อมูล',
                  'กรุณากรอกชื่อและเลือกอย่างน้อย 1 จุด',
                  backgroundColor: Colors.orange.withValues(alpha: 0.2),
                  colorText: Colors.white,
                  duration: Duration(seconds: 3),
                );
              }
            },
            child: Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDropdown(String label, int value, int maxValue, Function(int) onChanged) {
    return DropdownButtonFormField<int>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      items: List.generate(maxValue, (i) => DropdownMenuItem(
        value: i,
        child: Text(i.toString().padLeft(2, '0')),
      )),
      onChanged: (newValue) => onChanged(newValue!),
      isExpanded: true,
    );
  }

  // Delete reminder with proper cleanup
  void _deleteReminder(int index) {
    Get.dialog(
      AlertDialog(
        title: Text('ลบการแจ้งเตือน'),
        content: Text('คุณแน่ใจที่จะลบการแจ้งเตือนนี้?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () async {
              // First close the dialog
              Get.back();
              
              // Delete the reminder
              controller.deleteReminder(index);
              
              // Check if there are any active reminders left
              List<ReminderItem> activeReminders = controller.reminders.where((r) => r.isActive).toList();
              
              if (activeReminders.isEmpty) {
                // No active reminders left, cancel all background services
                await LocalNotifications.cancelAllNotifications();
                await BackgroundService.cancelBackgroundReminders();
              } else {
                // Still have active reminders, update background services
                await BackgroundService.scheduleBackgroundReminders();
              }
              
              Get.snackbar(
                '🗑️ ลบสำเร็จ',
                'ลบการแจ้งเตือนเรียบร้อย',
                backgroundColor: Colors.red.withValues(alpha: 0.2),
                colorText: Colors.white,
                duration: Duration(seconds: 2),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('ลบ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Helper method for checking if hour is between range
  bool _isHourBetween(int hour, int startHour, int endHour) {
    if (startHour <= endHour) {
      return hour >= startHour && hour <= endHour;
    } else {
      // Handle overnight periods
      return hour >= startHour || hour <= endHour;
    }
  }
}