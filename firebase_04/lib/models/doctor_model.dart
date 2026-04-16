import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String doctorId;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String specialization;
  final String qualification;
  final int experience;
  final double consultationFee;
  final List<String> availableDays; // array: ["Monday", "Wednesday", ...]
  final List<String> availableTimeSlots; // array: ["09:00", "10:00", ...]
  final double rating;
  final bool isActive;
  final Timestamp createdAt;

  DoctorModel({
    required this.doctorId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.specialization,
    required this.qualification,
    required this.experience,
    required this.consultationFee,
    required this.availableDays,
    required this.availableTimeSlots,
    required this.rating,
    required this.isActive,
    required this.createdAt,
  });

  // Convert from Firestore DocumentSnapshot to Model
  factory DoctorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return DoctorModel(
      doctorId: data['doctorId'] ?? doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      specialization: data['specialization'] ?? '',
      qualification: data['qualification'] ?? '',
      experience: data['experience'] ?? 0,
      consultationFee: (data['consultationFee'] ?? 0).toDouble(),
      availableDays: List<String>.from(data['availableDays'] ?? []), // handle array
      availableTimeSlots: List<String>.from(data['availableTimeSlots'] ?? []), // handle array
      rating: (data['rating'] ?? 0.0).toDouble(),
      isActive: data['isActive'] ?? false,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // Convert from Map to Model
  factory DoctorModel.fromMap(Map<String, dynamic> data) {
    return DoctorModel(
      doctorId: data['doctorId'] ?? '',
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      specialization: data['specialization'] ?? '',
      qualification: data['qualification'] ?? '',
      experience: data['experience'] ?? 0,
      consultationFee: (data['consultationFee'] ?? 0).toDouble(),
      availableDays: List<String>.from(data['availableDays'] ?? []), // handle array
      availableTimeSlots: List<String>.from(data['availableTimeSlots'] ?? []), // handle array
      rating: (data['rating'] ?? 0.0).toDouble(),
      isActive: data['isActive'] ?? false,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // Convert Model to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'specialization': specialization,
      'qualification': qualification,
      'experience': experience,
      'consultationFee': consultationFee,
      'availableDays': availableDays, // array
      'availableTimeSlots': availableTimeSlots, // array
      'rating': rating,
      'isActive': isActive,
      'createdAt': createdAt,
    };
  }

  // Copy with method for updates
  DoctorModel copyWith({
    String? doctorId,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? specialization,
    String? qualification,
    int? experience,
    double? consultationFee,
    List<String>? availableDays,
    List<String>? availableTimeSlots,
    double? rating,
    bool? isActive,
    Timestamp? createdAt,
  }) {
    return DoctorModel(
      doctorId: doctorId ?? this.doctorId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      specialization: specialization ?? this.specialization,
      qualification: qualification ?? this.qualification,
      experience: experience ?? this.experience,
      consultationFee: consultationFee ?? this.consultationFee,
      availableDays: availableDays ?? this.availableDays,
      availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
      rating: rating ?? this.rating,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

