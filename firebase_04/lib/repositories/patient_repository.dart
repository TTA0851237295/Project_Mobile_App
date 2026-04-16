import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';

class PatientRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'patients';

  // 1. Thêm Patient (3 điểm)
  Future<void> addPatient(PatientModel patient) async {
    try {
      await _firestore.collection(_collection).doc(patient.patientId).set(
        patient.toMap(),
      );
    } catch (e) {
      throw Exception('Lỗi khi thêm bệnh nhân: ${e.toString()}');
    }
  }

  // 2. Lấy Patient theo ID (2 điểm)
  Future<PatientModel?> getPatientById(String patientId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(patientId).get();

      if (!doc.exists) {
        return null;
      }

      return PatientModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin bệnh nhân: ${e.toString()}');
    }
  }

  // 3. Lấy tất cả Patients (2 điểm)
  Future<List<PatientModel>> getAllPatients() async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();

      return querySnapshot.docs
          .map((doc) => PatientModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách bệnh nhân: ${e.toString()}');
    }
  }

  // Stream để lắng nghe real-time
  Stream<List<PatientModel>> getAllPatientsStream() {
    return _firestore.collection(_collection).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => PatientModel.fromFirestore(doc))
          .toList(),
    );
  }

  // 4. Cập nhật Patient (3 điểm)
  Future<void> updatePatient(String patientId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection(_collection).doc(patientId).update(updates);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật thông tin bệnh nhân: ${e.toString()}');
    }
  }

  // Cập nhật toàn bộ patient
  Future<void> updatePatientModel(PatientModel patient) async {
    try {
      await _firestore.collection(_collection).doc(patient.patientId).update(
        patient.toMap(),
      );
    } catch (e) {
      throw Exception('Lỗi khi cập nhật bệnh nhân: ${e.toString()}');
    }
  }

  // 5. Xóa Patient (2 điểm) - Kiểm tra có appointment đang scheduled không
  Future<void> deletePatient(String patientId) async {
    try {
      // Kiểm tra có appointment đang scheduled hoặc confirmed không
      final appointments = await _firestore
          .collection('appointments')
          .where('patientId', isEqualTo: patientId)
          .where('status', whereIn: ['scheduled', 'confirmed'])
          .get();

      if (appointments.docs.isNotEmpty) {
        throw Exception(
          'Không thể xóa bệnh nhân! '
          'Bệnh nhân có ${appointments.docs.length} lịch hẹn đang chờ. '
          'Vui lòng hủy hoặc hoàn thành các lịch hẹn trước.',
        );
      }

      // Nếu không có appointment đang chờ, cho phép xóa
      await _firestore.collection(_collection).doc(patientId).delete();
    } catch (e) {
      if (e.toString().contains('Không thể xóa bệnh nhân')) {
        rethrow;
      }
      throw Exception('Lỗi khi xóa bệnh nhân: ${e.toString()}');
    }
  }

  // Tìm kiếm patient theo tên hoặc email
  Future<List<PatientModel>> searchPatients(String query) async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();

      final allPatients = querySnapshot.docs
          .map((doc) => PatientModel.fromFirestore(doc))
          .toList();

      // Filter trong code vì Firestore không hỗ trợ LIKE query
      return allPatients.where((patient) {
        final nameLower = patient.fullName.toLowerCase();
        final emailLower = patient.email.toLowerCase();
        final queryLower = query.toLowerCase();

        return nameLower.contains(queryLower) || emailLower.contains(queryLower);
      }).toList();
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm bệnh nhân: ${e.toString()}');
    }
  }
}

