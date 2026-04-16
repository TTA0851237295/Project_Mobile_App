import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';
import '../repositories/patient_repository.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PatientRepository _patientRepo = PatientRepository();

  // Get current user
  User? get currentUser => _auth.currentUser;
  
  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Đăng ký
  Future<User?> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required DateTime dateOfBirth,
    required String gender,
    required String address,
    String? bloodType,
    required List<String> allergies,
    required String emergencyContact,
  }) async {
    try {
      // Tạo user trong Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw Exception('Đăng ký thất bại');
      }

      // Tạo patient profile trong Firestore
      final patient = PatientModel(
        patientId: user.uid,
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        dateOfBirth: dateOfBirth,
        gender: gender,
        address: address,
        bloodType: bloodType,
        allergies: allergies,
        emergencyContact: emergencyContact,
        createdAt: Timestamp.now(),
      );

      await _patientRepo.addPatient(patient);

      // Update display name
      await user.updateDisplayName(fullName);

      return user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception('Email đã được sử dụng');
        case 'invalid-email':
          throw Exception('Email không hợp lệ');
        case 'weak-password':
          throw Exception('Mật khẩu quá yếu (tối thiểu 6 ký tự)');
        default:
          throw Exception('Lỗi đăng ký: ${e.message}');
      }
    } catch (e) {
      throw Exception('Lỗi đăng ký: ${e.toString()}');
    }
  }

  // Đăng nhập
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('Không tìm thấy tài khoản');
        case 'wrong-password':
          throw Exception('Sai mật khẩu');
        case 'invalid-email':
          throw Exception('Email không hợp lệ');
        default:
          throw Exception('Lỗi đăng nhập: ${e.message}');
      }
    } catch (e) {
      throw Exception('Lỗi đăng nhập: ${e.toString()}');
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Lỗi đăng xuất: ${e.toString()}');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('Không tìm thấy tài khoản');
        case 'invalid-email':
          throw Exception('Email không hợp lệ');
        default:
          throw Exception('Lỗi reset mật khẩu: ${e.message}');
      }
    } catch (e) {
      throw Exception('Lỗi reset mật khẩu: ${e.toString()}');
    }
  }
}

