// lib/screens/clock-side/widgets_ui/reminder_list_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noti/model/presets_ex_models.dart';
import 'package:noti/controller/time_controllers.dart';
import 'package:noti/screens/time-side/time_notifications.dart';
import 'package:noti/services/background_service.dart';

class ReminderListWidget extends StatelessWidget {
  final ClockController controller;
  final Function(ReminderItem) onActivateReminder;
  final Function(ReminderItem) onDeactivateReminder;
  final Function(ReminderItem, int) onEditReminder;
  final Function(int) onDeleteReminder;

  const ReminderListWidget({
    super.key,
    required this.controller,
    required this.onActivateReminder,
    required this.onDeactivateReminder,
    required this.onEditReminder,
    required this.onDeleteReminder,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
                        onActivateReminder(reminder);
                      } else {
                        onDeactivateReminder(reminder);
                      }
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
}