// lib/screens/clock_screen.dart (Auto Background - ไม่มีปุ่มควบคุม)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'นาฬิกา',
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
                      ),
                      IconButton(
                        onPressed: () => Get.to(() => todo.TodoListScreen()),
                        icon: Icon(Icons.task_alt, color: Colors.blue, size: 28),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Main Clock Display
            Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // Digital Time
                  Text(
                    '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 60,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -2,
                    ),
                  ),
                  
                  // Seconds
                  Text(
                    _currentTime.second.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                    ),
                  ),

                  SizedBox(height: 10),

                  // Date
                  Text(
                    _getThaiDate(_currentTime),
                    style: TextStyle(
                      color: Colors.grey.shade300,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // Test Button with enhanced functionality
            Container(
              margin: EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _testNotificationWithNavigation(),
                  icon: Icon(Icons.bug_report),
                  label: Text('Test การแจ้งเตือน (5วิ)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),

            // Reminder List
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'รายการแจ้งเตือน',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Obx(() => Text(
                            '${controller.activeRemindersCount} รายการ',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                          )),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          );
                        }
                        
                        return ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          itemCount: controller.reminders.length,
                          itemBuilder: (context, index) {
                            final reminder = controller.reminders[index];
                            return _buildReminderCard(reminder, index);
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Info
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '+ เพิ่มแจ้งเตือน • 📋 TodoList • 🧪 Test • 🔋 Auto Background',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderCard(ReminderItem reminder, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: reminder.isActive ? Colors.grey.shade800 : Colors.grey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: reminder.isActive ? Colors.green.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  reminder.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: [
                  Switch(
                    value: reminder.isActive,
                    onChanged: (value) {
                      controller.toggleReminder(index, value);
                      if (value) {
                        _activateReminder(reminder);
                      } else {
                        _deactivateReminder(reminder);
                      }
                    },
                    activeColor: Colors.green,
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditReminderDialog(reminder, index);
                      } else if (value == 'delete') {
                        _deleteReminder(index);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text('แก้ไข')),
                      PopupMenuItem(value: 'delete', child: Text('ลบ')),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '⏰ ${reminder.startTimeFormatted} - ${reminder.endTimeFormatted}',
            style: TextStyle(
              color: Colors.grey.shade300,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '💤 พัก ${reminder.restStartTimeFormatted} - ${reminder.restEndTimeFormatted}',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 4,
                  children: reminder.selectedBodyAreas.map((area) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${area.icon} ${area.title}',
                        style: TextStyle(
                          color: Colors.blue.shade300,
                          fontSize: 10,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // อัปเดต _activateReminder ให้ทำงาน Background อัตโนมัติ
  void _activateReminder(ReminderItem reminder) async {
    // สร้าง payload ที่มีข้อมูลของ body areas ที่เลือก
    String payload = 'exercise_${reminder.selectedBodyAreas.map((a) => a.id).join('_')}';
    String bodyDescription = reminder.selectedBodyAreas.map((area) => '${area.icon} ${area.title}').join(', ');
    
    // ตั้งการแจ้งเตือนแบบปกติ (เมื่อแอปเปิด)
    await LocalNotifications.scheduleRepeatingHourlyNotification(
      title: '🏃‍♂️ ${reminder.title}',
      body: 'ถึงเวลาออกกำลังกาย! $bodyDescription - กดเพื่อเริ่มออกกำลังกาย',
      payload: payload,
      startHour: reminder.startHour,
      endHour: reminder.endHour,
      silentStartHour: reminder.restStartHour,
      silentEndHour: reminder.restEndHour,
    );
    
    // ตั้งการแจ้งเตือนแบบ Background อัตโนมัติ
    await BackgroundService.scheduleBackgroundReminders();
    
    // แสดงข้อมูลการแจ้งเตือนครั้งถัดไป
    DateTime now = DateTime.now();
    int nextHour = now.hour + 1;
    if (nextHour >= 24) nextHour = 0;
    
    int actualNextHour = nextHour;
    bool found = false;
    for (int i = 0; i < 24 && !found; i++) {
      int checkHour = (nextHour + i) % 24;
      bool isInAllowedTime = _isHourBetween(checkHour, reminder.startHour, reminder.endHour);
      bool isNotInSilentTime = !_isHourBetween(checkHour, reminder.restStartHour, reminder.restEndHour);
      
      if (isInAllowedTime && isNotInSilentTime) {
        actualNextHour = checkHour;
        found = true;
      }
    }

    Get.snackbar(
      '⏰ เปิดใช้งานแล้ว!',
      'แจ้งเตือนถัดไป: ${actualNextHour.toString().padLeft(2, '0')}:00 น.\n'
      'สำหรับ $bodyDescription\n'
      '(พัก ${reminder.restStartTimeFormatted}-${reminder.restEndTimeFormatted})',
      backgroundColor: Colors.green.withOpacity(0.2),
      colorText: Colors.white,
      duration: Duration(seconds: 5),
    );
  }

  // เพิ่ม method สำหรับปิดการแจ้งเตือน
  void _deactivateReminder(ReminderItem reminder) async {
    await LocalNotifications.cancelAllNotifications();
    
    // ตรวจสอบว่ายังมี reminder อื่นที่เปิดอยู่หรือไม่
    List<ReminderItem> activeReminders = controller.reminders.where((r) => r.isActive).toList();
    
    if (activeReminders.isEmpty) {
      // ถ้าไม่มี reminder ที่เปิดอยู่เลย ให้ยกเลิก Background
      await BackgroundService.cancelBackgroundReminders();
      Get.snackbar(
        '❌ ปิดการแจ้งเตือนแล้ว',
        'ยกเลิกการแจ้งเตือนทั้งแอปเปิดและปิด',
        backgroundColor: Colors.red.withOpacity(0.2),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    } else {
      // ถ้ายังมี reminder อื่นเปิดอยู่ ให้อัปเดต Background
      await BackgroundService.scheduleBackgroundReminders();
      Get.snackbar(
        '⚠️ ปิดการแจ้งเตือนนี้แล้ว',
        'ยังมีการแจ้งเตือนอื่นที่เปิดอยู่',
        backgroundColor: Colors.orange.withOpacity(0.2),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }

  // Enhanced test notification with 5-second countdown
  void _testNotificationWithNavigation() async {
    DateTime now = DateTime.now();
    
    // หา reminder ที่เปิดใช้งาน
    List<ReminderItem> activeReminders = controller.reminders.where((r) => r.isActive).toList();
    
    if (activeReminders.isEmpty) {
      Get.snackbar(
        '❌ ไม่สามารถ Test ได้',
        'ไม่มีการแจ้งเตือนที่เปิดใช้งาน\nกรุณาสร้างและเปิดใช้งานการแจ้งเตือนก่อน',
        backgroundColor: Colors.red.withOpacity(0.2),
        colorText: Colors.white,
        icon: Icon(Icons.warning, color: Colors.red),
        duration: Duration(seconds: 4),
      );
      return;
    }

    // เช็ค logic สำหรับแต่ละ reminder ที่เปิดใช้งาน
    bool shouldNotify = false;
    String notificationReason = '';
    ReminderItem? validReminder;
    
    for (ReminderItem reminder in activeReminders) {
      String checkResult = _checkNotificationCondition(reminder, now);
      
      if (checkResult == 'SHOULD_NOTIFY') {
        shouldNotify = true;
        validReminder = reminder;
        break;
      } else {
        notificationReason = checkResult;
      }
    }

    if (shouldNotify && validReminder != null) {
      // เริ่ม Countdown 5 วินาที
      String bodyDescription = validReminder.selectedBodyAreas.map((area) => '${area.icon} ${area.title}').join(', ');
      String payload = 'exercise_${validReminder.selectedBodyAreas.map((a) => a.id).join('_')}';
      
      // แสดง Countdown Dialog
      Get.dialog(
        WillPopScope(
          onWillPop: () async => false, // ไม่ให้ปิด dialog ระหว่าง countdown
          child: AlertDialog(
            title: Row(
              children: [
                Icon(Icons.timer, color: Colors.orange),
                SizedBox(width: 8),
                Text('🧪 Test การแจ้งเตือน'),
              ],
            ),
            content: StatefulBuilder(
              builder: (context, setDialogState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '⏰ กำลังจะส่งการแจ้งเตือนใน',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    StreamBuilder<int>(
                      stream: _countdownStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return Container();
                        
                        int countdown = snapshot.data!;
                        
                        if (countdown == 0) {
                          // ส่งการแจ้งเตือนเมื่อ countdown เสร็จ
                          WidgetsBinding.instance.addPostFrameCallback((_) async {
                            await LocalNotifications.showSimpleNotification(
                              title: '🧪 Test: ${validReminder!.title}',
                              body: 'ถึงเวลาออกกำลังกาย! $bodyDescription - เวลา ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} น.',
                              payload: payload,
                            );
                            
                            Get.back(); // ปิด dialog
                            
                            Get.snackbar(
                              '✅ ส่งการแจ้งเตือนแล้ว!',
                              'การแจ้งเตือน Test ถูกส่งแล้ว\n'
                              'กดการแจ้งเตือนเพื่อทดสอบการนำทาง\n'
                              'สำหรับ: $bodyDescription',
                              backgroundColor: Colors.green.withOpacity(0.2),
                              colorText: Colors.white,
                              icon: Icon(Icons.notifications_active, color: Colors.green),
                              duration: Duration(seconds: 4),
                            );
                          });
                          
                          return Column(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green, size: 48),
                              SizedBox(height: 8),
                              Text(
                                '✅ ส่งแล้ว!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          );
                        }
                        
                        return Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.orange, width: 3),
                              ),
                              child: Center(
                                child: Text(
                                  '$countdown',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              countdown > 1 ? 'วินาที' : 'วินาที',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              '📱 ปิดหน้าจอเพื่อทดสอบการแจ้งเตือนเบื้องหลัง',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade600,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back();
                },
                child: Text('ยกเลิก'),
              ),
            ],
          ),
        ),
        barrierDismissible: false,
      );
      
    } else {
      // แสดงเหตุผลว่าทำไมไม่ส่งการแจ้งเตือน
      Get.snackbar(
        '⚠️ Test: ไม่ส่งการแจ้งเตือน',
        'เหตุผล: $notificationReason\n'
        'เวลาปัจจุบัน: ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} น.',
        backgroundColor: Colors.orange.withOpacity(0.2),
        colorText: Colors.white,
        icon: Icon(Icons.info, color: Colors.orange),
        duration: Duration(seconds: 4),
      );
    }
  }

  // Stream สำหรับ countdown 5 วินาที
  Stream<int> _countdownStream() async* {
    for (int i = 5; i >= 0; i--) {
      yield i;
      if (i > 0) {
        await Future.delayed(Duration(seconds: 1));
      }
    }
  }

  // ตรวจสอบเงื่อนไขการแจ้งเตือนตาม logic จริง
  String _checkNotificationCondition(ReminderItem reminder, DateTime now) {
    int currentHour = now.hour;
    int currentMinute = now.minute;
    int currentSecond = now.second;
    
    // แปลงเวลาเป็นวินาทีเพื่อเปรียบเทียบ
    int currentTotalSeconds = currentHour * 3600 + currentMinute * 60 + currentSecond;
    int startTotalSeconds = reminder.startHour * 3600 + reminder.startMinute * 60 + reminder.startSecond;
    int endTotalSeconds = reminder.endHour * 3600 + reminder.endMinute * 60 + reminder.endSecond;
    int restStartTotalSeconds = reminder.restStartHour * 3600 + reminder.restStartMinute * 60 + reminder.restStartSecond;
    int restEndTotalSeconds = reminder.restEndHour * 3600 + reminder.restEndMinute * 60 + reminder.restEndSecond;
    
    // เช็คว่าอยู่ในช่วงเวลาทำงานหรือไม่
    bool isInWorkingHours;
    if (startTotalSeconds <= endTotalSeconds) {
      isInWorkingHours = currentTotalSeconds >= startTotalSeconds && currentTotalSeconds <= endTotalSeconds;
    } else {
      // กรณีข้ามคืน
      isInWorkingHours = currentTotalSeconds >= startTotalSeconds || currentTotalSeconds <= endTotalSeconds;
    }
    
    if (!isInWorkingHours) {
      return 'นอกเวลาทำงาน (${reminder.startTimeFormatted}-${reminder.endTimeFormatted})';
    }
    
    // เช็คว่าอยู่ในช่วงเวลาพักหรือไม่
    bool isInRestPeriod;
    if (restStartTotalSeconds <= restEndTotalSeconds) {
      isInRestPeriod = currentTotalSeconds >= restStartTotalSeconds && currentTotalSeconds <= restEndTotalSeconds;
    } else {
      // กรณีข้ามคืน
      isInRestPeriod = currentTotalSeconds >= restStartTotalSeconds || currentTotalSeconds <= restEndTotalSeconds;
    }
    
    if (isInRestPeriod) {
      return 'เวลาพัก (${reminder.restStartTimeFormatted}-${reminder.restEndTimeFormatted})';
    }
    
    // เช็คว่าถึงเวลาแจ้งเตือนแล้วหรือไม่ (ทุกชั่วโมงเต็ม)
    // สำหรับ Test เราจะถือว่าทุกนาทีสามารถแจ้งเตือนได้ (จำลองว่าถึงเวลาแล้ว)
    return 'SHOULD_NOTIFY';
  }

  // Helper method สำหรับแสดงรายละเอียดการตั้งค่าปัจจุบัน
  void _showCurrentSettings() {
    List<ReminderItem> activeReminders = controller.reminders.where((r) => r.isActive).toList();
    DateTime now = DateTime.now();
    
    if (activeReminders.isEmpty) {
      Get.dialog(
        AlertDialog(
          title: Text('ไม่มีการแจ้งเตือน'),
          content: Text('ไม่มีการแจ้งเตือนที่เปิดใช้งาน\nกรุณาสร้างการแจ้งเตือนใหม่'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('ตกลง'),
            ),
          ],
        ),
      );
      return;
    }

    String settingsInfo = '';
    for (int i = 0; i < activeReminders.length; i++) {
      ReminderItem reminder = activeReminders[i];
      String conditionResult = _checkNotificationCondition(reminder, now);
      String status = conditionResult == 'SHOULD_NOTIFY' ? '✅ จะแจ้งเตือน' : '❌ ไม่แจ้งเตือน: $conditionResult';
      
      settingsInfo += '${i + 1}. ${reminder.title}\n';
      settingsInfo += '   เวลาทำงาน: ${reminder.startTimeFormatted}-${reminder.endTimeFormatted}\n';
      settingsInfo += '   เวลาพัก: ${reminder.restStartTimeFormatted}-${reminder.restEndTimeFormatted}\n';
      settingsInfo += '   สถานะ: $status\n';
      settingsInfo += '   🔋 Background: เปิดอัตโนมัติ\n\n';
    }

    Get.dialog(
      AlertDialog(
        title: Text('การตั้งค่าปัจจุบัน'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('เวลาปัจจุบัน: ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}\n'),
              Text('🔋 Background Service: ทำงานอัตโนมัติ\n'),
              Text(settingsInfo),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ปิด'),
          ),
        ],
      ),
    );
  }

  // [ส่วนอื่นๆ ยังคงเหมือนเดิม...]
  void _showAddReminderDialog() {
    _showReminderDialog(null, -1);
  }

  void _showEditReminderDialog(ReminderItem reminder, int index) {
    _showReminderDialog(reminder, index);
  }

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
                    TextField(
                      controller: TextEditingController(text: title),
                      onChanged: (value) => title = value,
                      decoration: InputDecoration(
                        labelText: 'ชื่อการแจ้งเตือน',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Work hours with seconds precision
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
                    
                    // Rest period with seconds precision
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
                    
                    // Info about auto background
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'การแจ้งเตือนจะทำงานอัตโนมัติทั้งตอนเปิดและปิดแอป',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade700,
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
                  '✅ บันทึกแล้ว!',
                  '${reminder == null ? 'เพิ่มการแจ้งเตือนใหม่' : 'แก้ไขการแจ้งเตือนแล้ว'}',
                  backgroundColor: Colors.green.withOpacity(0.2),
                  colorText: Colors.white,
                );
              } else {
                Get.snackbar(
                  '⚠️ กรุณากรอกข้อมูล',
                  'กรุณากรอกชื่อและเลือกอย่างน้อย 1 จุด',
                  backgroundColor: Colors.orange.withOpacity(0.2),
                  colorText: Colors.white,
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
              controller.deleteReminder(index);
              
              // ตรวจสอบว่ายังมี reminder ที่เปิดอยู่หรือไม่
              List<ReminderItem> activeReminders = controller.reminders.where((r) => r.isActive).toList();
              
              if (activeReminders.isEmpty) {
                // ถ้าไม่มี reminder ที่เปิดอยู่เลย ให้ยกเลิก Background
                await LocalNotifications.cancelAllNotifications();
                await BackgroundService.cancelBackgroundReminders();
              } else {
                // ถ้ายังมี reminder อื่นเปิดอยู่ ให้อัปเดต Background
                await BackgroundService.scheduleBackgroundReminders();
              }
              
              Get.back();
              Get.snackbar(
                '🗑️ ลบแล้ว', 
                'ลบการแจ้งเตือนเรียบร้อย',
                backgroundColor: Colors.red.withOpacity(0.2),
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('ลบ'),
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

  String _getThaiDate(DateTime date) {
    const List<String> thaiMonths = [
      'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน',
      'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม'
    ];
    
    const List<String> thaiDays = [
      'จันทร์', 'อังคาร', 'พุธ', 'พฤหัสบดี', 'ศุกร์', 'เสาร์', 'อาทิตย์'
    ];
    
    String dayName = thaiDays[date.weekday - 1];
    String monthName = thaiMonths[date.month - 1];
    int thaiYear = date.year + 543;
    
    return '$dayName ที่ ${date.day} $monthName $thaiYear';
  }
}