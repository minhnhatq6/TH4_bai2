import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../data/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- ĐĂNG NHẬP (Giữ nguyên) ---
  Future<UserModel?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        DocumentSnapshot doc = await _db
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .get();
        if (doc.exists) {
          return UserModel.fromMap(
            doc.data() as Map<String, dynamic>,
            user.uid,
          );
        }
      }
    } catch (e) {
      print("Login Error: ${e.toString()}");
      return null;
    }
    return null;
  }

  // --- ĐĂNG XUẤT (Giữ nguyên) ---
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- ĐĂNG KÝ (Cập nhật logic Phụ huynh) ---
  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    required String
    className, // Đây là class nhập từ màn hình (Học sinh thì có, Phụ huynh thì rỗng)
    String childEmail = '',
  }) async {
    try {
      // 1. TẠO TÀI KHOẢN
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        String linkedChildId = '';
        String finalClassName = className; // Biến tạm để lưu tên lớp cuối cùng

        // 2. LOGIC PHỤ HUYNH
        if (role == AppConstants.roleParent) {
          if (childEmail.isEmpty) {
            await user.delete();
            throw "Phụ huynh cần nhập email của con";
          }

          var studentQuery = await _db
              .collection(AppConstants.usersCollection)
              .where('email', isEqualTo: childEmail)
              .where('role', isEqualTo: AppConstants.roleStudent)
              .limit(1)
              .get();

          if (studentQuery.docs.isNotEmpty) {
            var studentData = studentQuery.docs.first.data(); // Lấy dữ liệu con
            linkedChildId = studentQuery.docs.first.id;

            // --- SỬA Ở ĐÂY: Lấy tên lớp của con gán cho phụ huynh ---
            // Để phụ huynh xem được lịch học của lớp đó
            finalClassName = studentData['className'] ?? '';
            // --------------------------------------------------------
          } else {
            await user.delete();
            throw "Không tìm thấy học sinh có email: $childEmail";
          }
        }

        // 3. LƯU FIRESTORE
        UserModel newUser = UserModel(
          id: user.uid,
          email: email,
          role: role,
          name: name,
          className: finalClassName, // Dùng biến đã xử lý
          childId: linkedChildId,
        );

        await _db
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .set(newUser.toMap());

        return newUser;
      }
    } catch (e) {
      print("Register Error: ${e.toString()}");
      return null;
    }
    return null;
  }
}
