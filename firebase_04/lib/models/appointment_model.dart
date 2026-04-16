import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final Timestamp appointmentDate;
  final String appointmentTime; // "09:00"
  final String reason;
  final String status; // "scheduled", "confirmed", "completed", "cancelled"
  final String? diagnosis; // nullable
  final String? prescription; // nullable
  final String? notes; // nullable
  final Timestamp createdAt;
  final Timestamp updatedAt;

  AppointmentModel({
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.reason,
    required this.status,
    this.diagnosis, // nullable
    this.prescription, // nullable
    this.notes, // nullable
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Firestore DocumentSnapshot to Model
  factory AppointmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return AppointmentModel(
      appointmentId: data['appointmentId'] ?? doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      appointmentDate: data['appointmentDate'] ?? Timestamp.now(),
      appointmentTime: data['appointmentTime'] ?? '',
      reason: data['reason'] ?? '',
      status: data['status'] ?? 'scheduled',
      diagnosis: data['diagnosis'], // nullable
      prescription: data['prescription'], // nullable
      notes: data['notes'], // nullable
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  // Convert from Map to Model
  factory AppointmentModel.fromMap(Map<String, dynamic> data) {
    return AppointmentModel(
      appointmentId: data['appointmentId'] ?? '',
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      appointmentDate: data['appointmentDate'] ?? Timestamp.now(),
      appointmentTime: data['appointmentTime'] ?? '',
      reason: data['reason'] ?? '',
      status: data['status'] ?? 'scheduled',
      diagnosis: data['diagnosis'], // nullable
      prescription: data['prescription'], // nullable
      notes: data['notes'], // nullable
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  // Convert Model to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'appointmentDate': appointmentDate,
      'appointmentTime': appointmentTime,
      'reason': reason,
      'status': status,
      'diagnosis': diagnosis, // nullable
      'prescription': prescription, // nullable
      'notes': notes, // nullable
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Copy with method for updates
  AppointmentModel copyWith({
    String? appointmentId,
    String? patientId,
    String? doctorId,
    Timestamp? appointmentDate,
    String? appointmentTime,
    String? reason,
    String? status,
    String? diagnosis,
    String? prescription,
    String? notes,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return AppointmentModel(
      appointmentId: appointmentId ?? this.appointmentId,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      diagnosis: diagnosis ?? this.diagnosis,
      prescription: prescription ?? this.prescription,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isScheduled => status == 'scheduled';
  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get canBeCancelled => isScheduled || isConfirmed;
}

