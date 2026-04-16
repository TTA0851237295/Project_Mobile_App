import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collections
  CollectionReference<Map<String, dynamic>> get patientsCol =>
      _db.collection('patients');
  CollectionReference<Map<String, dynamic>> get doctorsCol =>
      _db.collection('doctors');
  CollectionReference<Map<String, dynamic>> get appointmentsCol =>
      _db.collection('appointments');

  // -------------------------
  // PATIENTS
  // -------------------------
  Future<void> createPatient({
    required String patientId,
    required String email,
    required String fullName,
    required String phoneNumber,
    required DateTime dateOfBirth,
    required String gender, // "male" | "female" | "other"
    required String address,
    String? bloodType, // nullable
    required List<String> allergies,
    required String emergencyContact,
  }) async {
    final now = Timestamp.now();

    await patientsCol.doc(patientId).set({
      'patientId': patientId,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'gender': gender,
      'address': address,
      'bloodType': bloodType,
      'allergies': allergies,
      'emergencyContact': emergencyContact,
      'createdAt': now,
    });
  }

  Future<Map<String, dynamic>?> getPatient(String patientId) async {
    final doc = await patientsCol.doc(patientId).get();
    return doc.data();
  }

  // -------------------------
  // DOCTORS
  // -------------------------
  Future<void> createDoctor({
    required String doctorId,
    required String email,
    required String fullName,
    required String phoneNumber,
    required String specialization,
    required String qualification,
    required int experience,
    required double consultationFee,
    required List<String> availableDays, // ["Monday", ...]
    required List<String> availableTimeSlots, // ["09:00", ...]
    required double rating,
    required bool isActive,
  }) async {
    final now = Timestamp.now();

    await doctorsCol.doc(doctorId).set({
      'doctorId': doctorId,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'specialization': specialization,
      'qualification': qualification,
      'experience': experience,
      'consultationFee': consultationFee,
      'availableDays': availableDays,
      'availableTimeSlots': availableTimeSlots,
      'rating': rating,
      'isActive': isActive,
      'createdAt': now,
    });
  }

  Future<Map<String, dynamic>?> getDoctor(String doctorId) async {
    final doc = await doctorsCol.doc(doctorId).get();
    return doc.data();
  }

  // -------------------------
  // APPOINTMENTS
  // Ràng buộc:
  // - doctor phải active
  // - doctor có availableDays + availableTimeSlots phù hợp
  // - không được trùng (doctorId + appointmentDate + appointmentTime)
  // -------------------------
  Future<String> createAppointment({
    required String appointmentId,
    required String patientId,
    required String doctorId,
    required DateTime appointmentDateTime, // ngày giờ hẹn
    required String appointmentTime, // "09:00"
    required String reason,
  }) async {
    // 1) Lấy doctor để kiểm tra active + available
    final doctor = await getDoctor(doctorId);
    if (doctor == null) {
      throw Exception('Doctor not found');
    }
    if (doctor['isActive'] != true) {
      throw Exception('Doctor is not active');
    }

    final List<dynamic> availableDays = (doctor['availableDays'] ?? []) as List;
    final List<dynamic> availableTimeSlots =
    (doctor['availableTimeSlots'] ?? []) as List;

    // appointmentDateTime weekday -> Monday/Tuesday...
    final weekday = _weekdayToString(appointmentDateTime.weekday);

    if (!availableDays.contains(weekday)) {
      throw Exception('Doctor not available on $weekday');
    }
    if (!availableTimeSlots.contains(appointmentTime)) {
      throw Exception('Doctor not available at $appointmentTime');
    }

    // 2) Kiểm tra trùng lịch cho doctor cùng ngày + giờ
    // Query theo doctorId và appointmentTime, sau đó filter ngày trong code
    final dayStart = DateTime(appointmentDateTime.year, appointmentDateTime.month,
        appointmentDateTime.day, 0, 0, 0);
    final dayEnd = DateTime(appointmentDateTime.year, appointmentDateTime.month,
        appointmentDateTime.day, 23, 59, 59);

    final conflictQuery = await appointmentsCol
        .where('doctorId', isEqualTo: doctorId)
        .where('appointmentTime', isEqualTo: appointmentTime)
        .get();

    // Filter theo ngày trong code
    for (final doc in conflictQuery.docs) {
      final data = doc.data();
      final Timestamp existingAppointmentDate = data['appointmentDate'] as Timestamp;
      final DateTime existingDateTime = existingAppointmentDate.toDate();

      if (existingDateTime.isAfter(dayStart) && existingDateTime.isBefore(dayEnd)) {
        throw Exception('Time slot already booked for this doctor');
      }
    }

    // 3) Tạo appointment
    final now = Timestamp.now();
    await appointmentsCol.doc(appointmentId).set({
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'appointmentDate': Timestamp.fromDate(appointmentDateTime),
      'appointmentTime': appointmentTime,
      'reason': reason,
      'status': 'scheduled',
      'diagnosis': null,
      'prescription': null,
      'notes': null,
      'createdAt': now,
      'updatedAt': now,
    });

    return appointmentId;
  }

  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required String status, // "confirmed", "completed", ...
    String? diagnosis,
    String? prescription,
    String? notes,
  }) async {
    await appointmentsCol.doc(appointmentId).update({
      'status': status,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (prescription != null) 'prescription': prescription,
      if (notes != null) 'notes': notes,
      'updatedAt': Timestamp.now(),
    });
  }

  // Helper weekday
  String _weekdayToString(int weekday) {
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
}
