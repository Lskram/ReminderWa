import 'package:flutter/material.dart';
import 'package:noti/model/presets_ex_models.dart';

class TodoListScreen extends StatefulWidget {
  final List<BodyArea>? selectedBodyAreas;
  
  const TodoListScreen({
    super.key,
    this.selectedBodyAreas,
  });

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<TodoItem> todoItems = [];
  String currentFilter = 'All';
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize with exercises based on selected body areas or default exercises
    _initializeTodoItems();
  }

  void _initializeTodoItems() {
    if (widget.selectedBodyAreas != null && widget.selectedBodyAreas!.isNotEmpty) {
      // Create exercises based on selected body areas
      for (BodyArea bodyArea in widget.selectedBodyAreas!) {
        // Add exercises for this body area
        for (int i = 0; i < bodyArea.exercises.length; i++) {
          String exercise = bodyArea.exercises[i];
          todoItems.add(TodoItem(
            id: '${bodyArea.id}_$i',
            title: '${bodyArea.icon} ${bodyArea.title}',
            description: exercise,
            duration: _estimateDuration(exercise),
            isCompleted: false,
            priority: _getPriorityFromBodyArea(bodyArea),
            bodyAreaName: bodyArea.title,
            symptom: bodyArea.symptom,
          ));
        }
      }
    } else {
      // Default sample exercises from your data
      todoItems = [
        TodoItem(
          id: '1',
          title: '🦴 คอ',
          description: 'ก้มคางแตะอก > เงยหน้า > หันซ้าย > หันขวา ช้า ๆ',
          duration: '2 นาที',
          isCompleted: false,
          priority: Priority.high,
          bodyAreaName: 'คอ',
          symptom: 'ปวดตึง เคลื่อนไหวยาก',
        ),
        TodoItem(
          id: '2',
          title: '🧍‍♀️ บ่าและไหล่',
          description: 'ยกไหล่ทั้งสองขึ้นให้สูงสุด แล้วปล่อยลง ทำ 10 ครั้ง',
          duration: '3 นาที',
          isCompleted: false,
          priority: Priority.medium,
          bodyAreaName: 'บ่าและไหล่',
          symptom: 'ตึง เมื่อย',
        ),
        TodoItem(
          id: '3',
          title: '✋ ข้อมือ/มือ/นิ้ว',
          description: 'กางนิ้วให้สุด > กำหมัดแน่น > คลาย ทำ 10 รอบ',
          duration: '2 นาที',
          isCompleted: false,
          priority: Priority.low,
          bodyAreaName: 'ข้อมือ/มือ/นิ้ว',
          symptom: 'ปวด, ตึง, ชา',
        ),
      ];
    }
  }

  String _estimateDuration(String exercise) {
    // Simple duration estimation based on exercise content
    if (exercise.contains('10 ครั้ง') || exercise.contains('10 รอบ')) {
      return '2-3 นาที';
    } else if (exercise.contains('5 ครั้ง') || exercise.contains('5 รอบ')) {
      return '1-2 นาที';
    } else if (exercise.contains('15 วิ') || exercise.contains('30 วินาที')) {
      return '1 นาที';
    } else {
      return '2 นาที';
    }
  }

  Priority _getPriorityFromBodyArea(BodyArea bodyArea) {
    // Assign priority based on body area
    if (bodyArea.title.contains('คอ') || bodyArea.title.contains('หลัง')) {
      return Priority.high;
    } else if (bodyArea.title.contains('บ่า') || bodyArea.title.contains('ไหล่') || bodyArea.title.contains('ตา')) {
      return Priority.medium;
    }
    return Priority.low;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          widget.selectedBodyAreas != null && widget.selectedBodyAreas!.isNotEmpty
              ? 'แผนออกกำลังกาย'
              : 'รายการออกกำลังกาย',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black87),
            onPressed: _showFilterDialog,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onSelected: (String value) {
              switch (value) {
                case 'clear_completed':
                  _clearCompletedTasks();
                  break;
                case 'clear_all':
                  _clearAllTasks();
                  break;
                case 'mark_all_completed':
                  _markAllCompleted();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'mark_all_completed',
                child: Text('ทำเครื่องหมายทั้งหมดเสร็จ'),
              ),
              const PopupMenuItem(
                value: 'clear_completed',
                child: Text('ลบรายการที่เสร็จแล้ว'),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Text('ลบทั้งหมด'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Selected Body Areas Info (if any)
          if (widget.selectedBodyAreas != null && widget.selectedBodyAreas!.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'ส่วนที่ต้องดูแล',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: widget.selectedBodyAreas!.map((area) {
                      return Chip(
                        avatar: Text(area.icon, style: const TextStyle(fontSize: 16)),
                        label: Text(area.title),
                        backgroundColor: Colors.blue.shade100,
                        labelStyle: const TextStyle(fontSize: 12),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Stats Container
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.green, Colors.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('ทั้งหมด', todoItems.length, Icons.list, Colors.white),
                _buildStatItem('เสร็จ', _getCompletedCount(), Icons.check_circle, Colors.white),
                _buildStatItem('ค้าง', _getPendingCount(), Icons.schedule, Colors.white),
              ],
            ),
          ),

          // Filter Chips
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('ทั้งหมด', 'All'),
                  _buildFilterChip('ค้าง', 'Pending'),
                  _buildFilterChip('เสร็จแล้ว', 'Completed'),
                  _buildFilterChip('สำคัญมาก', 'High Priority'),
                  _buildFilterChip('สำคัญ', 'Medium Priority'),
                  _buildFilterChip('ทั่วไป', 'Low Priority'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Todo List
          Expanded(
            child: _getFilteredItems().isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.fitness_center,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentFilter == 'All' ? 'ไม่มีรายการออกกำลังกาย' : 'ไม่พบรายการในหมวดนี้',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'เพิ่มรายการใหม่ด้วยปุ่ม + ด้านล่าง',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _getFilteredItems().length,
                    itemBuilder: (context, index) {
                      final item = _getFilteredItems()[index];
                      return _buildTodoItem(item, index);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatItem(String label, int count, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String filterValue) {
    final isSelected = currentFilter == filterValue;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            currentFilter = filterValue;
          });
        },
        selectedColor: Colors.green,
        backgroundColor: Colors.grey[200],
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildTodoItem(TodoItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Checkbox(
          value: item.isCompleted,
          onChanged: (value) {
            setState(() {
              item.isCompleted = value!;
            });
          },
          activeColor: Colors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted ? Colors.grey : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.symptom.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'อาการ: ${item.symptom}',
                style: TextStyle(
                  color: item.isCompleted ? Colors.grey : Colors.red[600],
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(item.priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        color: _getPriorityColor(item.priority),
                        size: 8,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getPriorityText(item.priority),
                        style: TextStyle(
                          fontSize: 11,
                          color: _getPriorityColor(item.priority),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (item.duration.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time, size: 12, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text(
                          item.duration,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _deleteTask(index),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'วิธีการออกกำลังกาย:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      item.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: item.isCompleted ? Colors.green : Colors.grey,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.isCompleted ? 'เสร็จสิ้นแล้ว' : 'ยังไม่เสร็จ',
                      style: TextStyle(
                        fontSize: 12,
                        color: item.isCompleted ? Colors.green : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog() {
    Priority selectedPriority = Priority.medium;
    String selectedBodyArea = '';
    String selectedSymptom = '';
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('เพิ่มรายการออกกำลังกาย'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _textController,
                  decoration: const InputDecoration(
                    hintText: 'ชื่อการออกกำลังกาย',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('ระดับความสำคัญ:', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                DropdownButtonFormField<Priority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: Priority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: _getPriorityColor(priority),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(_getPriorityText(priority)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedPriority = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'ส่วนของร่างกาย (ไม่บังคับ)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    selectedBodyArea = value;
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'อาการที่พบ (ไม่บังคับ)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    selectedSymptom = value;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_textController.text.isNotEmpty) {
                  _addTask(_textController.text, selectedPriority, selectedBodyArea, selectedSymptom);
                  _textController.clear();
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('เพิ่ม', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('กรองรายการ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            {'label': 'ทั้งหมด', 'value': 'All'},
            {'label': 'ค้าง', 'value': 'Pending'},
            {'label': 'เสร็จแล้ว', 'value': 'Completed'},
            {'label': 'สำคัญมาก', 'value': 'High Priority'},
            {'label': 'สำคัญ', 'value': 'Medium Priority'},
            {'label': 'ทั่วไป', 'value': 'Low Priority'},
          ].map((filter) {
            return RadioListTile<String>(
              title: Text(filter['label']!),
              value: filter['value']!,
              groupValue: currentFilter,
              onChanged: (value) {
                setState(() {
                  currentFilter = value!;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _addTask(String title, Priority priority, String bodyArea, String symptom) {
    setState(() {
      todoItems.add(TodoItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: 'วิธีการออกกำลังกายที่กำหนดเอง',
        duration: '2-3 นาที',
        isCompleted: false,
        priority: priority,
        bodyAreaName: bodyArea,
        symptom: symptom,
      ));
    });
  }

  void _deleteTask(int index) {
    setState(() {
      final filteredItems = _getFilteredItems();
      final itemToDelete = filteredItems[index];
      todoItems.removeWhere((item) => item.id == itemToDelete.id);
    });
  }

  void _clearCompletedTasks() {
    setState(() {
      todoItems.removeWhere((item) => item.isCompleted);
    });
  }

  void _clearAllTasks() {
    setState(() {
      todoItems.clear();
    });
  }

  void _markAllCompleted() {
    setState(() {
      for (var item in todoItems) {
        item.isCompleted = true;
      }
    });
  }

  List<TodoItem> _getFilteredItems() {
    switch (currentFilter) {
      case 'Pending':
        return todoItems.where((item) => !item.isCompleted).toList();
      case 'Completed':
        return todoItems.where((item) => item.isCompleted).toList();
      case 'High Priority':
        return todoItems.where((item) => item.priority == Priority.high).toList();
      case 'Medium Priority':
        return todoItems.where((item) => item.priority == Priority.medium).toList();
      case 'Low Priority':
        return todoItems.where((item) => item.priority == Priority.low).toList();
      default:
        return todoItems;
    }
  }

  int _getCompletedCount() {
    return todoItems.where((item) => item.isCompleted).length;
  }

  int _getPendingCount() {
    return todoItems.where((item) => !item.isCompleted).length;
  }

  String _getPriorityText(Priority priority) {
    switch (priority) {
      case Priority.high:
        return 'สำคัญมาก';
      case Priority.medium:
        return 'สำคัญ';
      case Priority.low:
        return 'ทั่วไป';
    }
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Colors.red;
      case Priority.medium:
        return Colors.orange;
      case Priority.low:
        return Colors.green;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}

// Data Models
enum Priority { high, medium, low }

class TodoItem {
  final String id;
  final String title;
  final String description;
  final String duration;
  bool isCompleted;
  final Priority priority;
  final String bodyAreaName;
  final String symptom;

  TodoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.isCompleted,
    required this.priority,
    required this.bodyAreaName,
    required this.symptom,
  });
}