// lib/screens/clock/ui/alarm_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noti/controller/time_controllers.dart';
import 'package:noti/screens/todolist_screen.dart' as todo;

class AlarmWidget extends StatelessWidget {
  final ClockController controller;
  final Function(ReminderItem reminder, int index) onToggleReminder;
  final Function(ReminderItem reminder, int index) onEditReminder;
  final Function(int index) onDeleteReminder;
  final Function(ReminderItem reminder) onTestSpecificReminder;
  final VoidCallback onAddReminder;

  const AlarmWidget({
    super.key,
    required this.controller,
    required this.onToggleReminder,
    required this.onEditReminder,
    required this.onDeleteReminder,
    required this.onTestSpecificReminder,
    required this.onAddReminder,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade900,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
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
                Obx(() => Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${controller.activeRemindersCount} รายการ',
                    style: TextStyle(
                      color: Colors.blue.shade300,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )),
              ],
            ),
            SizedBox(height: 16),
            
            // Reminders List
            Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }
              
              if (controller.reminders.isEmpty) {
                return _buildEmptyRemindersWidget();
              }
              
              return Column(
                children: controller.reminders.asMap().entries.map((entry) {
                  int index = entry.key;
                  ReminderItem reminder = entry.value;
                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    child: _buildReminderCard(reminder, index),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRemindersWidget() {
    return Container(
      padding: EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.alarm_off,
            size: 48,
            color: Colors.grey.shade600,
          ),
          SizedBox(height: 16),
          Text(
            'ไม่มีการแจ้งเตือน',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'กดปุ่ม + เพื่อเพิ่มการแจ้งเตือนใหม่',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAddReminder,
            icon: Icon(Icons.add, size: 18),
            label: Text('เพิ่มการแจ้งเตือน'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(ReminderItem reminder, int index) {
    return Card(
      color: reminder.isActive ? Colors.grey.shade800 : Colors.grey.shade700,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (reminder.isActive) ...[
                        SizedBox(height: 4),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '🔋 Kill-proof Active',
                            style: TextStyle(
                              color: Colors.green.shade300,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: [
                    Switch(
                      value: reminder.isActive,
                      onChanged: (value) {
                        onToggleReminder(reminder, index);
                      },
                      activeColor: Colors.green,
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEditReminder(reminder, index);
                        } else if (value == 'delete') {
                          onDeleteReminder(index);
                        } else if (value == 'test_this') {
                          onTestSpecificReminder(reminder);
                        } else if (value == 'goto_todolist') {
                          _goToTodoListWithReminder(reminder);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(value: 'test_this', child: Text('🧪 Test การแจ้งเตือนนี้')),
                        PopupMenuItem(value: 'goto_todolist', child: Text('📋 ไป TodoList')),
                        PopupMenuItem(value: 'edit', child: Text('✏️ แก้ไข')),
                        PopupMenuItem(value: 'delete', child: Text('🗑️ ลบ')),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '⏰ ${reminder.startTimeFormatted} - ${reminder.endTimeFormatted}',
              style: TextStyle(color: Colors.grey.shade300, fontSize: 14),
            ),
            SizedBox(height: 4),
            Text(
              '💤 พัก ${reminder.restStartTimeFormatted} - ${reminder.restEndTimeFormatted}',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: reminder.selectedBodyAreas.map((area) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${area.icon} ${area.title}',
                    style: TextStyle(color: Colors.blue.shade300, fontSize: 10),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _goToTodoListWithReminder(ReminderItem reminder) {
    Get.to(() => todo.TodoListScreen(selectedBodyAreas: reminder.selectedBodyAreas));
  }
}