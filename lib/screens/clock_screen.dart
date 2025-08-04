import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:noti/screens/time-side/time_notifications.dart';
import 'package:noti/screens/todolist_screen.dart' as todo;
import 'package:noti/model/presets_ex_models.dart';

class ReminderItem {
  int id;
  String title;
  int startHour;
  int endHour;
  List<BodyArea> selectedBodyAreas;
  int restDurationHours;
  bool isActive;

  ReminderItem({
    required this.id,
    required this.title,
    required this.startHour,
    required this.endHour,
    required this.selectedBodyAreas,
    required this.restDurationHours,
    this.isActive = true,
  });
}

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();
  
  List<ReminderItem> reminders = [
    ReminderItem(
      id: 1,
      title: 'การแจ้งเตือนเริ่มต้น',
      startHour: 8,
      endHour: 18,
      selectedBodyAreas: [bodyAreas[2], bodyAreas[3]], // คอ, บ่าไหล่
      restDurationHours: 1,
      isActive: true,
    ),
  ];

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

            // Test Button
            Container(
              margin: EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _testNotification(),
                icon: Icon(Icons.bug_report),
                label: Text('Test การแจ้งเตือน'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                          Text(
                            '${reminders.where((r) => r.isActive).length} รายการ',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reminders.length,
                        itemBuilder: (context, index) {
                          final reminder = reminders[index];
                          return _buildReminderCard(reminder, index);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Info
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '+ เพิ่มแจ้งเตือน • 📋 TodoList • 🧪 Test',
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
                      setState(() {
                        reminder.isActive = value;
                      });
                      if (value) {
                        _activateReminder(reminder);
                      } else {
                        LocalNotifications.cancelAllNotifications();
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
            '⏰ ${reminder.startHour.toString().padLeft(2, '0')}:00 - ${reminder.endHour.toString().padLeft(2, '0')}:00',
            style: TextStyle(
              color: Colors.grey.shade300,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '💤 พัก ${reminder.restDurationHours} ชั่วโมง',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 8),
          Wrap(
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
        ],
      ),
    );
  }

  void _testNotification() async {
    await LocalNotifications.showSimpleNotification(
      title: '🧪 Test การแจ้งเตือน',
      body: 'ถึงเวลาออกกำลังกายแล้ว! กดเพื่อเข้าสู่ TodoList',
      payload: 'test_exercise',
    );
    
    Get.snackbar(
      '🧪 ทำงานนานแล้วนะ',
      'ระวังอาการปวดเมื่อย กดที่นี้เพื่อรับการรักษา',
      backgroundColor: Colors.orange.withOpacity(0.2),
      colorText: Colors.white,
      icon: Icon(Icons.bug_report, color: Colors.orange),
      duration: Duration(seconds: 3),
    );
  }

  void _showAddReminderDialog() {
    _showReminderDialog(null, -1);
  }

  void _showEditReminderDialog(ReminderItem reminder, int index) {
    _showReminderDialog(reminder, index);
  }

  void _showReminderDialog(ReminderItem? reminder, int index) {
    String title = reminder?.title ?? '';
    int startHour = reminder?.startHour ?? 8;
    int endHour = reminder?.endHour ?? 18;
    int restDuration = reminder?.restDurationHours ?? 1;
    List<BodyArea> selectedAreas = List.from(reminder?.selectedBodyAreas ?? []);

    Get.dialog(
      AlertDialog(
        title: Text(reminder == null ? 'เพิ่มการแจ้งเตือน' : 'แก้ไขการแจ้งเตือน'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setDialogState) => Column(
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
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: startHour,
                          decoration: InputDecoration(
                            labelText: 'เริ่ม',
                            border: OutlineInputBorder(),
                          ),
                          items: List.generate(24, (i) => DropdownMenuItem(
                            value: i,
                            child: Text('${i.toString().padLeft(2, '0')}:00'),
                          )),
                          onChanged: (value) {
                            setDialogState(() {
                              startHour = value!;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: endHour,
                          decoration: InputDecoration(
                            labelText: 'สิ้นสุด',
                            border: OutlineInputBorder(),
                          ),
                          items: List.generate(24, (i) => DropdownMenuItem(
                            value: i,
                            child: Text('${i.toString().padLeft(2, '0')}:00'),
                          )),
                          onChanged: (value) {
                            setDialogState(() {
                              endHour = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: restDuration,
                    decoration: InputDecoration(
                      labelText: 'พักกี่ชั่วโมง',
                      border: OutlineInputBorder(),
                    ),
                    items: [1, 2, 3, 4].map((i) => DropdownMenuItem(
                      value: i,
                      child: Text('$i ชั่วโมง'),
                    )).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        restDuration = value!;
                      });
                    },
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
                                // เพิ่มพื้นที่ใหม่ถ้ายังไม่มี
                                if (!selectedAreas.any((selected) => selected.id == area.id)) {
                                  selectedAreas.add(area);
                                }
                              } else {
                                // ลบพื้นที่ออก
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
                ],
              ),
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
                if (reminder == null) {
                  // Add new
                  setState(() {
                    reminders.add(ReminderItem(
                      id: DateTime.now().millisecondsSinceEpoch,
                      title: title,
                      startHour: startHour,
                      endHour: endHour,
                      selectedBodyAreas: selectedAreas,
                      restDurationHours: restDuration,
                    ));
                  });
                } else {
                  // Edit existing
                  setState(() {
                    reminders[index].title = title;
                    reminders[index].startHour = startHour;
                    reminders[index].endHour = endHour;
                    reminders[index].selectedBodyAreas = selectedAreas;
                    reminders[index].restDurationHours = restDuration;
                  });
                }
                Get.back();
                Get.snackbar(
                  '✅ บันทึกแล้ว!',
                  reminder == null ? 'เพิ่มการแจ้งเตือนใหม่' : 'แก้ไขการแจ้งเตือนแล้ว',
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
            onPressed: () {
              setState(() {
                reminders.removeAt(index);
              });
              Get.back();
              Get.snackbar('🗑️ ลบแล้ว', 'ลบการแจ้งเตือนเรียบร้อย');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('ลบ'),
          ),
        ],
      ),
    );
  }

  void _activateReminder(ReminderItem reminder) async {
    // คำนวณช่วงพัก
    int totalHours = reminder.endHour - reminder.startHour;
    int restStartHour = reminder.startHour + (totalHours ~/ 2);
    int restEndHour = restStartHour + reminder.restDurationHours;

    // สร้าง payload ที่มีข้อมูลของ body areas ที่เลือก
    String payload = 'exercise_${reminder.selectedBodyAreas.map((a) => a.id).join('_')}';

    // สร้างข้อความแจ้งเตือนที่มีรายละเอียดของส่วนที่เลือก
    String bodyDescription = reminder.selectedBodyAreas.map((area) => '${area.icon} ${area.title}').join(', ');
    
    // ตั้งการแจ้งเตือนหลัก
    await LocalNotifications.scheduleHourlyNotification(
      title: '🏃‍♂️ ${reminder.title}',
      body: 'ถึงเวลาออกกำลังกาย! $bodyDescription - กดเพื่อเริ่มออกกำลังกาย',
      payload: payload,
      startHour: reminder.startHour,
      endHour: reminder.endHour,
      silentStartHour: restStartHour,
      silentEndHour: restEndHour,
    );

    Get.snackbar(
      '⏰ เปิดใช้งานแล้ว!',
      'แจ้งเตือน ${reminder.startHour}:00-${reminder.endHour}:00 สำหรับ $bodyDescription (พัก $restStartHour:00-$restEndHour:00)',
      backgroundColor: Colors.green.withOpacity(0.2),
      colorText: Colors.white,
      duration: Duration(seconds: 4),
    );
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