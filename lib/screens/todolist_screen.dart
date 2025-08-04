import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<TodoItem> todoItems = [
    TodoItem(id: 1, title: 'วิ่งเหยาะ 30 นาที', category: 'Cardio', isCompleted: false, time: '06:00'),
    TodoItem(id: 2, title: 'ดื่มน้ำ 2 แก้ว', category: 'Health', isCompleted: true, time: '07:00'),
    TodoItem(id: 3, title: 'ยืดเส้น 10 นาที', category: 'Stretching', isCompleted: false, time: '08:00'),
    TodoItem(id: 4, title: 'ผลักดัน 20 ครั้ง', category: 'Strength', isCompleted: false, time: '09:00'),
    TodoItem(id: 5, title: 'สควอท 30 ครั้ง', category: 'Strength', isCompleted: true, time: '10:00'),
    TodoItem(id: 6, title: 'เดิน 5,000 ก้าว', category: 'Cardio', isCompleted: false, time: '11:00'),
    TodoItem(id: 7, title: 'กินอาหารกลางวัน', category: 'Health', isCompleted: false, time: '12:00'),
    TodoItem(id: 8, title: 'พักผ่อน 15 นาที', category: 'Rest', isCompleted: false, time: '13:00'),
    TodoItem(id: 9, title: 'ยกน้ำหนัก 15 นาที', category: 'Strength', isCompleted: false, time: '14:00'),
    TodoItem(id: 10, title: 'โยคะ 20 นาที', category: 'Stretching', isCompleted: false, time: '15:00'),
  ];

  @override
  Widget build(BuildContext context) {
    int completedCount = todoItems.where((item) => item.isCompleted).length;
    double progress = completedCount / todoItems.length;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'รายการออกกำลังกาย',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showFilterDialog(),
            icon: Icon(Icons.filter_list, color: Colors.black87),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Header
            Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ความคืบหน้าวันนี้',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '$completedCount จาก ${todoItems.length} กิจกรรม',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 8,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(progress * 100).toInt()}% เสร็จสมบูรณ์',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '🔥 ${completedCount * 10} แต้ม',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Stats Row
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildStatCard('Cardio', _getCountByCategory('Cardio'), Colors.orange),
                  SizedBox(width: 8),
                  _buildStatCard('Strength', _getCountByCategory('Strength'), Colors.red),
                  SizedBox(width: 8),
                  _buildStatCard('Health', _getCountByCategory('Health'), Colors.blue),
                  SizedBox(width: 8),
                  _buildStatCard('Rest', _getCountByCategory('Rest'), Colors.green),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Todo List
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: todoItems.length,
                itemBuilder: (context, index) {
                  final item = todoItems[index];
                  return _buildTodoItem(item, index);
                },
              ),
            ),

            // Bottom Action Bar
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showAddTaskDialog(),
                      icon: Icon(Icons.add, size: 20),
                      label: Text(
                        'เพิ่มกิจกรรม',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _clearCompletedTasks(),
                    icon: Icon(Icons.clear_all, size: 20),
                    label: Text('ล้างเสร็จแล้ว'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade600,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            SizedBox(height: 4),
            Text(
              count,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCountByCategory(String category) {
    int total = todoItems.where((item) => item.category == category).length;
    int completed = todoItems.where((item) => item.category == category && item.isCompleted).length;
    return '$completed/$total';
  }

  Widget _buildTodoItem(TodoItem item, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: item.isCompleted ? Border.all(color: Colors.green.withOpacity(0.3), width: 1) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getCategoryColor(item.category).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                item.time,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: _getCategoryColor(item.category),
                ),
              ),
            ),
            SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                setState(() {
                  todoItems[index].isCompleted = !todoItems[index].isCompleted;
                });
                
                if (todoItems[index].isCompleted) {
                  Get.snackbar(
                    '🎉 เยี่ยม!',
                    'คุณทำ "${item.title}" เสร็จแล้ว (+10 แต้ม)',
                    backgroundColor: Colors.green.withOpacity(0.1),
                    colorText: Colors.black87,
                    icon: Icon(Icons.check_circle, color: Colors.green),
                    duration: Duration(seconds: 2),
                  );
                }
              },
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: item.isCompleted ? Colors.green : Colors.grey.shade300,
                    width: 2,
                  ),
                  color: item.isCompleted ? Colors.green : Colors.transparent,
                ),
                child: item.isCompleted
                    ? Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ),
          ],
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: item.isCompleted ? Colors.grey.shade500 : Colors.black87,
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Container(
          margin: EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getCategoryColor(item.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: _getCategoryColor(item.category),
                  ),
                ),
              ),
              if (item.isCompleted) ...[
                SizedBox(width: 8),
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 4),
                Text(
                  'เสร็จแล้ว',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Colors.grey.shade400, size: 20),
          onSelected: (String value) {
            if (value == 'edit') {
              _showEditTaskDialog(item, index);
            } else if (value == 'delete') {
              _deleteTask(index);
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('แก้ไข'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text('ลบ'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Cardio':
        return Colors.orange;
      case 'Strength':
        return Colors.red;
      case 'Stretching':
        return Colors.purple;
      case 'Health':
        return Colors.blue;
      case 'Rest':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showAddTaskDialog() {
    String newTask = '';
    String selectedCategory = 'Cardio';
    String selectedTime = '06:00';
    
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.add_task, color: Colors.green),
            SizedBox(width: 8),
            Text('เพิ่มกิจกรรมใหม่'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (value) => newTask = value,
              decoration: InputDecoration(
                hintText: 'ชื่อกิจกรรม',
                prefixIcon: Icon(Icons.fitness_center, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'หมวดหมู่',
                      prefixIcon: Icon(Icons.category, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: ['Cardio', 'Strength', 'Stretching', 'Health', 'Rest']
                        .map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value != null) selectedCategory = value;
                    },
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedTime,
                    decoration: InputDecoration(
                      labelText: 'เวลา',
                      prefixIcon: Icon(Icons.access_time, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: List.generate(24, (index) {
                      String time = '${index.toString().padLeft(2, '0')}:00';
                      return DropdownMenuItem<String>(
                        value: time,
                        child: Text(time),
                      );
                    }),
                    onChanged: (String? value) {
                      if (value != null) selectedTime = value;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newTask.isNotEmpty) {
                setState(() {
                  todoItems.add(TodoItem(
                    id: todoItems.length + 1,
                    title: newTask,
                    category: selectedCategory,
                    time: selectedTime,
                    isCompleted: false,
                  ));
                  // Sort by time
                  todoItems.sort((a, b) => a.time.compareTo(b.time));
                });
                Get.back();
                Get.snackbar(
                  '✅ เพิ่มแล้ว!',
                  'เพิ่ม "$newTask" ลงในรายการแล้ว',
                  backgroundColor: Colors.green.withOpacity(0.1),
                  colorText: Colors.black87,
                  icon: Icon(Icons.add_task, color: Colors.green),
                );
              }
            },
            child: Text('เพิ่ม'),
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(TodoItem item, int index) {
    String editTask = item.title;
    String selectedCategory = item.category;
    String selectedTime = item.time;
    
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.edit, color: Colors.blue),
            SizedBox(width: 8),
            Text('แก้ไขกิจกรรม'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: TextEditingController(text: editTask),
              onChanged: (value) => editTask = value,
              decoration: InputDecoration(
                hintText: 'ชื่อกิจกรรม',
                prefixIcon: Icon(Icons.fitness_center, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'หมวดหมู่',
                      prefixIcon: Icon(Icons.category, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: ['Cardio', 'Strength', 'Stretching', 'Health', 'Rest']
                        .map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value != null) selectedCategory = value;
                    },
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedTime,
                    decoration: InputDecoration(
                      labelText: 'เวลา',
                      prefixIcon: Icon(Icons.access_time, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: List.generate(24, (index) {
                      String time = '${index.toString().padLeft(2, '0')}:00';
                      return DropdownMenuItem<String>(
                        value: time,
                        child: Text(time),
                      );
                    }),
                    onChanged: (String? value) {
                      if (value != null) selectedTime = value;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              if (editTask.isNotEmpty) {
                setState(() {
                  todoItems[index].title = editTask;
                  todoItems[index].category = selectedCategory;
                  todoItems[index].time = selectedTime;
                  // Sort by time
                  todoItems.sort((a, b) => a.time.compareTo(b.time));
                });
                Get.back();
                Get.snackbar(
                  '✅ แก้ไขแล้ว!',
                  'แก้ไข "$editTask" เรียบร้อยแล้ว',
                  backgroundColor: Colors.blue.withOpacity(0.1),
                  colorText: Colors.black87,
                  icon: Icon(Icons.edit, color: Colors.blue),
                );
              }
            },
            child: Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  void _deleteTask(int index) {
    final item = todoItems[index];
    Get.dialog(
      AlertDialog(
        title: Text('ลบกิจกรรม'),
        content: Text('คุณแน่ใจที่จะลบ "${item.title}" หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                todoItems.removeAt(index);
              });
              Get.back();
              Get.snackbar(
                '🗑️ ลบแล้ว',
                'ลบ "${item.title}" ออกจากรายการแล้ว',
                backgroundColor: Colors.red.withOpacity(0.1),
                colorText: Colors.black87,
                icon: Icon(Icons.delete, color: Colors.red),
                duration: Duration(seconds: 2),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('ลบ'),
          ),
        ],
      ),
    );
  }

  void _clearCompletedTasks() {
    int completedCount = todoItems.where((item) => item.isCompleted).length;
    if (completedCount == 0) {
      Get.snackbar(
        'ไม่มีรายการ',
        'ไม่มีกิจกรรมที่เสร็จแล้วให้ล้าง',
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.black87,
        icon: Icon(Icons.info, color: Colors.orange),
      );
      return;
    }

    Get.dialog(
      AlertDialog(
        title: Text('ล้างรายการที่เสร็จแล้ว'),
        content: Text('คุณแน่ใจที่จะลบกิจกรรมที่เสร็จแล้วทั้งหมด ($completedCount รายการ) หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                todoItems.removeWhere((item) => item.isCompleted);
              });
              Get.back();
              Get.snackbar(
                '✨ ล้างแล้ว!',
                'ล้างกิจกรรมที่เสร็จแล้ว $completedCount รายการ',
                backgroundColor: Colors.green.withOpacity(0.1),
                colorText: Colors.black87,
                icon: Icon(Icons.cleaning_services, color: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade700),
            child: Text('ล้าง'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'กรองรายการ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16),
            _buildFilterOption('ทั้งหมด', null),
            _buildFilterOption('Cardio', 'Cardio'),
            _buildFilterOption('Strength', 'Strength'),
            _buildFilterOption('Stretching', 'Stretching'),
            _buildFilterOption('Health', 'Health'),
            _buildFilterOption('Rest', 'Rest'),
            Divider(),
            _buildFilterOption('เสร็จแล้ว', 'completed'),
            _buildFilterOption('ยังไม่เสร็จ', 'pending'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String title, String? filter) {
    return ListTile(
      title: Text(title),
      leading: filter != null 
          ? Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: filter == 'completed' ? Colors.green :
                       filter == 'pending' ? Colors.orange :
                       _getCategoryColor(filter),
                shape: BoxShape.circle,
              ),
            )
          : Icon(Icons.list),
      onTap: () {
        Get.back();
        // Add filter logic here if needed
        Get.snackbar(
          '🔍 กรองรายการ',
          'แสดงรายการ: $title',
          backgroundColor: Colors.blue.withOpacity(0.1),
          colorText: Colors.black87,
          icon: Icon(Icons.filter_list, color: Colors.blue),
        );
      },
    );
  }
}

class TodoItem {
  final int id;
  String title;
  String category;
  String time;
  bool isCompleted;

  TodoItem({
    required this.id,
    required this.title,
    required this.category,
    required this.time,
    required this.isCompleted,
  });
}