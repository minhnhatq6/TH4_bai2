import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../data/app_constants.dart';
import 'teacher_add_schedule.dart';

class ScheduleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    bool isTeacher = user?.role == AppConstants.roleTeacher;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text("Thời Khóa Biểu")),
      floatingActionButton: isTeacher
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF6C63FF),
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TeacherAddScheduleScreen()),
              ),
            )
          : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: isTeacher
            ? FirebaseFirestore.instance
                  .collection(AppConstants.schedulesCollection)
                  .snapshots()
            : FirebaseFirestore.instance
                  .collection(AppConstants.schedulesCollection)
                  .where('className', isEqualTo: user?.className)
                  .orderBy('dayOfWeek')
                  .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
            return const Center(child: Text("Không có lịch học"));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var data =
                  snapshot.data!.docs[index].data() as Map<String, dynamic>;
              return _buildScheduleCard(data, index);
            },
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> data, int index) {
    // Màu ngẫu nhiên theo thứ tự để đẹp hơn
    final List<Color> colors = [
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.red,
    ];
    Color itemColor = colors[index % colors.length];

    return IntrinsicHeight(
      child: Row(
        children: [
          // Timeline bên trái
          Column(
            children: [
              Text(
                data['time'].toString().split('-')[0].trim(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Expanded(child: Container(width: 2, color: Colors.grey[300])),
            ],
          ),
          const SizedBox(width: 15),
          // Card nội dung
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border(left: BorderSide(color: itemColor, width: 4)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: itemColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          data['dayOfWeek'],
                          style: TextStyle(
                            color: itemColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.more_horiz, color: Colors.grey[400]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data['subject'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Phòng: ${data['room']}",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 15),
                      Icon(
                        Icons.class_outlined,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Lớp: ${data['className']}",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
