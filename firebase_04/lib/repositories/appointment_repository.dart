import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment_model.dart';
import 'doctor_repository.dart';

class AppointmentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'appointments';
  final DoctorRepository _doctorRepo = DoctorRepository();

  // 1. Đặt Lịch Hẹn (6 điểm)
  Future<String> createAppointment({
    required String patientId,
    required String doctorId,
    required Timestamp appointmentDate,
    required String time,
    required String reason,
  }) async {
    try {
      // Kiểm tra doctor có tồn tại và active không
      final doctor = await _doctorRepo.getDoctorById(doctorId);
      if (doctor == null) {
        throw Exception('Bác sĩ không tồn tại!');
      }

      if (!doctor.isActive) {
        throw Exception('Bác sĩ hiện không nhận lịch hẹn!');
      }

      // Kiểm tra ngày hẹn không được trong quá khứ
      final appointmentDateTime = appointmentDate.toDate();
      final now = DateTime.now();
      if (appointmentDateTime.isBefore(now)) {
        throw Exception('Không thể đặt lịch hẹn trong quá khứ!');
      }

      // Kiểm tra doctor có available trong time slot không
      final dayOfWeek = _getDayOfWeek(appointmentDateTime.weekday);

      if (!doctor.availableDays.contains(dayOfWeek)) {
        throw Exception('Bác sĩ không làm việc vào thứ $dayOfWeek!');
      }

      if (!doctor.availableTimeSlots.contains(time)) {
        throw Exception('Bác sĩ không có lịch làm việc lúc $time!');
      }

      // Kiểm tra không có appointment nào khác cùng doctor + time slot
      final dayStart = DateTime(
        appointmentDateTime.year,
        appointmentDateTime.month,
        appointmentDateTime.day,
        0, 0, 0,
      );
      final dayEnd = DateTime(
        appointmentDateTime.year,
        appointmentDateTime.month,
        appointmentDateTime.day,
        23, 59, 59,
      );

      final conflictQuery = await _firestore
          .collection(_collection)
          .where('doctorId', isEqualTo: doctorId)
          .where('appointmentTime', isEqualTo: time)
          .where('status', whereIn: ['scheduled', 'confirmed'])
          .get();

      // Filter theo ngày trong code
      for (final doc in conflictQuery.docs) {
        final existingDate = (doc.data()['appointmentDate'] as Timestamp).toDate();
        if (existingDate.isAfter(dayStart) && existingDate.isBefore(dayEnd)) {
          throw Exception(
            'Lịch hẹn đã đầy! '
            'Bác sĩ đã có lịch hẹn vào ${_formatDate(appointmentDateTime)} lúc $time. '
            'Vui lòng chọn giờ khác.',
          );
        }
      }

      // Tạo appointment với status = "scheduled"
      final appointmentId = _firestore.collection(_collection).doc().id;
      final timestamp = Timestamp.now();

      final appointment = AppointmentModel(
        appointmentId: appointmentId,
        patientId: patientId,
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        appointmentTime: time,
        reason: reason,
        status: 'scheduled',
        createdAt: timestamp,
        updatedAt: timestamp,
      );

      await _firestore
          .collection(_collection)
          .doc(appointmentId)
          .set(appointment.toMap());

      return appointmentId;
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Lỗi khi đặt lịch hẹn: ${e.toString()}');
    }
  }

  // 2. Xác nhận Lịch Hẹn (2 điểm)
  Future<void> confirmAppointment(String appointmentId) async {
    try {
      final appointment = await getAppointmentById(appointmentId);

      if (appointment == null) {
        throw Exception('Lịch hẹn không tồn tại!');
      }

      if (appointment.status != 'scheduled') {
        throw Exception('Chỉ có thể xác nhận lịch hẹn đang ở trạng thái "scheduled"!');
      }

      await _firestore.collection(_collection).doc(appointmentId).update({
        'status': 'confirmed',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Lỗi khi xác nhận lịch hẹn: ${e.toString()}');
    }
  }

  // 3. Hoàn thành Lịch Hẹn (3 điểm)
  Future<void> completeAppointment({
    required String appointmentId,
    required String diagnosis,
    required String prescription,
    String? notes,
  }) async {
    try {
      final appointment = await getAppointmentById(appointmentId);

      if (appointment == null) {
        throw Exception('Lịch hẹn không tồn tại!');
      }

      if (appointment.status == 'completed') {
        throw Exception('Lịch hẹn đã được hoàn thành trước đó!');
      }

      if (appointment.status == 'cancelled') {
        throw Exception('Không thể hoàn thành lịch hẹn đã bị hủy!');
      }

      await _firestore.collection(_collection).doc(appointmentId).update({
        'status': 'completed',
        'diagnosis': diagnosis,
        'prescription': prescription,
        'notes': notes,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Lỗi khi hoàn thành lịch hẹn: ${e.toString()}');
    }
  }

  // 4. Hủy Lịch Hẹn (2 điểm)
  Future<void> cancelAppointment(String appointmentId, {String? reason}) async {
    try {
      final appointment = await getAppointmentById(appointmentId);

      if (appointment == null) {
        throw Exception('Lịch hẹn không tồn tại!');
      }

      if (!appointment.canBeCancelled) {
        throw Exception(
          'Không thể hủy lịch hẹn! '
          'Chỉ có thể hủy lịch hẹn ở trạng thái "scheduled" hoặc "confirmed".',
        );
      }

      await _firestore.collection(_collection).doc(appointmentId).update({
        'status': 'cancelled',
        'notes': reason ?? 'Đã hủy',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Lỗi khi hủy lịch hẹn: ${e.toString()}');
    }
  }

  // 5. Lấy Lịch Hẹn (1 điểm)

  // Lấy appointment theo ID
  Future<AppointmentModel?> getAppointmentById(String appointmentId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(appointmentId).get();

      if (!doc.exists) {
        return null;
      }

      return AppointmentModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin lịch hẹn: ${e.toString()}');
    }
  }

  // Lấy appointments theo patient
  Future<List<AppointmentModel>> getAppointmentsByPatient(String patientId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('patientId', isEqualTo: patientId)
          .orderBy('appointmentDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy lịch hẹn của bệnh nhân: ${e.toString()}');
    }
  }

  // Stream appointments theo patient
  Stream<List<AppointmentModel>> getAppointmentsByPatientStream(String patientId) {
    return _firestore
        .collection(_collection)
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppointmentModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Lấy appointments theo doctor
  Future<List<AppointmentModel>> getAppointmentsByDoctor(String doctorId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('doctorId', isEqualTo: doctorId)
          .orderBy('appointmentDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy lịch hẹn của bác sĩ: ${e.toString()}');
    }
  }

  // Stream appointments theo doctor
  Stream<List<AppointmentModel>> getAppointmentsByDoctorStream(String doctorId) {
    return _firestore
        .collection(_collection)
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppointmentModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Lấy appointments theo ngày
  Future<List<AppointmentModel>> getAppointmentsByDate(String date) async {
    try {
      final dateTime = DateTime.parse(date);
      final dayStart = DateTime(dateTime.year, dateTime.month, dateTime.day, 0, 0, 0);
      final dayEnd = DateTime(dateTime.year, dateTime.month, dateTime.day, 23, 59, 59);

      final querySnapshot = await _firestore.collection(_collection).get();

      final allAppointments = querySnapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();

      // Filter theo ngày trong code
      final filteredAppointments = allAppointments.where((appointment) {
        final appointmentDate = appointment.appointmentDate.toDate();
        return appointmentDate.isAfter(dayStart) && appointmentDate.isBefore(dayEnd);
      }).toList();

      // Sort theo thời gian
      filteredAppointments.sort((a, b) =>
        a.appointmentTime.compareTo(b.appointmentTime));

      return filteredAppointments;
    } catch (e) {
      throw Exception('Lỗi khi lấy lịch hẹn theo ngày: ${e.toString()}');
    }
  }

  // Helper methods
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

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }
}

