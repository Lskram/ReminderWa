// lib/screens/exercises-screen.dart (Updated)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/exercise_model.dart'; // แก้ path ให้ตรงกับโครงสร้างไฟล์
import 'ex-side/exercise_detail_screen.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String selectedCategory = 'ท่องนั่ง';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Section - แทน AppBar
        SizedBox(height: 16),
        
        // Category Tabs
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildCategoryTab('ท่องนั่ง'),
              _buildCategoryTab('คอและไหล่'),
              _buildCategoryTab('หลังและมือ'),
              _buildCategoryTab('อื่นๆ'),
            ],
          ),
        ),
        
        SizedBox(height: 16),
        
        // Exercise List
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: _getExercisesByCategory(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTab(String category) {
    bool isSelected = selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF8BC34A) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          category,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  List<Widget> _getExercisesByCategory() {
    List<Exercise> exercises = Exercise.getExercisesByCategory(selectedCategory);
    
    return exercises.map((exercise) => _buildExerciseCard(
      exercise: exercise,
      onTap: () {
        Get.to(() => ExerciseDetailScreen(exercise: exercise));
      },
    )).toList();
  }

  Widget _buildExerciseCard({
    required Exercise exercise,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Exercise Icon/Image placeholder
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.fitness_center,
                color: Colors.grey.shade400,
                size: 24,
              ),
            ),
            
            SizedBox(width: 16),
            
            // Exercise Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    exercise.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        exercise.duration,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(exercise.difficulty).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getDifficultyText(exercise.difficulty),
                          style: TextStyle(
                            fontSize: 11,
                            color: _getDifficultyColor(exercise.difficulty),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Arrow Icon
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor(int difficulty) {
    switch (difficulty) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  String _getDifficultyText(int difficulty) {
    switch (difficulty) {
      case 1:
        return 'ง่าย';
      case 2:
        return 'ปานกลาง';
      case 3:
        return 'ยาก';
      default:
        return 'ง่าย';
    }
  }
}