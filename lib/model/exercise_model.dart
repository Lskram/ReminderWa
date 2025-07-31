// lib/models/exercise_model.dart
class Exercise {
  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final String category;
  final List<String> steps;
  final List<String> benefits;
  final String? imageUrl;
  final String? videoUrl;
  final int difficulty; // 1-3 (ง่าย-ยาก)

  Exercise({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.category,
    required this.steps,
    required this.benefits,
    this.imageUrl,
    this.videoUrl,
    this.difficulty = 1,
  });

  static List<Exercise> getAllExercises() {
    return [
      // ท่องนั่ง
      Exercise(
        id: 'neck_side_stretch',
        title: 'ท่ายืดคอด้านข้าง',
        subtitle: 'คอและไหล่',
        duration: '30 วินาที x 2 ครั้ง',
        category: 'ท่องนั่ง',
        difficulty: 1,
        steps: [
          'นั่งตรงบนเก้าอี้ เท้าแนบพื้น',
          'เอามือซ้ายวางบนศีรษะด้านขวา',
          'ค่อยๆ ดึงหัวไปทางซ้ายเบาๆ',
          'รู้สึกยืดที่คอด้านขวา ค้างไว้ 30 วินาที',
          'กลับสู่ท่าเริ่มต้น แล้วเปลี่ยนข้าง'
        ],
        benefits: [
          'ลดความตึงเครียดกล้ามเนื้อคอ',
          'ป้องกันปวดคอจากการนั่งนาน',
          'เพิ่มความยืดหยุ่นของกล้ามเนื้อคอ'
        ],
      ),
      
      Exercise(
        id: 'shoulder_roll',
        title: 'ท่าหมุนไหล่กลายเครื่อง',
        subtitle: 'คอและไหล่',
        duration: '10 ครั้ง x 2 รอบ',
        category: 'ท่องนั่ง',
        difficulty: 1,
        steps: [
          'นั่งตรงหรือยืนตรง',
          'ยกไหล่ขึ้นช้าๆ',
          'หมุนไหล่ไปข้างหลังเป็นวงกลม',
          'ทำ 10 ครั้ง แล้วเปลี่ยนทิศทาง',
          'หมุนไปข้างหน้า 10 ครั้ง'
        ],
        benefits: [
          'ลดความตึงเครียดบริเวณไหล่',
          'เพิ่มการไหลเวียนเลือด',
          'ป้องกันไหล่แข็ง'
        ],
      ),

      Exercise(
        id: 'wrist_stretch',
        title: 'ท่ายืดกล้ามเนื้อปลายมือ',
        subtitle: 'แขนและมือ',
        duration: '15 วินาที x 4 ครั้ง',
        category: 'ท่องนั่ง',
        difficulty: 1,
        steps: [
          'ยืนหรือนั่งตรง',
          'เหยียดแขนข้างหนึ่งตรงไปข้างหน้า',
          'งอข้อมือลง ฝ่ามือหันออกจากตัว',
          'ใช้มืออีกข้างดึงนิ้วไปหาตัวเบาๆ',
          'รู้สึกยืดที่ข้อมือและแขน ค้างไว้ 15 วินาที',
          'เปลี่ยนข้าง'
        ],
        benefits: [
          'ป้องกัน Carpal Tunnel Syndrome',
          'ลดอาการปวดข้อมือ',
          'เพิ่มความยืดหยุ่นข้อมือและนิ้ว'
        ],
      ),

      Exercise(
        id: 'seated_spinal_twist',
        title: 'ท่านั่งบิดคลายเครียดหลัง',
        subtitle: 'หลังและแอว',
        duration: '30 วินาที x 2 ครั้ง',
        category: 'ท่องนั่ง',
        difficulty: 2,
        steps: [
          'นั่งตรงบนเก้าอี้',
          'วางมือซ้ายบนเข่าขวา',
          'ค่อยๆ หมุนตัวไปทางขวา',
          'มองไปข้างหลังเบาๆ',
          'รู้สึกยืดที่กระดูกสันหลัง ค้างไว้ 30 วินาที',
          'กลับตำแหน่งเริ่มต้น แล้วเปลี่ยนข้าง'
        ],
        benefits: [
          'เพิ่มความยืดหยุ่นกระดูกสันหลัง',
          'ลดความตึงเครียดหลังส่วนล่าง',
          'ปรับปรุงท่าทาง'
        ],
      ),

      // คอและไหล่
      Exercise(
        id: 'eye_rest_20_20_20',
        title: '20-20-20 พักสายตา',
        subtitle: 'สำหรับพักสายตา',
        duration: '20 วินาที',
        category: 'คอและไหล่',
        difficulty: 1,
        steps: [
          'หยุดมองหน้าจอ',
          'มองไปที่วัตถุที่อยู่ห่างออกไป 20 ฟุต (6 เมตร)',
          'จ้องมองเป็นเวลา 20 วินาที',
          'กะพริบตาช้าๆ 5-10 ครั้ง',
          'กลับมาทำงานต่อ',
          'ทำซ้ำทุก 20 นาที'
        ],
        benefits: [
          'ลดอาการเมื่อยล้าของตา',
          'ป้องกัน Digital Eye Strain',
          'ช่วยให้ตาได้พักผ่อน'
        ],
      ),

      Exercise(
        id: 'neck_muscle_stretch',
        title: 'ท่ายืดกล้ามเนื้อเมือก',
        subtitle: 'คอและไหล่',
        duration: '30 วินาที x 2 ครั้ง',
        category: 'คอและไหล่',
        difficulty: 2,
        steps: [
          'นั่งหรือยืนตรง',
          'เอามือทั้งสองข้างประกบที่ท้ายทอย',
          'ค่อยๆ ดันหัวลงมาข้างหน้า',
          'รู้สึกยืดที่คอส่วนหลัง',
          'ค้างไว้ 30 วินาที แล้วผ่อนแรง'
        ],
        benefits: [
          'ลดความตึงเครียดคอส่วนหลัง',
          'ปรับปรุงท่าทางการนั่ง',
          'ลดอาการปวดหัวจากความเครียด'
        ],
      ),

      // หลังและมือ
      Exercise(
        id: 'office_walking',
        title: 'การเดินในสำนักงาน',
        subtitle: 'ออกกำลังกายทั่วไป',
        duration: '5-10 นาที',
        category: 'หลังและมือ',
        difficulty: 1,
        steps: [
          'ลุกจากเก้าอี้ทุก 30-60 นาที',
          'เดินไปรอบๆ สำนักงาน',
          'เดินไปรับน้ำ หรือไปห้องน้ำ',
          'เดินขึ้นลงบันได ถ้ามี',
          'เดินออกไปข้างนอกเล็กน้อย ถ้าทำได้',
          'กลับมานั่งทำงานต่อ'
        ],
        benefits: [
          'เพิ่มการไหลเวียนเลือด',
          'ลดความเสี่ยงโรคหัวใจ',
          'ปรับปรุงสมาธิและผลงาน'
        ],
      ),

      Exercise(
        id: 'hip_flexor_stretch',
        title: 'ท่ายืดกล้ามเนื้อสะโพก',
        subtitle: 'หลังและแอว',
        duration: '45 วินาที x 3 ครั้ง',
        category: 'หลังและมือ',
        difficulty: 3,
        steps: [
          'ยืนข้างเก้าอี้หรือโต๊ะ',
          'วางมือบนเก้าอี้เพื่อพยุง',
          'ขาข้างหนึ่งก้าวไปข้างหน้า',
          'งอเข่าขาหน้า ขาหลังเหยียดตรง',
          'ค่อยๆ ดันสะโพกไปข้างหน้า',
          'รู้สึกยืดที่สะโพกขาหลัง ค้างไว้ 45 วินาที',
          'เปลี่ยนข้าง'
        ],
        benefits: [
          'ลดความตึงของกล้ามเนื้อสะโพก',
          'ปรับปรุงท่าทางการนั่ง',
          'ลดอาการปวดหลังส่วนล่าง'
        ],
      ),

      // อื่นๆ
      Exercise(
        id: 'full_body_stretch',
        title: 'การยืดเหยียดร่างกาย',
        subtitle: 'ออกกำลังกายทั่วไป',
        duration: '10-15 นาที',
        category: 'อื่นๆ',
        difficulty: 2,
        steps: [
          'เริ่มจากการยืดแขนขึ้นเหนือศีรษะ',
          'งอตัวไปข้างซ้ายและขวา',
          'หมุนไหล่และคอเบาๆ',
          'ยืดขาและสะโพก',
          'งอตัวไปข้างหน้าเบาๆ',
          'หายใจลึกๆ ตลอดการยืด',
          'ทำแต่ละท่า 30 วินาที'
        ],
        benefits: [
          'เพิ่มความยืดหยุ่นทั่วร่างกาย',
          'ลดความเครียด',
          'เตรียมร่างกายก่อนหรือหลังทำงาน'
        ],
      ),
    ];
  }

  static List<Exercise> getExercisesByCategory(String category) {
    return getAllExercises().where((exercise) => exercise.category == category).toList();
  }

  static Exercise? getExerciseById(String id) {
    try {
      return getAllExercises().firstWhere((exercise) => exercise.id == id);
    } catch (e) {
      return null;
    }
  }
}