import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart'; // Import thư viện Chart
import '../providers/user_provider.dart';
import '../models/grade_model.dart';
import '../data/app_constants.dart';
import 'teacher_add_grade.dart';

class GradesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    if (user == null) return const SizedBox();
    bool isTeacher = user.role == AppConstants.roleTeacher;
    bool isParent = user.role == AppConstants.roleParent;
    String targetStudentId = isParent ? (user.childId ?? '') : user.id;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          isTeacher
              ? "Quản Lý Điểm Số"
              : (isParent ? "Điểm của Con" : "Kết Quả Học Tập"),
        ),
      ),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF6C63FF),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Nhập Điểm",
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TeacherAddGradeScreen()),
              ),
            )
          : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: isTeacher
            ? FirebaseFirestore.instance
                  .collection(AppConstants.gradesCollection)
                  .snapshots()
            : FirebaseFirestore.instance
                  .collection(AppConstants.gradesCollection)
                  .where('studentId', isEqualTo: targetStudentId)
                  .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
            return _buildEmptyState();

          // Chuyển đổi dữ liệu
          List<GradeModel> grades = snapshot.data!.docs
              .map(
                (d) =>
                    GradeModel.fromMap(d.data() as Map<String, dynamic>, d.id),
              )
              .toList();
          double totalAvg = grades.isNotEmpty
              ? grades.map((e) => e.average).reduce((a, b) => a + b) /
                    grades.length
              : 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (!isTeacher) _buildChartCard(totalAvg),
                const SizedBox(height: 20),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: grades.length,
                  itemBuilder: (context, index) {
                    return _buildGradeItem(grades[index], isTeacher);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget Biểu đồ
  Widget _buildChartCard(double average) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF4CA1AF)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            height: 120,
            width: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: average,
                    color: Colors.white,
                    radius: 15,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: 10 - average,
                    color: Colors.white24,
                    radius: 15,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Điểm trung bình",
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                average.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  average >= 8
                      ? "Giỏi"
                      : (average >= 6.5 ? "Khá" : "Trung bình"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget từng dòng điểm
  Widget _buildGradeItem(GradeModel grade, bool isTeacher) {
    Color scoreColor = grade.average >= 8
        ? Colors.green
        : (grade.average >= 5 ? Colors.orange : Colors.red);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.book, color: scoreColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  grade.subject,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isTeacher)
                  Text(
                    "ID HS: ...${grade.studentId.substring(0, 5)}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                Text(
                  "GK: ${grade.midTerm} - CK: ${grade.finalTerm}",
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: scoreColor, width: 3),
            ),
            child: Text(
              grade.average.toStringAsFixed(1),
              style: TextStyle(fontWeight: FontWeight.bold, color: scoreColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 80, color: Colors.grey[300]),
          SizedBox(height: 10),
          Text(
            "Chưa có dữ liệu điểm",
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
