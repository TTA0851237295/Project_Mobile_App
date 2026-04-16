import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';

class DoctorRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'doctors';

  // 1. Thêm Doctor (3 điểm)
  Future<void> addDoctor(DoctorModel doctor) async {
    try {
      await _firestore.collection(_collection).doc(doctor.doctorId).set(
        doctor.toMap(),
      );
    } catch (e) {
      throw Exception('Lỗi khi thêm bác sĩ: ${e.toString()}');
    }
  }

  // 2. Lấy Doctor theo ID (2 điểm)
  Future<DoctorModel?> getDoctorById(String doctorId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(doctorId).get();

      if (!doc.exists) {
        return null;
      }

      return DoctorModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin bác sĩ: ${e.toString()}');
    }
  }

  // 3. Lấy tất cả Doctors (2 điểm)
  Future<List<DoctorModel>> getAllDoctors() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .orderBy('rating', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách bác sĩ: ${e.toString()}');
    }
  }

  // Stream để lắng nghe real-time
  Stream<List<DoctorModel>> getAllDoctorsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('rating', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DoctorModel.fromFirestore(doc))
              .toList(),
        );
  }

  // 4. Tìm kiếm Doctors (4 điểm) - Tìm theo name, specialization
  Future<List<DoctorModel>> searchDoctors(String query) async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();

      final allDoctors = querySnapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();

      // Filter trong code vì Firestore không hỗ trợ LIKE query
      final searchResults = allDoctors.where((doctor) {
        final nameLower = doctor.fullName.toLowerCase();
        final specializationLower = doctor.specialization.toLowerCase();
        final queryLower = query.toLowerCase();

        return nameLower.contains(queryLower) ||
               specializationLower.contains(queryLower);
      }).toList();

      return searchResults;
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm bác sĩ: ${e.toString()}');
    }
  }

  // 5. Lọc Doctors theo Specialization (2 điểm)
  Future<List<DoctorModel>> getDoctorsBySpecialization(String specialization) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('specialization', isEqualTo: specialization)
          .orderBy('rating', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lọc bác sĩ theo chuyên khoa: ${e.toString()}');
    }
  }

  // Stream lọc theo specialization
  Stream<List<DoctorModel>> getDoctorsBySpecializationStream(String specialization) {
    return _firestore
        .collection(_collection)
        .where('specialization', isEqualTo: specialization)
        .orderBy('rating', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DoctorModel.fromFirestore(doc))
              .toList(),
        );
  }

  // 6. Lấy Doctors Available trong Time Slot (1 điểm)
  Future<List<DoctorModel>> getAvailableDoctors(String date, String time) async {
    try {
      // Parse date string to get day of week
      final dateTime = DateTime.parse(date);
      final dayOfWeek = _getDayOfWeek(dateTime.weekday);

      // Lấy tất cả doctors
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .get();

      final allDoctors = querySnapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();

      // Filter doctors có available trong date và time slot
      final availableDoctors = allDoctors.where((doctor) {
        final hasDay = doctor.availableDays.contains(dayOfWeek);
        final hasTime = doctor.availableTimeSlots.contains(time);
        return hasDay && hasTime;
      }).toList();

      // Kiểm tra xem doctor có appointment nào trùng không
      final List<DoctorModel> fullyAvailableDoctors = [];

      for (final doctor in availableDoctors) {
        final hasConflict = await _checkDoctorConflict(doctor.doctorId, date, time);
        if (!hasConflict) {
          fullyAvailableDoctors.add(doctor);
        }
      }

      return fullyAvailableDoctors;
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách bác sĩ available: ${e.toString()}');
    }
  }

  // Helper: Kiểm tra doctor có appointment trùng không
  Future<bool> _checkDoctorConflict(String doctorId, String date, String time) async {
    try {
      final dateTime = DateTime.parse(date);
      final dayStart = DateTime(dateTime.year, dateTime.month, dateTime.day, 0, 0, 0);
      final dayEnd = DateTime(dateTime.year, dateTime.month, dateTime.day, 23, 59, 59);

      final conflicts = await _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .where('appointmentTime', isEqualTo: time)
          .where('status', whereIn: ['scheduled', 'confirmed'])
          .get();

      // Filter theo ngày trong code
      for (final doc in conflicts.docs) {
        final appointmentDate = (doc.data()['appointmentDate'] as Timestamp).toDate();
        if (appointmentDate.isAfter(dayStart) && appointmentDate.isBefore(dayEnd)) {
          return true; // Có conflict
        }
      }

      return false; // Không có conflict
    } catch (e) {
      return false;
    }
  }

  // Helper: Convert weekday number to string
  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return "Monday";
      case DateTime.tuesday:
        return "Tuesday";
      case DateTime.wednesday:
        return "Wednesday";
      case DateTime.thursday:
        return "Thursday";
      case DateTime.friday:
        return "Friday";
      case DateTime.saturday:
        return "Saturday";
      case DateTime.sunday:
        return "Sunday";
      default:
        return "Monday";
    }
  }

  // Cập nhật doctor
  Future<void> updateDoctor(String doctorId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection(_collection).doc(doctorId).update(updates);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật thông tin bác sĩ: ${e.toString()}');
    }
  }

  // Xóa doctor
  Future<void> deleteDoctor(String doctorId) async {
    try {
      await _firestore.collection(_collection).doc(doctorId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa bác sĩ: ${e.toString()}');
    }
  }

  // Lấy danh sách specializations
  Future<List<String>> getAllSpecializations() async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();

      final specializations = querySnapshot.docs
          .map((doc) => doc.data()['specialization'] as String)
          .toSet()
          .toList();

      specializations.sort();
      return specializations;
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách chuyên khoa: ${e.toString()}');
    }
  }
}

